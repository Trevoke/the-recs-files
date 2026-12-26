defmodule RecsService.CopyTest do
  use RecsService.RelateCase, async: false

  alias RecsService.Copy

  defp version!({:ok, %{version: version}}), do: version

  defp rule(handle) do
    rule = draft("BR", handle)
    [rule | use_case_leading_to([rule], handle <> "-leading")]
  end

  defp last_digit_changed(version) do
    {digits, "Z"} = String.split_at(version, -1)
    {head, last} = String.split_at(digits, -1)
    head <> Integer.to_string(rem(String.to_integer(last) + 1, 10)) <> "Z"
  end

  # ADR-204 §Consequences: Write each record change under a version of its own
  test "each record change's version is held", %{conn: conn, writer: writer} do
    {:ok, %{proposal: proposal} = proposed} = propose(writer, rule("?first"))
    first = proposed.version

    revised = version!(revise(writer, proposal, %{"title" => "A new title"}))
    revised_again = version!(revise(writer, proposal, %{"title" => "Another title"}))
    agreed = version!(agree(writer, proposal))
    {:ok, %{proposal: other} = proposed_other} = propose(writer, rule("?second"))
    abandoned = version!(abandon(writer, other))

    versions = [first, revised, revised_again, agreed, proposed_other.version, abandoned]

    for version <- versions do
      assert Copy.holds?(conn, version), "the records store holds #{version}"
      refute Copy.holds?(conn, last_digit_changed(version)), "it holds no #{last_digit_changed(version)}"
    end
  end

  # ADR-204 §Consequences: Write each record change under a version of its own
  test "a version only an edge's move carries is held", %{conn: conn} do
    version = "2026-12-03T00:00:00.000000007Z"
    refute Copy.holds?(conn, version), "no node carries the version yet"

    rows!(conn, "CREATE (:EdgeMove {at: datetime($v)})", %{"v" => version})

    assert Copy.holds?(conn, version), "a move's node carries the version"
  end

  # BR-271: The records store's folder is the service's own, and is replaced whole
  # UC-261 §4a, §4a1: Start the records service
  # UI-143: The reply the service gives when a start fails
  test "a rename that finds a disk mounted on the records store's folder is refused by saying so, with the records store as given" do
    assert Copy.refusal("/disk/store/.", "/disk/store", :ebusy) ==
             "/disk/store/. is where a disk is mounted, and the copy cannot take its place whole: name a folder in it"
  end

  # UI-143: The reply the service gives when a start fails
  test "a rename that fails for another cause is refused by the path of the folder and what the system says" do
    assert Copy.refusal("/disk/store/.", "/disk/store", :eacces) == "/disk/store: permission denied"
  end
end
