ExUnit.start()

defmodule LangCase do
  @moduledoc """
  Shared assertions: a machine is correct when it agrees with the plain
  definition of its language on every string up to a fixed length.
  """
  use ExUnit.CaseTemplate

  using do
    quote do
      import LangCase
      alias FormalLanguage.{DFA, NFA, RegExp, GNFA, FST, Pumping, Recipes, Words}
    end
  end

  alias FormalLanguage.{DFA, NFA, RegExp, Words}

  @doc "Membership function for any machine or expression."
  def member_fun(%DFA{} = m), do: &DFA.accepts?(m, &1)
  def member_fun(%NFA{} = n), do: &NFA.accepts?(n, &1)
  def member_fun(fun) when is_function(fun, 1), do: fun

  @doc "Asserts `machine` and `spec` agree on Σ^≤n; reports the first counterexample."
  def assert_language(machine, spec, alphabet, n \\ 8) do
    accepts? = member_fun(machine)

    case Enum.find(Words.upto(alphabet, n), &(accepts?.(&1) != spec.(&1))) do
      nil -> :ok
      w -> ExUnit.Assertions.flunk("disagree on #{inspect(w)}: machine says #{accepts?.(w)}")
    end
  end

  @doc "Asserts a regular expression (source or AST) matches `spec` on Σ^≤n."
  def assert_regex(regex, spec, alphabet, n \\ 8) do
    nfa = RegExp.to_nfa(regex, alphabet)
    assert_language(nfa, spec, alphabet, n)
  end

  @doc "Asserts a DFA has no redundant states."
  def assert_minimal(%DFA{} = m) do
    ExUnit.Assertions.assert(
      DFA.size(m) == DFA.size(DFA.minimize(m)),
      "DFA has #{DFA.size(m)} states but the minimal one has #{DFA.size(DFA.minimize(m))}"
    )
  end
end
