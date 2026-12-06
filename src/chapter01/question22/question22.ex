defmodule Chapter01.Question22 do
  use Chapter01.Question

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
