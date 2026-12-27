defmodule RecsService.Rules do
  alias RecsService.{Ordering, Relate}

  def dir, do: Application.app_dir(:recs_service, "priv/rules")

  def load(dir \\ dir()) do
    dir
    |> Path.join("*.cypher")
    |> Path.wildcard()
    |> Enum.sort()
    |> Enum.map(&{Path.basename(&1, ".cypher"), &1 |> File.read!() |> ordered()})
  end

  # DD-63: Identifier
  defp ordered(cypher),
    do: Regex.replace(~r/Ordering\.cypher\(([\w.]+)\)/, cypher, fn _, identifier -> Ordering.cypher(identifier) end)

  def check(tx, rules, params, handles \\ %{}) do
    for {name, cypher} <- rules,
        refusal <- refusals(name, tx |> Relate.query!(cypher, params) |> Enum.map(&spell(&1, handles))),
        do: refusal
  end

  # IO-197 §refused: The service's answer to a record change
  def refusals(rule, rows) do
    for title <- rows |> Enum.map(&title(rule, &1)) |> Enum.uniq(),
        do: %{rule: rule, title: title, rows: Enum.filter(rows, &(title(rule, &1) == title))}
  end

  @no_missing_record "No citation joins a missing record or section"
  @held_alone "A record change names only what the records store holds"
  @standing_superseded "A successor replaces only a standing record"
  @standing_retired "A proposal retires only a standing record"
  @kept_abandoned "An abandoned record keeps its text and its identifier"
  @supersedes_to_change "Every change to what an accepted record says supersedes it"
  @edge_moves "A proposal moves each standing record's edge to what it supersedes"

  @titles %{
    "a_move_of_an_edge_acts_on_a_standing_record" => @edge_moves,
    "a_proposal_is_accepted_or_abandoned_once" => "A proposal is accepted or abandoned once",
    "a_proposal_moves_each_edge_of_a_standing_record_to_a_record_it_supersedes" => @edge_moves,
    "a_proposal_retires_only_a_standing_record" => @standing_retired,
    "a_proposals_data_descriptions_compile_with_those_that_rest_on_them" => "A proposal's data descriptions compile, with those that rest on them",
    "a_proposals_records_rest_only_on_standing_records_and_on_one_another" => "A proposal's records rest only on standing ones and one another",
    "a_proposed_record_belongs_to_one_proposal" => "A proposed record belongs to one proposal",
    "a_proposed_records_text_cites_a_record_with_no_words_of_its_own" => "A proposed record's text cites a record with no words of its own",
    "a_proposed_records_text_cites_in_double_brackets_each_term_it_uses_and_each_use_case_it_calls" =>
      "A proposed record's text cites each UL term used and use case called",
    "a_proposed_records_text_cites_in_double_brackets_only_records_it_has_an_edge_to" => "A proposed record's text cites only records it has an edge to",
    "a_proposed_records_text_cites_in_double_brackets_the_sections_its_edges_mean" => "A proposed record's text cites the sections its edges mean",
    "a_record_has_edges_only_to_its_own_category_and_the_categories_its_category_points_to" =>
      "A record has edges only to its category and those it points to",
    "a_term_belongs_to_one_bounded_context" => "A UL term belongs to one bounded context",
    "a_use_case_leads_to_each_record_a_proposal_adds_or_would_cut_off" => "A use case leads to each record a proposal adds or would cut off",
    "belongs_to_runs_from_term_to_bounded_context" => "A file or object not wholly in its form is refused whole",
    "cited_section_exists" => @no_missing_record,
    "citing_section_exists" => @no_missing_record,
    "every_attachment_a_record_points_to_is_kept" => "Every attachment a record points to is kept",
    "identifier_form" => "Number each category of record, and proposals, in its own sequence",
    "identifier_unique" => @kept_abandoned,
    "no_chain_of_edges_leads_back_to_the_record_it_starts_from" => "No chain of up to eleven edges leads back to its start",
    "no_two_terms_of_one_bounded_context_are_spelled_alike" => "No two UL terms of one bounded context are spelled alike",
    "one_status_change_per_change" => "One status change per record per record change",
    "retirement_gives_reason" => "A file or object not wholly in its form is refused whole",
    "status_move" => "Only a proposed or an accepted record changes status",
    "supersedes_standing" => @standing_superseded
  }

  # IO-197 §refused: The service's answer to a record change
  # BR-264 §2, §3, §4: A record change names only what the records store holds
  def title("referenced_record_exists", %{"rel" => nil}), do: @held_alone
  # BR-209: A successor replaces only a standing record
  def title("referenced_record_exists", %{"rel" => "SUPERSEDES"}), do: @standing_superseded
  # BR-210: A proposal retires only a standing record
  def title("referenced_record_exists", %{"rel" => "RETIRES"}), do: @standing_retired
  # BR-223 §3: No citation joins a missing record or section
  def title("referenced_record_exists", _row), do: @no_missing_record
  # BR-264 §3: A record change names only what the records store holds
  def title("revise_only_proposed", %{"status" => nil}), do: @held_alone
  # BR-213 §3: An abandoned record keeps its text and its identifier
  def title("revise_only_proposed", %{"status" => "Abandoned"}), do: @kept_abandoned
  # ADR-176 §Decision: Every change to what an accepted record says supersedes it
  def title("revise_only_proposed", _row), do: @supersedes_to_change
  def title(rule, _row), do: Map.fetch!(@titles, rule)

  # IO-197: The service's answer to a record change
  # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
  defp spell(row, handles) do
    Map.new(row, fn
      {k, v} when k in ["version", "at"] and is_binary(v) -> {k, RecsService.Stamp.nine(v)}
      {k, v} when is_binary(v) -> {k, Map.get(handles, v, v)}
      {k, v} when is_list(v) -> {k, Enum.map(v, &handle(&1, handles))}
      kv -> kv
    end)
  end

  defp handle(v, handles) when is_binary(v), do: Map.get(handles, v, v)
  defp handle(v, _handles), do: v
end
