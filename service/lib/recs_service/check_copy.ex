defmodule RecsService.CheckCopy do
  alias RecsService.{Copy, Relate, Stamp, Start}

  defmodule StoreFailed do
    defexception [:message]
  end

  @latest "MATCH (k:Clock {id: 'recs'}) WHERE k.last > datetime('1970-01-01T00:00:00Z') RETURN toString(k.last) AS last"

  # UC-302 §8, §8b, §8c: Agree to a proposal
  # UI-150 §1, §2, §3: The reply that says whether the copy holds a record change the records store lacks
  def check(held, store, copy) do
    if same_folder?(store, copy) do
      %{"copy" => false}
    else
      %{"copy" => true, "holds" => Copy.with_clone(store, copy, &holds_one_lacking?(&1, held))}
    end
  rescue
    # UI-151: The reply recs-db gives when the service cannot be reached or fails
    error in StoreFailed -> reraise error, __STACKTRACE__
    # UI-150 §3: The reply that says whether the copy holds a record change the records store lacks
    error -> %{"copy" => true, "cannot_be_read" => String.replace_prefix(Start.reason(error), copy <> ": ", "")}
  end

  defp same_folder?(store, copy) do
    with {:ok, one} <- File.stat(store), {:ok, other} <- File.stat(copy) do
      {one.major_device, one.inode} == {other.major_device, other.inode}
    else
      _ -> false
    end
  end

  # UI-150 §1: The reply that says whether the copy holds a record change the records store lacks
  # ADR-204 §Consequences: Write each record change under a version of its own
  defp holds_one_lacking?(cloned, held) do
    latest = latest(cloned)
    latest != nil and not of_store(fn -> Copy.holds?(held, latest) end)
  end

  defp of_store(ask) do
    ask.()
  rescue
    error in RuntimeError -> reraise StoreFailed, [message: error.message], __STACKTRACE__
  end

  # ADR-205 §Decision: Take each record change's version from Relate's clock
  def latest(conn) do
    case Relate.query!(conn, @latest) do
      [%{"last" => last}] -> Stamp.nine(last)
      [] -> nil
    end
  end
end
