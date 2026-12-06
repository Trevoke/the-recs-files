defmodule RecsDb.RecordTextTest do
  use ExUnit.Case, async: true

  alias RecsDb.RecordText

  defp form(kind, text, cites \\ []), do: RecordText.form(kind, String.split(text, "\n"), cites)

  @uc """
  ** Primary actor
  Record keeper

  ** Scope
  The recs files

  ** Level
  User goal

  ** Trigger
  A record keeper sends a proposal for review.

  ** Main success scenario
  1. The record keeper asks the agent for a proposal.
  2. The agent shows the record keeper the proposal.

  ** Extensions
  2a. The proposal does not stand:
      2a1. The agent says so; the use case fails.
  """

  # IO-20261205-t426: A use case's text gives its fields and parts by its section headings and the keys of its lines
  test "a use case's fields are the bodies of their sections" do
    assert {:ok, fields, _} = form("UC", @uc)

    assert fields == %{
             "actor" => "Record keeper",
             "scope" => "The recs files",
             "level" => "User goal",
             "trigger" => "A record keeper sends a proposal for review."
           }
  end

  # IO-20261205-t426: A use case's text gives its fields and parts by its section headings and the keys of its lines
  test "a use case's steps and extensions are its parts, an extension's text without its final colon" do
    assert {:ok, _, parts} = form("UC", @uc)

    assert parts == [
             %{
               "kind" => "Step",
               "key" => "1",
               "text" => "The record keeper asks the agent for a proposal."
             },
             %{
               "kind" => "Step",
               "key" => "2",
               "text" => "The agent shows the record keeper the proposal."
             },
             %{"kind" => "Extension", "key" => "2a", "text" => "The proposal does not stand"},
             %{
               "kind" => "Step",
               "key" => "2a1",
               "text" => "The agent says so; the use case fails."
             }
           ]
  end

  # IO-20261205-t426: A use case's text gives its fields and parts by its section headings and the keys of its lines
  test "an interest gives its key, its stakeholder and its text; a variation its key after var" do
    text =
      "** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Stakeholders and interests\n- i1. Record keeper – wants the records to hold.\n" <>
        "** Main success scenario\n1. x\n** Technology and data variations\nvar 1a. Over HTTP.\n"

    assert {:ok, _, [interest, _step, variation]} = form("UC", text)

    assert interest == %{
             "kind" => "Interest",
             "key" => "i1",
             "stakeholder" => "Record keeper",
             "text" => "wants the records to hold."
           }

    assert variation == %{"kind" => "Variation", "key" => "var 1a", "text" => "Over HTTP."}
  end

  # IO-20261205-t426: A use case's text gives its fields and parts by its section headings and the keys of its lines
  test "a field's lines are joined by a space, its backquotes taken out" do
    text =
      "** Primary actor\nRecord\nkeeper\n** Scope\n`The recs files`\n** Level\nL\n** Main success scenario\n1. x\n"

    assert {:ok, %{"actor" => "Record keeper", "scope" => "The recs files"}, _} = form("UC", text)
  end

  # IO-20261203-tjhx: A block is read whole, from its begin line to its end line
  test "no line of a block is read as a part" do
    text =
      "** Primary actor\nA\n** Scope\nS\n** Level\nL\n** Main success scenario\n1. x\n#+begin_example\n2. not a step\n#+end_example\n"

    assert {:ok, _, [%{"key" => "1"}]} = form("UC", text)
  end
end
