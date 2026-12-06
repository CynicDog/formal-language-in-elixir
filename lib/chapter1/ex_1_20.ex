defmodule Chapter1.Ex1_20 do
  @moduledoc """
  ## Exercise 1.20

  For each language give two members and two non-members (Σ = {a, b}).

  ### Solution

  | part | expression | members | non-members |
  |---|---|---|---|
  | a | a\\*b\\* | `ab`, `aab` | `ba`, `aba` |
  | b | a(ba)\\*b | `ab`, `abab` | `a`, `ba` |
  | c | a\\* ∪ b\\* | `aa`, `bb` | `ab`, `ba` |
  | d | (aaa)\\* | ε, `aaa` | `a`, `aa` |
  | e | Σ\\*aΣ\\*bΣ\\*aΣ\\* | `aba`, `aaba` | `ab`, `bba` |
  | f | aba ∪ bab | `aba`, `bab` | `a`, `ab` |
  | g | (ε ∪ a)b | `b`, `ab` | ε, `aab` |
  | h | (a ∪ ba ∪ bb)Σ\\* | `a`, `ba` | ε, `b` |

  Things to notice: ε belongs to (a), (c) and (d) — every starred expression
  contains it. In (e) the expression asks for the *subsequence* a…b…a, not
  the substring `aba`, so `aabba` is also a member. In (h) a member either
  starts with `a`, or starts with `b` and has length at least 2 — so `b`
  alone is out.

  The test checks every entry of `table/0` with the regex matcher.
  """
  use Chapter1.Exercise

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
