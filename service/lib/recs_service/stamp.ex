defmodule RecsService.Stamp do
  def nine(nil), do: nil

  def nine(stamp) do
    case Regex.run(~r/^(.*T\d\d:\d\d:\d\d)(?:\.(\d{1,9}))?Z$/, stamp) do
      [_, seconds] -> seconds <> ".000000000Z"
      [_, seconds, fraction] -> seconds <> "." <> String.pad_trailing(fraction, 9, "0") <> "Z"
      nil -> stamp
    end
  end
end
