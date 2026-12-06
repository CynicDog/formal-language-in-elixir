defmodule FormalLanguage.RegExp do
  @moduledoc """
  Regular expressions — Definition 1.52.

  R is a regular expression if R is

    1. `a` for some a ∈ Σ             — `{:sym, a}`
    2. ε                              — `:eps`
    3. ∅                              — `:empty`
    4. (R1 ∪ R2)                      — `{:union, r1, r2}`
    5. (R1 R2)                        — `{:concat, r1, r2}`
    6. (R1*)                          — `{:star, r1}`

  plus the shorthands R⁺ = RR* (`{:plus, r}`) and Σ (`:sigma`, any one symbol).

  ## Notation accepted by `parse!/1`

  The textbook's notation, typed on a keyboard:

  | book | here           |
  |------|----------------|
  | ∪    | `∪` or `\\|`    |
  | R*   | `R*`           |
  | R⁺   | `R+`           |
  | ε, ∅, Σ | `ε`, `∅`, `Σ` |

  Precedence is star/plus > concatenation > union, as in the book.
  Whitespace is ignored; every other character is a symbol.

      iex> alias FormalLanguage.RegExp
      iex> r = RegExp.parse!("(0 ∪ 1)*000(0 ∪ 1)*")
      iex> RegExp.matches?(r, "1000")
      true
      iex> RegExp.to_string(r)
      "(0 ∪ 1)*000(0 ∪ 1)*"
  """

  alias FormalLanguage.{NFA, Words}

  @type t ::
          :empty
          | :eps
          | :sigma
          | {:sym, String.t()}
          | {:union, t, t}
          | {:concat, t, t}
          | {:star, t}
          | {:plus, t}

  # ---------------------------------------------------------------------------
  # Parsing
  # ---------------------------------------------------------------------------

  @special ~w[( ) * + ∪ | ε ∅ Σ]

  @doc "Parse the textbook notation into an AST. Raises on syntax errors."
  @spec parse!(String.t()) :: t
  def parse!(source) do
    tokens = source |> String.graphemes() |> Enum.reject(&(String.trim(&1) == ""))

    case parse_union(tokens) do
      {r, []} -> r
      {_, rest} -> raise ArgumentError, "unexpected #{Enum.join(rest)} in #{inspect(source)}"
    end
  end

  defp parse_union(tokens) do
    {left, rest} = parse_concat(tokens)
    union_tail(left, rest)
  end

  defp union_tail(left, [op | rest]) when op in ["∪", "|"] do
    {right, rest} = parse_concat(rest)
    union_tail({:union, left, right}, rest)
  end

  defp union_tail(left, rest), do: {left, rest}

  defp parse_concat(tokens) do
    case parse_postfix(tokens) do
      nil -> raise ArgumentError, "empty operand before #{inspect(Enum.join(tokens))}"
      {first, rest} -> concat_tail(first, rest)
    end
  end

  defp concat_tail(left, rest) do
    case parse_postfix(rest) do
      nil -> {left, rest}
      {right, rest} -> concat_tail({:concat, left, right}, rest)
    end
  end

  defp parse_postfix(tokens) do
    case parse_atom(tokens) do
      nil -> nil
      {atom, rest} -> postfix_tail(atom, rest)
    end
  end

  defp postfix_tail(r, ["*" | rest]), do: postfix_tail({:star, r}, rest)
  defp postfix_tail(r, ["+" | rest]), do: postfix_tail({:plus, r}, rest)
  defp postfix_tail(r, rest), do: {r, rest}

  defp parse_atom(["(" | rest]) do
    case parse_union(rest) do
      {r, [")" | rest]} -> {r, rest}
      _ -> raise ArgumentError, "missing )"
    end
  end

  defp parse_atom(["ε" | rest]), do: {:eps, rest}
  defp parse_atom(["∅" | rest]), do: {:empty, rest}
  defp parse_atom(["Σ" | rest]), do: {:sigma, rest}
  defp parse_atom([t | rest]) when t not in @special, do: {{:sym, t}, rest}
  defp parse_atom(_), do: nil

  # ---------------------------------------------------------------------------
  # Printing
  # ---------------------------------------------------------------------------

  @doc "Render in the textbook's notation with as few parentheses as possible."
  @spec to_string(t) :: String.t()
  def to_string(r), do: show(r, 0)

  # precedence levels: 0 union, 1 concat, 2 postfix/atom
  defp show(:empty, _), do: "∅"
  defp show(:eps, _), do: "ε"
  defp show(:sigma, _), do: "Σ"
  defp show({:sym, a}, _), do: a
  defp show({:union, r, s}, p), do: paren(show(r, 0) <> " ∪ " <> show(s, 0), p > 0)
  defp show({:concat, r, s}, p), do: paren(show(r, 1) <> show(s, 1), p > 1)
  defp show({:star, r}, _), do: show(r, 2) <> "*"
  defp show({:plus, r}, _), do: show(r, 2) <> "+"

  defp paren(s, true), do: "(" <> s <> ")"
  defp paren(s, false), do: s

  # ---------------------------------------------------------------------------
  # Simplifying constructors (used by the GNFA conversion)
  # ---------------------------------------------------------------------------

  @doc "R1 ∪ R2, simplified with ∅ ∪ R = R and R ∪ R = R."
  @spec union(t, t) :: t
  def union(:empty, r), do: r
  def union(r, :empty), do: r
  def union(r, r), do: r
  def union(:eps, {:star, _} = r), do: r
  def union({:star, _} = r, :eps), do: r
  def union(r, s), do: {:union, r, s}

  @doc "R1 R2, simplified with ∅R = R∅ = ∅ and εR = Rε = R."
  @spec concat(t, t) :: t
  def concat(:empty, _), do: :empty
  def concat(_, :empty), do: :empty
  def concat(:eps, r), do: r
  def concat(r, :eps), do: r
  def concat(r, s), do: {:concat, r, s}

  @doc "R*, simplified with ∅* = ε* = ε and R** = R*."
  @spec star(t) :: t
  def star(:empty), do: :eps
  def star(:eps), do: :eps
  def star({:star, _} = r), do: r
  def star(r), do: {:star, r}

  @doc "Union of a list of expressions (∅ for the empty list)."
  @spec union_all([t]) :: t
  def union_all(rs), do: Enum.reduce(rs, :empty, &union(&2, &1))

  @doc "A word as a regular expression (ε for the empty word)."
  @spec word(String.t()) :: t
  def word(w),
    do: w |> Words.symbols() |> Enum.map(&{:sym, &1}) |> Enum.reduce(:eps, &concat(&2, &1))

  # ---------------------------------------------------------------------------
  # Lemma 1.55 — regular expression to NFA
  # ---------------------------------------------------------------------------

  @doc "The alphabet symbols mentioned in `r`."
  @spec symbols(t) :: MapSet.t(String.t())
  def symbols({:sym, a}), do: MapSet.new([a])
  def symbols({op, r, s}) when op in [:union, :concat], do: MapSet.union(symbols(r), symbols(s))
  def symbols({op, r}) when op in [:star, :plus], do: symbols(r)
  def symbols(_), do: MapSet.new()

  @doc """
  Lemma 1.55: build an NFA for R by structural recursion.

    * `a`  → two states, q1 --a--> q2, accept q2
    * `ε`  → one accepting state
    * `∅`  → one non-accepting state
    * `R1 ∪ R2`, `R1 R2`, `R1*` → Theorems 1.45, 1.47, 1.49
    * `R⁺` → the NFA for R R*
    * `Σ`  → q1 --a--> q2 for every a ∈ Σ

  `alphabet` defaults to the symbols occurring in `r`; it is required when
  `r` uses Σ.
  """
  @spec to_nfa(t | String.t(), Enumerable.t() | nil) :: NFA.t()
  def to_nfa(r, alphabet \\ nil)
  def to_nfa(source, alphabet) when is_binary(source), do: to_nfa(parse!(source), alphabet)

  def to_nfa(r, alphabet) do
    sigma = MapSet.new(alphabet || symbols(r))
    %{build(r, sigma) | alphabet: sigma}
  end

  defp build({:sym, a}, sigma), do: atom_nfa([a], sigma)
  defp build(:sigma, sigma), do: atom_nfa(Enum.sort(sigma), sigma)

  defp build(:eps, sigma),
    do: %NFA{
      states: MapSet.new([:q1]),
      alphabet: sigma,
      delta: %{},
      start: :q1,
      accept: MapSet.new([:q1])
    }

  defp build(:empty, sigma),
    do: %NFA{
      states: MapSet.new([:q1]),
      alphabet: sigma,
      delta: %{},
      start: :q1,
      accept: MapSet.new()
    }

  defp build({:union, r, s}, sigma), do: NFA.union(build(r, sigma), build(s, sigma))
  defp build({:concat, r, s}, sigma), do: NFA.concat(build(r, sigma), build(s, sigma))
  defp build({:star, r}, sigma), do: NFA.star(build(r, sigma))
  defp build({:plus, r}, sigma), do: build({:concat, r, {:star, r}}, sigma)

  defp atom_nfa(symbols, sigma) do
    %NFA{
      states: MapSet.new([:q1, :q2]),
      alphabet: sigma,
      delta: %{q1: Map.new(symbols, &{&1, MapSet.new([:q2])})},
      start: :q1,
      accept: MapSet.new([:q2])
    }
  end

  @doc "Does `w` belong to L(R)?"
  @spec matches?(t | String.t(), String.t(), Enumerable.t() | nil) :: boolean
  def matches?(r, w, alphabet \\ nil) do
    sigma = alphabet || MapSet.union(symbols(normalize(r)), MapSet.new(Words.symbols(w)))
    NFA.accepts?(to_nfa(r, sigma), w)
  end

  defp normalize(source) when is_binary(source), do: parse!(source)
  defp normalize(r), do: r

  @doc "The minimal DFA for L(R) over `alphabet` (handy for equivalence checks)."
  @spec to_dfa(t | String.t(), Enumerable.t() | nil) :: FormalLanguage.DFA.t()
  def to_dfa(r, alphabet \\ nil),
    do: r |> to_nfa(alphabet) |> NFA.to_dfa() |> FormalLanguage.DFA.minimize()

  @doc "Do two regular expressions generate the same language over `alphabet`?"
  @spec equivalent?(t | String.t(), t | String.t(), Enumerable.t()) :: boolean
  def equivalent?(r, s, alphabet),
    do: FormalLanguage.DFA.equivalent?(to_dfa(r, alphabet), to_dfa(s, alphabet))
end
