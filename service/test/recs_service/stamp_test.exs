defmodule RecsService.StampTest do
  use ExUnit.Case, async: true

  alias RecsService.Stamp

  # ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond
  test "a stamp Relate gives with its trailing zeros dropped carries nine digits" do
    assert Stamp.nine("2026-11-28T13:43:22.51666736Z") == "2026-11-28T13:43:22.516667360Z"
  end

  # ADR-151 §Decision, §Consequences: Pass each version as a string, to the nanosecond
  test "a stamp Relate gives with no fraction carries nine zeros" do
    assert Stamp.nine("2026-11-28T13:43:22Z") == "2026-11-28T13:43:22.000000000Z"
  end

  # ADR-151 §Consequences: Pass each version as a string, to the nanosecond
  test "a stamp with nine digits is unchanged" do
    assert Stamp.nine("2026-11-28T13:43:22.516667361Z") == "2026-11-28T13:43:22.516667361Z"
  end

  test "nil stays nil" do
    assert Stamp.nine(nil) == nil
  end
end
