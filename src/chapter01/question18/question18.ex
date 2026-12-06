defmodule Chapter01.Question18 do
  use Chapter01.Question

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

  def parts, do: Chapter01.Question06.parts()
  def source(part), do: Map.fetch!(@regexes, part)
  def regex(part), do: RegExp.parse!(source(part))
end
