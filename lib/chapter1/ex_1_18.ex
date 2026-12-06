defmodule Chapter1.Ex1_18 do
  @moduledoc """
  ## Exercise 1.18

  Give regular expressions generating the languages of Exercise 1.6
  (Σ = {0, 1}; Σ stands for (0 ∪ 1)).

  ### Solution

  | part | language | regular expression |
  |---|---|---|
  | a | begins with 1, ends with 0 | `1Σ*0` |
  | b | at least three 1s | `Σ*1Σ*1Σ*1Σ*` |
  | c | contains `0101` | `Σ*0101Σ*` |
  | d | length ≥ 3, third symbol 0 | `ΣΣ0Σ*` |
  | e | 0 and odd length, or 1 and even length | `0(ΣΣ)* ∪ 1Σ(ΣΣ)*` |
  | f | no `110` | `(0 ∪ 10)*1*` |
  | g | length ≤ 5 | `(Σ ∪ ε)(Σ ∪ ε)(Σ ∪ ε)(Σ ∪ ε)(Σ ∪ ε)` |
  | h | except `11` and `111` | `ε ∪ 1 ∪ (ε ∪ 1 ∪ 11 ∪ 111)0Σ* ∪ 1111Σ*` |
  | i | odd positions are 1 | `(1Σ)*(ε ∪ 1)` |
  | j | ≥ two 0s, ≤ one 1 | `000* ∪ 000*10* ∪ 0100* ∪ 1000*` |
  | k | {ε, 0} | `ε ∪ 0` |
  | l | even # of 0s or exactly two 1s | `1*(01*01*)* ∪ 0*10*10*` |
  | m | ∅ | `∅` |
  | n | all but ε | `ΣΣ*` |

  Some reasoning:

    * **(f)** In a string without `110`, every 1 that is followed by a 0 is
      a *single* 1. So the string is built from blocks `0` and `10`, then
      may end with a run of 1s.
    * **(h)** Classify by the first 0: none (then ε, `1`, or ≥ four 1s), or
      after 0–3 leading 1s (then anything may follow).
    * **(j)** Without a 1: two or more 0s. With one 1: split by how many 0s
      come before it (≥ 2; exactly 1 then ≥ 1 after; none then ≥ 2 after).
    * **(l)** `1*(01*01*)*` pairs up the 0s.
  """
  use Chapter1.Exercise

  @regexes %{
    a: "1Σ*0",
    b: "Σ*1Σ*1Σ*1Σ*",
    c: "Σ*0101Σ*",
    d: "ΣΣ0Σ*",
    e: "0(ΣΣ)* ∪ 1Σ(ΣΣ)*",
    f: "(0 ∪ 10)*1*",
    g: "(Σ ∪ ε)(Σ ∪ ε)(Σ ∪ ε)(Σ ∪ ε)(Σ ∪ ε)",
    h: "ε ∪ 1 ∪ (ε ∪ 1 ∪ 11 ∪ 111)0Σ* ∪ 1111Σ*",
    i: "(1Σ)*(ε ∪ 1)",
    j: "000* ∪ 000*10* ∪ 0100* ∪ 1000*",
    k: "ε ∪ 0",
    l: "1*(01*01*)* ∪ 0*10*10*",
    m: "∅",
    n: "ΣΣ*"
  }

  def parts, do: Chapter1.Ex1_06.parts()
  def source(part), do: Map.fetch!(@regexes, part)
  def regex(part), do: RegExp.parse!(source(part))
end
