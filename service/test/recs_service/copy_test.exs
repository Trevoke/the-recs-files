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

  # ADR-205 §Decision: Take each record change's version from Relate's clock
  test "a records store that holds no record change has no latest version", %{conn: conn} do
    assert Copy.latest(conn) == nil, "a records store with no record change gives nil"
  end

  # ADR-204 §Consequences: Write each record change under a version of its own
  # BR-249 §6, §7: Starting the records service loses no record change
  test "the latest version is that of the last record change, and each record change's version is held", %{conn: conn, writer: writer} do
    {:ok, %{proposal: proposal} = proposed} = propose(writer, rule("?first"))
    first = proposed.version
    assert Copy.latest(conn) == first, "a proposal's version is the latest"

    revised = version!(revise(writer, proposal, %{"title" => "A new title"}))
    assert Copy.latest(conn) == revised, "a revision of the title alone gives the latest"

    revised_again = version!(revise(writer, proposal, %{"title" => "Another title"}))
    assert Copy.latest(conn) == revised_again, "a second revision gives the latest"

    agreed = version!(agree(writer, proposal))
    assert Copy.latest(conn) == agreed, "an agreement gives the latest"

    {:ok, %{proposal: other} = proposed_other} = propose(writer, rule("?second"))
    assert Copy.latest(conn) == proposed_other.version, "another proposal gives the latest"

    abandoned = version!(abandon(writer, other))
    assert Copy.latest(conn) == abandoned, "an abandonment gives the latest"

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

  # BR-249 §5: Starting the records service loses no record change
  # UC-232 §4a, §4a1: Start the records service
  # UI-137: The reply the service gives when a start fails
  test "a rename that finds a disk mounted on the records store's folder is refused by saying so, with the records store as given" do
    assert Copy.refusal(:ebusy, "/disk/store/.", "/disk/store") ==
             "/disk/store/. is where a disk is mounted, and the copy cannot take its place whole: name a folder in it"
  end

  # UI-137: The reply the service gives when a start fails
  test "a rename that fails for another cause is refused by the path of the folder and what the system says" do
    assert Copy.refusal(:eacces, "/disk/store/.", "/disk/store") == "/disk/store: permission denied"
  end
end
