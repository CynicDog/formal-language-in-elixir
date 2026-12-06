defmodule Chapter01.Question25 do
  use Chapter01.Question

  @doc "The five components of an FST, in the order of the definition."
  def components(%FST{} = t),
    do: {t.states, t.input_alphabet, t.output_alphabet, t.delta, t.start}
end
