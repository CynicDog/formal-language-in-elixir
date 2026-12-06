# formal-language-in-elixir

Study notes in code for Michael Sipser's *Introduction to the Theory of
Computation* (3rd ed.), written in Elixir.

The first part covers **Chapter 1, Regular Languages: Exercises 1.1–1.30**
(pp. 83–88). Every exercise is an Elixir module whose functions are the
answer: the DFA, NFA, regular expression, transducer, or pumping-lemma
strategy. Each answer is **tested**: the test suite compares it with an
independent plain-Elixir definition of the language on every string up to a
fixed length.

→ **[Chapter 1: overview and the 30 questions](src/chapter01/README.md)**

```
$ mix test                            # everything
Result: 119 passed (8 doctests, 111 tests)
$ mix test src/chapter01/question22   # one question
```

## Layout

```
src/chapter01/
├── README.md                 chapter overview, topic map, question index
├── chapter01.ex              shared setup for the questions
├── question01/
│   ├── README.md             problem, worked solution, state diagrams
│   ├── question01.ex         the solution as code (README.md is its @moduledoc)
│   └── question01_test.exs   checks the solution against the language's definition
├── question02/
└── … question30/

lib/formal_language/          the engine every chapter uses, one module per definition/theorem
  dfa.ex                      DFA (Def 1.5): run, complement, product (∩ ∪), minimise, equivalence
  nfa.ex                      NFA (Def 1.37): ε-closure, union/concat/star (Thm 1.45/1.47/1.49),
                              subset construction (Thm 1.39)
  reg_exp.ex                  regular expressions (Def 1.52): parser for the book's notation,
                              printer, regex → NFA (Lemma 1.55)
  gnfa.ex                     GNFA state elimination, DFA → regex (Lemma 1.60)
  fst.ex                      finite state transducers (Ex 1.24–1.27)
  pumping.ex                  the pumping lemma (Thm 1.70) as a game you can audit
  recipes.ex                  DFA design patterns: counters, parity, substring (KMP), prefix, suffix
  diagram.ex                  state diagrams as Mermaid (rendered by GitHub)
  words.ex                    Σ*, enumerated in shortlex order (the test oracle)
test/                         tests for the engine
```

Each question's `README.md` is the only copy of its write-up: the module
loads it as its documentation (`h Chapter01.Question06` in IEx), and
`mix chapter01.docs` redraws the diagrams below the README's marker line
without touching the text above it.

## Try it

```elixir
$ iex -S mix

iex> alias FormalLanguage.{DFA, NFA, RegExp, GNFA}

# Exercise 1.1: run M1 on aabb
iex> DFA.run(Chapter01.Question01.m1(), "aabb")
[:q1, :q2, :q3, :q1, :q1]

# The book's regex notation: ∪ (or |), *, +, ε, ∅, Σ
iex> r = RegExp.parse!("(0 ∪ 1)*000(0 ∪ 1)*")
iex> RegExp.matches?(r, "10001")
true

# Lemma 1.55 → Theorem 1.39 → minimise → Lemma 1.60, a full round trip
iex> d = r |> RegExp.to_nfa() |> NFA.to_dfa() |> DFA.minimize()
iex> IO.puts DFA.table(d)
  δ │ 0 │ 1
────┼───┼──
→ 0 │ 1 │ 0
  1 │ 2 │ 0
  2 │ 3 │ 0
 *3 │ 3 │ 3
iex> d |> GNFA.to_regex() |> RegExp.to_string()
"1*0(11*0)*0(11*0(11*0)*0)*0(0 ∪ 1)*"

# Exercise 1.29c: check the pumping-lemma proof for p = 5
iex> s = Chapter01.Question29.witness(:c, 5)
iex> FormalLanguage.Pumping.refute(&Chapter01.Question29.member?(:c, &1), s, 5)
{:ok, [{{"", "a", "aaa…"}, 0}, …]}
```

## How the answers are checked

A machine is only as good as its tests. Each language has a **spec**: a
direct definition that uses no automaton (string functions, counting, or
Elixir's own `Regex`). The tests then require

- **agreement**: machine and spec agree on all of Σ^≤n (usually n = 8–12);
- **minimality**, for the hand-designed DFAs of 1.6, 1.12, 1.13 and 1.22;
- **equivalence**, decided exactly with product DFAs, for conversions
  (NFA → DFA, regex → NFA, DFA → regex in every elimination order).

The tests have already caught one real mistake: a first version of the
comment-delimiter DFA in Exercise 1.22 accepted `/#/#/`.

The pumping-lemma proofs (1.29) cannot be fully checked by finite testing.
For each concrete p, the code plays the adversary: it tries every legal split
of the chosen string and confirms that some i pumps it out of the language.

## Notes

- Problem statements are paraphrased. The book's text and figures are not
  reproduced; keep your copy of the book open next to these files.
- Requires Elixir ≥ 1.15. There are no dependencies.
- Redraw the diagrams after editing a solution: `mix chapter01.docs`.
