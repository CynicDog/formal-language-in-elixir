defmodule Chapter1 do
  @moduledoc """
  Solutions to the **Exercises** of Chapter 1, *Regular Languages*, of
  Michael Sipser's *Introduction to the Theory of Computation* (3rd ed.),
  pp. 83–88.

  Every exercise is a module `Chapter1.Ex1_NN`. Its `@moduledoc` restates the
  task and explains the solution; its functions *are* the solution — the
  machines, expressions and proof strategies — and `test/chapter1/` checks
  each one against an independent, plain-Elixir definition of the language
  on every string up to a fixed length.

  Run `mix chapter1.docs` to regenerate `docs/chapter1/` with state diagrams.
  """

  @exercises Enum.map(
               1..30,
               &Module.concat(Chapter1, "Ex1_" <> String.pad_leading("#{&1}", 2, "0"))
             )

  @doc "The exercise modules, in order."
  def exercises, do: @exercises
end

defmodule Chapter1.Exercise do
  @moduledoc """
  Behaviour shared by the exercise modules.

  `diagrams/0` lists the machines worth drawing, as `{caption, machine}`.
  """

  @callback diagrams() :: [{String.t(), struct}]

  defmacro __using__(_opts) do
    quote do
      @behaviour Chapter1.Exercise
      alias FormalLanguage.{DFA, NFA, RegExp, GNFA, FST, Pumping, Recipes, Words}

      @impl Chapter1.Exercise
      def diagrams, do: []
      defoverridable diagrams: 0
    end
  end
end

defmodule Chapter1.Spec do
  @moduledoc """
  Plain-Elixir membership tests for languages built with the regular
  operations. The tests use them as *independent* specifications: they never
  touch an automaton.
  """

  @doc "w ∈ AB, where A and B are given as predicates."
  def concat?(a?, b?, w) do
    n = String.length(w)
    Enum.any?(0..n, fn i -> a?.(String.slice(w, 0, i)) and b?.(String.slice(w, i, n)) end)
  end

  @doc "w ∈ A*, by dynamic programming over prefixes."
  def star?(a?, w) do
    n = String.length(w)

    Enum.reduce(1..n//1, %{0 => true}, fn j, ok ->
      Map.put(ok, j, Enum.any?(0..(j - 1), &(ok[&1] and a?.(String.slice(w, &1, j - &1)))))
    end)
    |> Map.fetch!(n)
  end
end
