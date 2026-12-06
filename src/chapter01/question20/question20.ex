defmodule Chapter01.Question20 do
  use Chapter01.Question

  def table do
    [
      a: {"a*b*", ~w[ab aab], ~w[ba aba]},
      b: {"a(ba)*b", ~w[ab abab], ~w[a ba]},
      c: {"a* ∪ b*", ~w[aa bb], ~w[ab ba]},
      d: {"(aaa)*", ["", "aaa"], ~w[a aa]},
      e: {"Σ*aΣ*bΣ*aΣ*", ~w[aba aaba], ~w[ab bba]},
      f: {"aba ∪ bab", ~w[aba bab], ~w[a ab]},
      g: {"(ε ∪ a)b", ~w[b ab], ["", "aab"]},
      h: {"(a ∪ ba ∪ bb)Σ*", ~w[a ba], ["", "b"]}
    ]
  end
end
