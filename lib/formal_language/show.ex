defmodule FormalLanguage.Show do
  @moduledoc false
  # Pretty-printing of states and tables, shared by the machine modules.

  @doc "Human-readable name of a state."
  def state(q) when is_atom(q), do: Atom.to_string(q)
  def state(q) when is_binary(q), do: q
  def state(q) when is_integer(q), do: Integer.to_string(q)

  def state(%MapSet{} = s) do
    if MapSet.size(s) == 0,
      do: "∅",
      else: "{" <> (s |> Enum.sort() |> Enum.map_join(",", &state/1)) <> "}"
  end

  def state(t) when is_tuple(t),
    do: "(" <> (t |> Tuple.to_list() |> Enum.map_join(",", &state/1)) <> ")"

  def state(other), do: inspect(other)

  @doc "Left-aligned text grid with a rule under the header row."
  def grid([header | _] = rows) do
    widths =
      rows
      |> Enum.map(fn row -> Enum.map(row, &String.length/1) end)
      |> Enum.zip_with(&Enum.max/1)

    line = fn row ->
      row
      |> Enum.zip(widths)
      |> Enum.map_join(" │ ", fn {cell, w} -> String.pad_trailing(cell, w) end)
      |> String.trim_trailing()
    end

    rule = widths |> Enum.map(&String.duplicate("─", &1)) |> Enum.join("─┼─")
    Enum.join([line.(header), rule | Enum.map(tl(rows), line)], "\n")
  end
end
