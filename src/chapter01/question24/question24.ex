defmodule Chapter01.Question24 do
  use Chapter01.Question

  def t1 do
    FST.new(
      start: :q1,
      delta: %{
        q1: %{"0" => {:q1, "0"}, "1" => {:q1, "0"}, "2" => {:q2, "1"}},
        q2: %{"0" => {:q1, "0"}, "1" => {:q2, "1"}, "2" => {:q2, "1"}}
      }
    )
  end

  def t2 do
    FST.new(
      start: :q1,
      delta: %{
        q1: %{"a" => {:q2, "1"}, "b" => {:q3, "1"}},
        q2: %{"a" => {:q3, "1"}, "b" => {:q1, "0"}},
        q3: %{"a" => {:q1, "0"}, "b" => {:q2, "1"}}
      }
    )
  end

  @inputs [
    a: {:t1, "011"},
    b: {:t1, "211"},
    c: {:t1, "121"},
    d: {:t1, "0202"},
    e: {:t2, "b"},
    f: {:t2, "bbab"},
    g: {:t2, "bbbbbb"},
    h: {:t2, ""}
  ]

  def inputs, do: @inputs

  @doc "`{states, output}` for a part."
  def answer(part) do
    {machine, w} = @inputs[part]
    FST.run(apply(__MODULE__, machine, []), w)
  end

  @impl true
  def diagrams, do: [{"T1", t1()}, {"T2", t2()}]
end
