defmodule FormalLanguage.Diagram do
  @moduledoc """
  State diagrams as [Mermaid](https://mermaid.js.org) flowcharts, which GitHub
  renders inline in Markdown — so the "give the state diagram" exercises have
  real diagrams in `docs/`.

  Conventions follow the book: an arrow from nowhere marks the start state,
  accept states are double circles, and parallel arrows are merged into one
  arrow labelled `a,b`.
  """

  alias FormalLanguage.{DFA, FST, NFA, Show, Words}

  @doc "Mermaid source for a DFA, NFA or FST."
  @spec mermaid(DFA.t() | NFA.t() | FST.t()) :: String.t()
  def mermaid(%DFA{} = m) do
    edges = for {q, row} <- m.delta, {a, r} <- row, do: {q, a, r}
    render(m.states, m.start, m.accept, edges, Words.sort(m.alphabet))
  end

  def mermaid(%NFA{} = n) do
    render(n.states, n.start, n.accept, NFA.transitions(n), Words.sort(n.alphabet))
  end

  def mermaid(%FST{} = t) do
    edges = for {q, row} <- t.delta, {a, {r, b}} <- row, do: {q, "#{a}/#{b}", r}
    render(t.states, t.start, MapSet.new(), edges, nil)
  end

  defp render(states, start, accept, edges, sigma) do
    order = [start | states |> Enum.reject(&(&1 == start)) |> Enum.sort_by(&natural/1)]
    id = order |> Enum.with_index() |> Map.new(fn {q, i} -> {q, "s#{i}"} end)

    nodes =
      for q <- order do
        label = escape(Show.state(q))

        if MapSet.member?(accept, q),
          do: "  #{id[q]}(((\"#{label}\")))",
          else: "  #{id[q]}((\"#{label}\"))"
      end

    arrows =
      edges
      |> Enum.group_by(fn {q, _, r} -> {q, r} end, fn {_, a, _} -> a end)
      |> Enum.sort_by(fn {{q, r}, _} ->
        {Enum.find_index(order, &(&1 == q)), Enum.find_index(order, &(&1 == r))}
      end)
      |> Enum.map(fn {{q, r}, labels} ->
        "  #{id[q]} -->|\"#{escape(edge_label(labels, sigma))}\"| #{id[r]}"
      end)

    Enum.join(
      ["flowchart LR", "  start[\" \"]:::hidden --> #{id[start]}" | nodes] ++
        arrows ++ ["  classDef hidden fill:none,stroke:none"],
      "\n"
    )
  end

  # "q2" before "q10"
  defp natural(q) when is_binary(q) do
    case Integer.parse(String.trim_leading(q, "q")) do
      {n, ""} -> {0, n, q}
      _ -> {1, 0, q}
    end
  end

  defp natural(q), do: {1, 0, q}

  defp edge_label(labels, sigma) do
    labels = Enum.sort_by(labels, &if(&1 == :eps, do: "", else: &1))

    if sigma && length(sigma) > 2 && Enum.sort(labels) == sigma,
      do: "Σ",
      else: Enum.map_join(labels, ",", &if(&1 == :eps, do: "ε", else: &1))
  end

  defp escape(s), do: s |> String.replace("#", "#35;") |> String.replace("\"", "#quot;")

  @doc "Wrap Mermaid source in a fenced Markdown block."
  @spec markdown(DFA.t() | NFA.t() | FST.t()) :: String.t()
  def markdown(machine), do: "```mermaid\n" <> mermaid(machine) <> "\n```"
end
