defmodule Chapter01.Question22Test do
  use LangCase, async: true
  alias Chapter01.Question22

  doctest Chapter01.Question22

  test "DFA, regex and definition agree" do
    sigma = Question22.alphabet()
    assert_language(Question22.dfa(), &Question22.spec/1, sigma, 8)
    assert_regex(Question22.regex(), &Question22.spec/1, sigma, 8)
    assert_minimal(Question22.dfa())
  end

  test "edge cases around the delimiters" do
    refute Question22.spec("/#/")
    assert DFA.accepts?(Question22.dfa(), "/##/")
    refute DFA.accepts?(Question22.dfa(), "/#/#/")
    refute DFA.accepts?(Question22.dfa(), "/#a#/#/")
  end
end
