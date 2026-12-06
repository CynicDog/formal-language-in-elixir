defmodule Chapter01.Question18Test do
  use LangCase, async: true
  alias Chapter01.Question18

  doctest Chapter01.Question18

  alias Chapter01.Question06

  for part <- Question18.parts() do
    test "(#{part}) generates the language of 1.6#{part}" do
      part = unquote(part)
      assert_regex(Question18.regex(part), &Question06.spec(part, &1), ~w[0 1], 9)
    end
  end
end
