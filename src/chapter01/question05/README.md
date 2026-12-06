# Exercise 1.5 — Complements of simpler languages

> Sipser, *Introduction to the Theory of Computation*, 3rd ed., Exercise 1.5 (p. 84).
> The book gives solutions to parts (a) and (b) on p. 96.

## Problem

Each language below is the **complement of a simpler language**. For each
part:

1. construct a DFA for the simpler language, then
2. use it to give the state diagram of a DFA for the language given.

In all parts $`\Sigma = \lbrace \mathtt{a}, \mathtt{b} \rbrace`$.

- **(a)** $`\lbrace w \mid w \text{ does not contain the substring } \mathtt{ab} \rbrace`$
- **(b)** $`\lbrace w \mid w \text{ does not contain the substring } \mathtt{baba} \rbrace`$
- **(c)** $`\lbrace w \mid w \text{ contains neither the substring } \mathtt{ab} \text{ nor } \mathtt{ba} \rbrace`$
- **(d)** $`\lbrace w \mid w \text{ is any string not in } \mathtt{a}^{\ast}\mathtt{b}^{\ast} \rbrace`$
- **(e)** $`\lbrace w \mid w \text{ is any string not in } (\mathtt{ab}^{+})^{\ast} \rbrace`$
- **(f)** $`\lbrace w \mid w \text{ is any string not in } \mathtt{a}^{\ast} \cup \mathtt{b}^{\ast} \rbrace`$
- **(g)** $`\lbrace w \mid w \text{ is any string that doesn't contain exactly two } \mathtt{a}\text{'s} \rbrace`$
- **(h)** $`\lbrace w \mid w \text{ is any string except } \mathtt{a} \text{ and } \mathtt{b} \rbrace`$

## Background

**Complement of a DFA** (Exercise 1.14a). If
$`M = (Q, \Sigma, \delta, q_0, F)`$ recognizes $`B`$, then

```math
\overline{M} = (Q, \Sigma, \delta, q_0, Q \setminus F)
```

recognizes $`\overline{B} = \Sigma^{\ast} \setminus B`$. This works because
$`\delta`$ is **total**: every input string leads to exactly one state, and
exactly one of $`M`$, $`\overline{M}`$ accepts there.

Two consequences:

- The DFA for the simpler language must have **every** transition. The
  "dead" (trap) state you might leave out of a diagram must be there. After
  complementing, it becomes an *accepting* state that collects every string
  that has already failed the simpler test.
- The same trick does **not** work for NFAs (Exercise 1.14b).

## Solution

For each part, the DFA for the simpler language is given; the answer is the
same machine with accept and non-accept states swapped.

### (a) does not contain `ab`

Simpler language: contains `ab`. The states record how much of `ab` has been
seen at the end of the input so far:

| state | `a` | `b` |
|---|---|---|
| → $`s_0`$ (no progress) | $`s_1`$ | $`s_0`$ |
| $`s_1`$ (just read `a`) | $`s_1`$ | $`s_2`$ |
| \* $`s_2`$ (found `ab`) | $`s_2`$ | $`s_2`$ |

Answer: accept $`\lbrace s_0, s_1 \rbrace`$. Equivalently, the language is
$`\mathtt{b}^{\ast}\mathtt{a}^{\ast}`$.

### (b) does not contain `baba`

Simpler language: contains `baba`. State $`s_i`$ means "the longest suffix of
the input that is a prefix of `baba` has length $`i`$". On a mismatch the
machine falls back to the longest prefix that is still possible.

| state | `a` | `b` |
|---|---|---|
| → $`s_0`$ | $`s_0`$ | $`s_1`$ |
| $`s_1`$ (`b`) | $`s_2`$ | $`s_1`$ |
| $`s_2`$ (`ba`) | $`s_0`$ | $`s_3`$ |
| $`s_3`$ (`bab`) | $`s_4`$ | $`s_1`$ |
| \* $`s_4`$ (found) | $`s_4`$ | $`s_4`$ |

The fall-back $`\delta(s_3, \mathtt{b}) = s_1`$ is the one to notice: after
`babb`, the last `b` could still begin `baba`.
Answer: accept $`\lbrace s_0, s_1, s_2, s_3 \rbrace`$.

### (c) neither `ab` nor `ba`

Simpler language: contains `ab` **or** `ba`. Take the union (product with
"or") of the two substring DFAs, which has 9 states, or simplify: a string
avoids both `ab` and `ba` iff it never changes symbol, i.e. $`w \in \mathtt{a}^{\ast} \cup \mathtt{b}^{\ast}`$.
A 4-state DFA for the simpler language has states: start, "only `a`s so far",
"only `b`s so far", and "switched" (accepting, loops). The answer accepts
start, "only `a`s" and "only `b`s".

### (d) not in $`\mathtt{a}^{\ast}\mathtt{b}^{\ast}`$

| state | `a` | `b` |
|---|---|---|
| → \* `as` (reading `a`s) | `as` | `bs` |
| \* `bs` (reading `b`s) | `dead` | `bs` |
| `dead` (an `a` after a `b`) | `dead` | `dead` |

Answer: accept only `dead`. So the language is the strings that contain `ba`.

### (e) not in $`(\mathtt{ab}^{+})^{\ast}`$

$`(\mathtt{ab}^{+})^{\ast}`$ is the set of strings made of blocks, each block
being one `a` followed by one or more `b`s.

| state | `a` | `b` |
|---|---|---|
| → \* `start` (between blocks) | `after_a` | `dead` |
| `after_a` (need a `b`) | `dead` | `in_bs` |
| \* `in_bs` (inside the `b` run) | `after_a` | `in_bs` |
| `dead` | `dead` | `dead` |

Answer: accept `after_a` and `dead`.

### (f) not in $`\mathtt{a}^{\ast} \cup \mathtt{b}^{\ast}`$

| state | `a` | `b` |
|---|---|---|
| → \* `empty` | `only_a` | `only_b` |
| \* `only_a` | `only_a` | `mixed` |
| \* `only_b` | `mixed` | `only_b` |
| `mixed` | `mixed` | `mixed` |

Answer: accept only `mixed`. So the language is the strings that contain
both symbols.

### (g) doesn't contain exactly two `a`s

Simpler language: count `a`s, capped at 3 (states $`0, 1, 2, 3`$, where 3 means
"three or more"), accepting $`\lbrace 2 \rbrace`$. Answer: accept
$`\lbrace 0, 1, 3 \rbrace`$.

### (h) any string except `a` and `b`

Simpler language: the finite set $`\lbrace \mathtt{a}, \mathtt{b} \rbrace`$.
States: $`\varepsilon`$ (start), "one symbol read" (accepting), and `dead`
(read two or more symbols). Answer: accept $`\varepsilon`$ and `dead`.

## In code

- `simpler/1` is the DFA for the simpler language.
- `dfa/1` is `DFA.complement(simpler(part))`.
- `spec/2` defines each language directly, using string functions and
  Elixir's built-in `Regex`.
- The tests compare `dfa/1` with `spec/2` on all strings of length at most 9.

<!-- diagrams: generated by `mix chapter01.docs` -->

## State diagrams

#### (a) simpler language

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("0"))
  s1(("1"))
  s2((("2")))
  s0 -->|"b"| s0
  s0 -->|"a"| s1
  s1 -->|"a"| s1
  s1 -->|"b"| s2
  s2 -->|"a,b"| s2
  classDef hidden fill:none,stroke:none
```

#### (a) answer = complement

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("0")))
  s1((("1")))
  s2(("2"))
  s0 -->|"b"| s0
  s0 -->|"a"| s1
  s1 -->|"a"| s1
  s1 -->|"b"| s2
  s2 -->|"a,b"| s2
  classDef hidden fill:none,stroke:none
```

#### (b) simpler language

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("0"))
  s1(("1"))
  s2(("2"))
  s3(("3"))
  s4((("4")))
  s0 -->|"a"| s0
  s0 -->|"b"| s1
  s1 -->|"b"| s1
  s1 -->|"a"| s2
  s2 -->|"a"| s0
  s2 -->|"b"| s3
  s3 -->|"b"| s1
  s3 -->|"a"| s4
  s4 -->|"a,b"| s4
  classDef hidden fill:none,stroke:none
```

#### (b) answer = complement

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("0")))
  s1((("1")))
  s2((("2")))
  s3((("3")))
  s4(("4"))
  s0 -->|"a"| s0
  s0 -->|"b"| s1
  s1 -->|"b"| s1
  s1 -->|"a"| s2
  s2 -->|"a"| s0
  s2 -->|"b"| s3
  s3 -->|"b"| s1
  s3 -->|"a"| s4
  s4 -->|"a,b"| s4
  classDef hidden fill:none,stroke:none
```

#### (c) simpler language

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("(0,0)"))
  s1(("(0,1)"))
  s2((("(0,2)")))
  s3(("(1,0)"))
  s4(("(1,1)"))
  s5((("(1,2)")))
  s6((("(2,0)")))
  s7((("(2,1)")))
  s8((("(2,2)")))
  s0 -->|"b"| s1
  s0 -->|"a"| s3
  s1 -->|"b"| s1
  s1 -->|"a"| s5
  s2 -->|"b"| s2
  s2 -->|"a"| s5
  s3 -->|"a"| s3
  s3 -->|"b"| s7
  s4 -->|"a"| s5
  s4 -->|"b"| s7
  s5 -->|"a"| s5
  s5 -->|"b"| s8
  s6 -->|"a"| s6
  s6 -->|"b"| s7
  s7 -->|"b"| s7
  s7 -->|"a"| s8
  s8 -->|"a,b"| s8
  classDef hidden fill:none,stroke:none
```

#### (c) answer = complement

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("(0,0)")))
  s1((("(0,1)")))
  s2(("(0,2)"))
  s3((("(1,0)")))
  s4((("(1,1)")))
  s5(("(1,2)"))
  s6(("(2,0)"))
  s7(("(2,1)"))
  s8(("(2,2)"))
  s0 -->|"b"| s1
  s0 -->|"a"| s3
  s1 -->|"b"| s1
  s1 -->|"a"| s5
  s2 -->|"b"| s2
  s2 -->|"a"| s5
  s3 -->|"a"| s3
  s3 -->|"b"| s7
  s4 -->|"a"| s5
  s4 -->|"b"| s7
  s5 -->|"a"| s5
  s5 -->|"b"| s8
  s6 -->|"a"| s6
  s6 -->|"b"| s7
  s7 -->|"b"| s7
  s7 -->|"a"| s8
  s8 -->|"a,b"| s8
  classDef hidden fill:none,stroke:none
```

#### (d) simpler language

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("as")))
  s1((("bs")))
  s2(("dead"))
  s0 -->|"a"| s0
  s0 -->|"b"| s1
  s1 -->|"b"| s1
  s1 -->|"a"| s2
  s2 -->|"a,b"| s2
  classDef hidden fill:none,stroke:none
```

#### (d) answer = complement

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("as"))
  s1(("bs"))
  s2((("dead")))
  s0 -->|"a"| s0
  s0 -->|"b"| s1
  s1 -->|"b"| s1
  s1 -->|"a"| s2
  s2 -->|"a,b"| s2
  classDef hidden fill:none,stroke:none
```

#### (e) simpler language

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("start")))
  s1(("after_a"))
  s2(("dead"))
  s3((("in_bs")))
  s0 -->|"a"| s1
  s0 -->|"b"| s2
  s1 -->|"a"| s2
  s1 -->|"b"| s3
  s2 -->|"a,b"| s2
  s3 -->|"a"| s1
  s3 -->|"b"| s3
  classDef hidden fill:none,stroke:none
```

#### (e) answer = complement

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("start"))
  s1((("after_a")))
  s2((("dead")))
  s3(("in_bs"))
  s0 -->|"a"| s1
  s0 -->|"b"| s2
  s1 -->|"a"| s2
  s1 -->|"b"| s3
  s2 -->|"a,b"| s2
  s3 -->|"a"| s1
  s3 -->|"b"| s3
  classDef hidden fill:none,stroke:none
```

#### (f) simpler language

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("empty")))
  s1(("mixed"))
  s2((("only_a")))
  s3((("only_b")))
  s0 -->|"a"| s2
  s0 -->|"b"| s3
  s1 -->|"a,b"| s1
  s2 -->|"b"| s1
  s2 -->|"a"| s2
  s3 -->|"a"| s1
  s3 -->|"b"| s3
  classDef hidden fill:none,stroke:none
```

#### (f) answer = complement

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("empty"))
  s1((("mixed")))
  s2(("only_a"))
  s3(("only_b"))
  s0 -->|"a"| s2
  s0 -->|"b"| s3
  s1 -->|"a,b"| s1
  s2 -->|"b"| s1
  s2 -->|"a"| s2
  s3 -->|"a"| s1
  s3 -->|"b"| s3
  classDef hidden fill:none,stroke:none
```

#### (g) simpler language

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("0"))
  s1(("1"))
  s2((("2")))
  s3(("3"))
  s0 -->|"b"| s0
  s0 -->|"a"| s1
  s1 -->|"b"| s1
  s1 -->|"a"| s2
  s2 -->|"b"| s2
  s2 -->|"a"| s3
  s3 -->|"a,b"| s3
  classDef hidden fill:none,stroke:none
```

#### (g) answer = complement

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("0")))
  s1((("1")))
  s2(("2"))
  s3((("3")))
  s0 -->|"b"| s0
  s0 -->|"a"| s1
  s1 -->|"b"| s1
  s1 -->|"a"| s2
  s2 -->|"b"| s2
  s2 -->|"a"| s3
  s3 -->|"a,b"| s3
  classDef hidden fill:none,stroke:none
```

#### (h) simpler language

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((""))
  s1(("dead"))
  s2((("a")))
  s3((("b")))
  s0 -->|"a"| s2
  s0 -->|"b"| s3
  s1 -->|"a,b"| s1
  s2 -->|"a,b"| s1
  s3 -->|"a,b"| s1
  classDef hidden fill:none,stroke:none
```

#### (h) answer = complement

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("")))
  s1((("dead")))
  s2(("a"))
  s3(("b"))
  s0 -->|"a"| s2
  s0 -->|"b"| s3
  s1 -->|"a,b"| s1
  s2 -->|"a,b"| s1
  s3 -->|"a,b"| s1
  classDef hidden fill:none,stroke:none
```

**Code:** [`question05.ex`](question05.ex) · **Tests:** [`question05_test.exs`](question05_test.exs) · [↑ Chapter 1](../README.md)
