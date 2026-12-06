defmodule Chapter01.Question29Test do
  use LangCase, async: true
  alias Chapter01.Question29

  doctest Chapter01.Question29

  for part <- [:a, :b, :c] do
    test "(#{part}) every split of the chosen string pumps out, for p = 1..6" do
      part = unquote(part)

      for p <- 1..6 do
        s = Question29.witness(part, p)
        assert {:ok, kills} = Pumping.refute(&Question29.member?(part, &1), s, p)
        assert length(kills) == length(Pumping.splits(s, p))
      end
    end
  end

  test "(b) the naive choice s = a^3p fails" do
    p = 3
    s = String.duplicate("a", 3 * p)
    assert {:survives, _} = Pumping.refute(&Question29.member?(:b, &1), s, p)
  end
end
