defmodule RecsService.Rules.IdentifierFormTest do
  use RecsService.RelateCase, async: false

  test "takes an identifier of its kind's prefix, a date and four characters", %{writer: w} do
    for id <-
          ~w(UC-20261128-ab12 BR-20261128-zz00 PERF-20261128-0v6s SG-20261128-77gd ADR-20261015-p3cx) do
      assert {:ok, _} = propose(w, record(id))
    end
  end

  test "refuses an identifier out of form", %{writer: w} do
    for id <- ~w(BR-0 UL-2026101-jvrn UL-20261015-JVRN UL-20261015-jvri UL-20261015-jvrnn) do
      assert ["identifier_form"] == broken_rules(propose(w, record(id))), id
    end
  end

  test "refuses a prefix that is not the record's kind", %{writer: w} do
    assert ["identifier_form"] ==
             broken_rules(propose(w, record("BR-20261128-aaaa", %{"kind" => "UC"})))
  end

  test "takes an identifier of its kind's prefix and a number", %{conn: c} do
    RecsService.Relate.transaction(c, fn tx ->
      RecsService.Relate.query!(tx, """
      CREATE (:Record:UL {id: 'UL-12', kind: 'UL', title: 't', text: 't',
                          recorded_at: datetime('2026-12-03T00:00:00.000000001Z')})
      """)

      rows =
        RecsService.Relate.query!(
          tx,
          File.read!(Path.join(RecsService.Rules.dir(), "identifier_form.cypher")),
          %{"stamp" => "2026-12-03T00:00:00.000000001Z"}
        )

      RecsService.Relate.rollback(tx, rows)
    end)
    |> then(fn {:error, rows} -> assert rows == [] end)
  end
end
