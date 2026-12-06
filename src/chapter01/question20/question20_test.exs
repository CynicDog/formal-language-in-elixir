defmodule Chapter01.Question20Test do
  use LangCase, async: true
  alias Chapter01.Question20

  doctest Chapter01.Question20

  test "members and non-members" do
    for {part, {src, members, others}} <- Question20.table() do
      for w <- members, do: assert(RegExp.matches?(src, w, ~w[a b]), "#{part}: #{inspect(w)} ∈ #{src}")
      for w <- others, do: refute(RegExp.matches?(src, w, ~w[a b]), "#{part}: #{inspect(w)} ∉ #{src}")
    end
  end
end
