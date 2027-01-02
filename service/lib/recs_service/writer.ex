defmodule RecsService.Writer do
  use GenServer

  alias RecsService.{Attachments, Change, DataDescriptions, Relate, Rules, Vectors}

  # ADR-205 §Decision: Take each record change's version from Relate's clock
  @stamp """
  MATCH (k:Clock {id:'recs'})
  WITH k, CASE WHEN datetime.statement() > k.last THEN datetime.statement()
               ELSE k.last + duration({nanoseconds: $step}) END AS t
  SET k.last = t
  RETURN toString(t) AS t
  """

  # BR-202 §4: A proposal is accepted or abandoned once
  # BR-209 §2, §3: A successor replaces only a standing record
  # BR-210 §2, §3: A proposal retires only a standing record
  @before_a_move ["a_proposal_is_accepted_or_abandoned_once", "supersedes_standing", "a_proposal_retires_only_a_standing_record"]

  def start_link(opts) do
    case Keyword.get(opts, :name, __MODULE__) do
      nil -> GenServer.start_link(__MODULE__, opts)
      name -> GenServer.start_link(__MODULE__, opts, name: name)
    end
  end

  def apply_change(writer, op, opts \\ []) do
    case Change.parse_op(op) do
      {:ok, change} -> GenServer.call(writer, {:apply_op, change, opts}, 120_000)
      malformed -> malformed
    end
  end

  @impl true
  def init(opts) do
    {:ok, %{conn: Keyword.fetch!(opts, :conn), rules: Rules.load(), lean: Keyword.get(opts, :lean, []), vectors: Keyword.get(opts, :vectors, Vectors), attachments: Keyword.get(opts, :attachments)}}
  end

  @impl true
  def handle_call({:apply_op, change, opts}, _from, state) do
    dry_run = Keyword.get(opts, :dry_run, false)

    result =
      Relate.transaction(state.conn, fn tx ->
        [%{"t" => t}] = Relate.query!(tx, @stamp, %{"step" => :rand.uniform(1_000_000_000)})
        version = RecsService.Stamp.nine(t)
        done = RecsService.Proposals.write(tx, change, version)
        malformed = Map.get(done, :malformed, [])
        unmatched = Map.get(done, :unmatched, [])
        params = Map.merge(done.params, %{"stamp" => version, "version" => version})

        handles = Map.new(done.answer.ids, fn {handle, id} -> {id, handle} end)

        # ADR-229 §Consequences: Number each category of record, and proposals, in its own sequence
        # IO-197 §proposal, §refused: The service's answer to a record change
        handles = if change.op == :propose, do: Map.put(handles, done.answer.proposal, nil), else: handles

        records = Map.get(change, :records, [])
        refusals = Enum.sort_by(Rules.check(tx, state.rules, params, handles) ++ Attachments.check(records, state.attachments), & &1.rule)

        # BR-275: A proposal's data descriptions compile, with those that rest on them
        {refusals, uncompiled} =
          case malformed == [] and unmatched == [] && DataDescriptions.check(tx, params, handles, state.lean) do
            {:ok, more} -> {Enum.sort_by(refusals ++ more, & &1.rule), nil}
            {:error, why} -> {refusals, why}
            false -> {refusals, nil}
          end

        cond do
          # UC-314 §2a, §2a1: Send a proposal
          # UC-199 §4a: Revise a proposal
          malformed != [] and not Enum.any?(refusals, &(&1.rule in @before_a_move)) -> Relate.rollback(tx, {:malformed, malformed})
          refusals != [] -> Relate.rollback(tx, {:refused, refusals})
          unmatched != [] -> Relate.rollback(tx, {:malformed, RecsService.Proposals.Moves.unmatched(unmatched)})
          # IO-197 §error: The service's answer to a record change
          uncompiled -> Relate.rollback(tx, uncompiled)
          dry_run -> Relate.rollback(tx, {:dry_run, version})
          # ADR-219 §Consequences: Keep each attachment beside the records store, named by its hash
          # IO-197 §error: The service's answer to a record change
          true ->
            with {:error, why} <- Attachments.keep(records, state.attachments), do: Relate.rollback(tx, why)
            Map.put(done.answer, :version, version)
        end
      end)

    # BR-325 §1: No record change waits for a standing record's vector
    with {:ok, _} <- result, do: Vectors.look(state.vectors)

    reply =
      case result do
        {:ok, %{} = done} when change.op == :agree ->
          {:ok, Map.put(done, :attention, RecsService.Reads.attention(state.conn, change.proposal))}

        {:ok, done} -> {:ok, done}
        {:error, {:dry_run, version}} -> {:ok, %{version: version, dry_run: true}}
        {:error, {:refused, refusals}} -> {:refused, refusals}
        {:error, {:malformed, errors}} -> {:malformed, errors}
        {:error, other} -> {:error, other}
      end

    {:reply, reply, state}
  end
end
