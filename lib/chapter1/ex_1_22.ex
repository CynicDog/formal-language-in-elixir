defmodule Chapter1.Ex1_22 do
  @moduledoc """
  ## Exercise 1.22

  Delimited comments `/# … #/`. Let C be the language of valid comments over
  Σ = {a, b, /, #}: a member begins with `/#`, ends with `#/`, and has no
  `#/` in between. (a) Give a DFA for C. (b) Give a regular expression.

  ### Solution

  Read the condition carefully: the only occurrence of `#/` must be the
  closing one, so even `/#/` (where the opening `#` and a `/` touch) is
  not a comment.

  **(a)** After the opener, remember whether the last symbol was `#`:

  | state | meaning | a, b | / | # |
  |---|---|---|---|---|
  | `s0` (start) | nothing read | dead | `s1` | dead |
  | `s1` | read `/` | dead | dead | `open` |
  | `open` | read the opener `/#` | `body` | dead | `hash` |
  | `body` | inside, last symbol not `#` | `body` | `body` | `hash` |
  | `hash` | inside, last symbol `#` | `body` | `done` | `hash` |
  | `done` (accept) | read `#/` | dead | dead | dead |
  | `dead` | | dead | dead | dead |

  `open` is the subtle state. The opener's `#` followed by `/` already
  forms a `#/`, so a `/` there is fatal — `open` cannot be `hash` (which
  would accept `/#/`) nor `body` (which would accept `/#/#/`). That makes
  seven states, and the test confirms none can be merged.

  **(b)** Write the comment as `/#` z `/` where z ends in `#` and the string
  `#z` contains no `#/`. In such a z, each run of #'s is followed by `a` or
  `b` (never `/`), except the final run. That gives

      /#(#*(a ∪ b)(a ∪ b ∪ /)*)*#+/

  The tests check the DFA, the expression and the definition against each
  other on all ≈ 87 000 strings of length ≤ 8, and that the DFA is
  minimal.
  """
  use Chapter1.Exercise

  @sigma ["a", "b", "/", "#"]
  def alphabet, do: @sigma

  def dfa do
    DFA.new(
      start: :s0,
      accept: [:done],
      delta: %{
        s0: %{"/" => :s1, ["a", "b", "#"] => :dead},
        s1: %{"#" => :open, ["a", "b", "/"] => :dead},
        open: %{["a", "b"] => :body, "#" => :hash, "/" => :dead},
        body: %{["a", "b", "/"] => :body, "#" => :hash},
        hash: %{["a", "b"] => :body, "/" => :done, "#" => :hash},
        done: %{@sigma => :dead},
        dead: %{@sigma => :dead}
      }
    )
  end

  def regex, do: RegExp.parse!("/#(#*(a ∪ b)(a ∪ b ∪ /)*)*#+/")

  def spec(w) do
    String.length(w) >= 4 and String.starts_with?(w, "/#") and String.ends_with?(w, "#/") and
      not String.contains?(String.slice(w, 0..-2//1), "#/")
  end

  @impl true
  def diagrams, do: [{"C", dfa()}]
end
