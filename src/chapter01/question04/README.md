# Exercise 1.4 — Intersections by the product construction

> Sipser, *Introduction to the Theory of Computation*, 3rd ed., Exercise 1.4 (p. 83).
> The book gives solutions to parts (b) and (d) on pp. 94–95.

## Problem

Each language below is the **intersection of two simpler languages**. For
each part:

1. construct DFAs for the two simpler languages, then
2. combine them using the construction in footnote 3 (p. 46) to give the
   state diagram of a DFA for the language given.

In all parts the alphabet is $`\Sigma = \lbrace \mathtt{a}, \mathtt{b} \rbrace`$.

- **(a)** $`\lbrace w \mid w \text{ has at least three } \mathtt{a}\text{'s and at least two } \mathtt{b}\text{'s} \rbrace`$
- **(b)** $`\lbrace w \mid w \text{ has exactly two } \mathtt{a}\text{'s and at least two } \mathtt{b}\text{'s} \rbrace`$
- **(c)** $`\lbrace w \mid w \text{ has an even number of } \mathtt{a}\text{'s and one or two } \mathtt{b}\text{'s} \rbrace`$
- **(d)** $`\lbrace w \mid w \text{ has an even number of } \mathtt{a}\text{'s and each } \mathtt{a} \text{ is followed by at least one } \mathtt{b} \rbrace`$
- **(e)** $`\lbrace w \mid w \text{ starts with an } \mathtt{a} \text{ and has at most one } \mathtt{b} \rbrace`$
- **(f)** $`\lbrace w \mid w \text{ has an odd number of } \mathtt{a}\text{'s and ends with a } \mathtt{b} \rbrace`$
- **(g)** $`\lbrace w \mid w \text{ has even length and an odd number of } \mathtt{a}\text{'s} \rbrace`$

## Background

**The product construction** (Theorem 1.25 and footnote 3, p. 46). Let
$`M_1 = (Q_1, \Sigma, \delta_1, q_1, F_1)`$ recognize $`A_1`$ and
$`M_2 = (Q_2, \Sigma, \delta_2, q_2, F_2)`$ recognize $`A_2`$. The DFA

```math
M = \bigl(Q_1 \times Q_2,\ \Sigma,\ \delta,\ (q_1, q_2),\ F_1 \times F_2\bigr),
\qquad
\delta\bigl((r_1, r_2), a\bigr) = \bigl(\delta_1(r_1, a),\ \delta_2(r_2, a)\bigr)
```

runs $`M_1`$ and $`M_2`$ in parallel and accepts exactly when **both** accept,
so $`L(M) = A_1 \cap A_2`$. If instead the accept set is
$`(F_1 \times Q_2) \cup (Q_1 \times F_2)`$, the same construction recognizes
$`A_1 \cup A_2`$. The product has $`|Q_1| \cdot |Q_2|`$ states.

**Design patterns for the simpler languages** (Section 1.1, "Designing
finite automata"). Decide what the machine needs to remember:

- *"at least $`k`$" / "exactly $`k`$" / "at most $`k`$" occurrences*: a counter
  that saturates at $`k`$ or $`k+1`$;
- *"an even/odd number of"*: one bit of parity;
- *"starts with"*: a check of the first symbol, then a fixed verdict;
- *"ends with"*: what the last symbol was.

## Solution

Notation: $`N_a(w)`$ is the number of `a`s in $`w`$. In each table, "pair
accepts" means both components accept.

### (a) at least three `a`s and at least two `b`s

- **Left:** count `a`s, capped at 3. States $`0, 1, 2, 3`$; reading `a` goes from $`i`$ to $`\min(i+1, 3)`$; reading `b` stays. Accept $`\lbrace 3 \rbrace`$. (4 states)
- **Right:** count `b`s, capped at 2. States $`0, 1, 2`$; accept $`\lbrace 2 \rbrace`$. (3 states)
- **Product:** $`4 \times 3 = 12`$ states, a $`4 \times 3`$ grid in which `a` moves right and `b` moves down. The single accept state is $`(3, 2)`$. All 12 states are needed.

### (b) exactly two `a`s and at least two `b`s

- **Left:** count `a`s, capped at 3 (state 3 means "too many"). Accept $`\lbrace 2 \rbrace`$. (4 states)
- **Right:** as in (a). (3 states)
- **Product:** 12 states with accept state $`(2, 2)`$. The three pairs $`(3, \cdot)`$ can never accept and could be merged into one dead state, giving the book's simplified 10-state DFA.

### (c) even number of `a`s and one or two `b`s

- **Left:** parity of $`N_a`$. States $`0, 1`$; `a` flips. Accept $`\lbrace 0 \rbrace`$. (2 states)
- **Right:** count `b`s, capped at 3. Accept $`\lbrace 1, 2 \rbrace`$. (4 states)
- **Product:** 8 states with accept states $`(0, 1)`$ and $`(0, 2)`$. The pairs $`(0,3)`$ and $`(1,3)`$ are both dead, so the minimal DFA has 7 states.

### (d) even number of `a`s and each `a` followed by at least one `b`

- **Left:** parity of $`N_a`$, accept even. (2 states)
- **Right:** "each `a` is immediately followed by a `b`". (3 states)

  | state | meaning | `a` | `b` |
  |---|---|---|---|
  | → \* `ok` | no unpaid `a` | `owe` | `ok` |
  | `owe` | just read an `a`; a `b` must come next | `dead` | `ok` |
  | `dead` | an `a` was followed by `a` | `dead` | `dead` |

  `owe` is not accepting, because a final `a` is not followed by a `b`.
- **Product:** 6 states with accept state $`(0, \mathtt{ok})`$. The two pairs $`(\cdot, \mathtt{dead})`$ merge, giving 5 states (the book's simplified answer).

### (e) starts with `a` and at most one `b`

- **Left:** "starts with `a`". States `start`, `yes`, `no`; from `start`, `a` goes to `yes` and `b` to `no`; both `yes` and `no` loop. Accept $`\lbrace \mathtt{yes} \rbrace`$. (3 states)
- **Right:** count `b`s, capped at 2. Accept $`\lbrace 0, 1 \rbrace`$. (3 states)
- **Product:** 9 states. Every pair containing `no`, and every pair containing the count 2, is dead. The minimal DFA has 4 states: start, "started with `a`, no `b`", "started with `a`, one `b`", and dead.

### (f) odd number of `a`s and ends with `b`

- **Left:** parity of $`N_a`$, accept odd. (2 states)
- **Right:** "last symbol is `b`". (2 states)
- **Product:** 4 states with accept state $`(1, \text{ends in }\mathtt{b})`$. When the parity is even, the "ends in `b`" component doesn't matter, because the next symbol sets it again. So $`(0, \cdot)`$ merges into one state, giving 3 states.

### (g) even length and odd number of `a`s

- **Left:** parity of $`|w|`$, accept even. (2 states)
- **Right:** parity of $`N_a`$, accept odd. (2 states)
- **Product:** 4 states that track $`(|w| \bmod 2, N_a \bmod 2)`$, with accept state $`(0, 1)`$. All 4 are distinguishable.

### Summary

| part | left × right = product | minimal DFA |
|---|---|---|
| a | 4 × 3 = 12 | 12 |
| b | 4 × 3 = 12 | 10 |
| c | 2 × 4 = 8 | 7 |
| d | 2 × 3 = 6 | 5 |
| e | 3 × 3 = 9 | 4 |
| f | 2 × 2 = 4 | 3 |
| g | 2 × 2 = 4 | 4 |

The exercise asks for the product itself. The "minimal" column shows how
much of it is redundant.

## In code

- `parts/1` returns the two component DFAs. They are built with
  `FormalLanguage.Recipes` (capped counter, parity, prefix, suffix), except
  `each_a_followed_by_b/0`, which is written out by hand.
- `dfa/1` is `DFA.intersection/2`, i.e. the product construction above. Its
  states are literally the pairs $`(r_1, r_2)`$.
- The tests check each product against a direct definition of the language
  on all strings of length at most 9, and check the size table above.

<!-- diagrams: generated by `mix chapter01.docs` -->

## State diagrams

#### (a) left component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("0"))
  s1(("1"))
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

#### (a) right component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("0"))
  s1(("1"))
  s2((("2")))
  s0 -->|"a"| s0
  s0 -->|"b"| s1
  s1 -->|"a"| s1
  s1 -->|"b"| s2
  s2 -->|"a,b"| s2
  classDef hidden fill:none,stroke:none
```

#### (a) product DFA — states are (left, right) pairs

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("(0,0)"))
  s1(("(0,1)"))
  s2(("(0,2)"))
  s3(("(1,0)"))
  s4(("(1,1)"))
  s5(("(1,2)"))
  s6(("(2,0)"))
  s7(("(2,1)"))
  s8(("(2,2)"))
  s9(("(3,0)"))
  s10(("(3,1)"))
  s11((("(3,2)")))
  s0 -->|"b"| s1
  s0 -->|"a"| s3
  s1 -->|"b"| s2
  s1 -->|"a"| s4
  s2 -->|"b"| s2
  s2 -->|"a"| s5
  s3 -->|"b"| s4
  s3 -->|"a"| s6
  s4 -->|"b"| s5
  s4 -->|"a"| s7
  s5 -->|"b"| s5
  s5 -->|"a"| s8
  s6 -->|"b"| s7
  s6 -->|"a"| s9
  s7 -->|"b"| s8
  s7 -->|"a"| s10
  s8 -->|"b"| s8
  s8 -->|"a"| s11
  s9 -->|"a"| s9
  s9 -->|"b"| s10
  s10 -->|"a"| s10
  s10 -->|"b"| s11
  s11 -->|"a,b"| s11
  classDef hidden fill:none,stroke:none
```

#### (b) left component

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

#### (b) right component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("0"))
  s1(("1"))
  s2((("2")))
  s0 -->|"a"| s0
  s0 -->|"b"| s1
  s1 -->|"a"| s1
  s1 -->|"b"| s2
  s2 -->|"a,b"| s2
  classDef hidden fill:none,stroke:none
```

#### (b) product DFA — states are (left, right) pairs

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("(0,0)"))
  s1(("(0,1)"))
  s2(("(0,2)"))
  s3(("(1,0)"))
  s4(("(1,1)"))
  s5(("(1,2)"))
  s6(("(2,0)"))
  s7(("(2,1)"))
  s8((("(2,2)")))
  s9(("(3,0)"))
  s10(("(3,1)"))
  s11(("(3,2)"))
  s0 -->|"b"| s1
  s0 -->|"a"| s3
  s1 -->|"b"| s2
  s1 -->|"a"| s4
  s2 -->|"b"| s2
  s2 -->|"a"| s5
  s3 -->|"b"| s4
  s3 -->|"a"| s6
  s4 -->|"b"| s5
  s4 -->|"a"| s7
  s5 -->|"b"| s5
  s5 -->|"a"| s8
  s6 -->|"b"| s7
  s6 -->|"a"| s9
  s7 -->|"b"| s8
  s7 -->|"a"| s10
  s8 -->|"b"| s8
  s8 -->|"a"| s11
  s9 -->|"a"| s9
  s9 -->|"b"| s10
  s10 -->|"a"| s10
  s10 -->|"b"| s11
  s11 -->|"a,b"| s11
  classDef hidden fill:none,stroke:none
```

#### (c) left component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("0")))
  s1(("1"))
  s0 -->|"b"| s0
  s0 -->|"a"| s1
  s1 -->|"a"| s0
  s1 -->|"b"| s1
  classDef hidden fill:none,stroke:none
```

#### (c) right component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("0"))
  s1((("1")))
  s2((("2")))
  s3(("3"))
  s0 -->|"a"| s0
  s0 -->|"b"| s1
  s1 -->|"a"| s1
  s1 -->|"b"| s2
  s2 -->|"a"| s2
  s2 -->|"b"| s3
  s3 -->|"a,b"| s3
  classDef hidden fill:none,stroke:none
```

#### (c) product DFA — states are (left, right) pairs

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("(0,0)"))
  s1((("(0,1)")))
  s2((("(0,2)")))
  s3(("(0,3)"))
  s4(("(1,0)"))
  s5(("(1,1)"))
  s6(("(1,2)"))
  s7(("(1,3)"))
  s0 -->|"b"| s1
  s0 -->|"a"| s4
  s1 -->|"b"| s2
  s1 -->|"a"| s5
  s2 -->|"b"| s3
  s2 -->|"a"| s6
  s3 -->|"b"| s3
  s3 -->|"a"| s7
  s4 -->|"a"| s0
  s4 -->|"b"| s5
  s5 -->|"a"| s1
  s5 -->|"b"| s6
  s6 -->|"a"| s2
  s6 -->|"b"| s7
  s7 -->|"a"| s3
  s7 -->|"b"| s7
  classDef hidden fill:none,stroke:none
```

#### (d) left component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("0")))
  s1(("1"))
  s0 -->|"b"| s0
  s0 -->|"a"| s1
  s1 -->|"a"| s0
  s1 -->|"b"| s1
  classDef hidden fill:none,stroke:none
```

#### (d) right component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("ok")))
  s1(("dead"))
  s2(("owe"))
  s0 -->|"b"| s0
  s0 -->|"a"| s2
  s1 -->|"a,b"| s1
  s2 -->|"b"| s0
  s2 -->|"a"| s1
  classDef hidden fill:none,stroke:none
```

#### (d) product DFA — states are (left, right) pairs

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("(0,ok)")))
  s1(("(0,dead)"))
  s2(("(0,owe)"))
  s3(("(1,dead)"))
  s4(("(1,ok)"))
  s5(("(1,owe)"))
  s0 -->|"b"| s0
  s0 -->|"a"| s5
  s1 -->|"b"| s1
  s1 -->|"a"| s3
  s2 -->|"b"| s0
  s2 -->|"a"| s3
  s3 -->|"a"| s1
  s3 -->|"b"| s3
  s4 -->|"a"| s2
  s4 -->|"b"| s4
  s5 -->|"a"| s1
  s5 -->|"b"| s4
  classDef hidden fill:none,stroke:none
```

#### (e) left component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("0"))
  s1((("1")))
  s2(("dead"))
  s0 -->|"a"| s1
  s0 -->|"b"| s2
  s1 -->|"a,b"| s1
  s2 -->|"a,b"| s2
  classDef hidden fill:none,stroke:none
```

#### (e) right component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("0")))
  s1((("1")))
  s2(("2"))
  s0 -->|"a"| s0
  s0 -->|"b"| s1
  s1 -->|"a"| s1
  s1 -->|"b"| s2
  s2 -->|"a,b"| s2
  classDef hidden fill:none,stroke:none
```

#### (e) product DFA — states are (left, right) pairs

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("(0,0)"))
  s1(("(0,1)"))
  s2(("(0,2)"))
  s3((("(1,0)")))
  s4((("(1,1)")))
  s5(("(1,2)"))
  s6(("(dead,0)"))
  s7(("(dead,1)"))
  s8(("(dead,2)"))
  s0 -->|"a"| s3
  s0 -->|"b"| s7
  s1 -->|"a"| s4
  s1 -->|"b"| s8
  s2 -->|"a"| s5
  s2 -->|"b"| s8
  s3 -->|"a"| s3
  s3 -->|"b"| s4
  s4 -->|"a"| s4
  s4 -->|"b"| s5
  s5 -->|"a,b"| s5
  s6 -->|"a"| s6
  s6 -->|"b"| s7
  s7 -->|"a"| s7
  s7 -->|"b"| s8
  s8 -->|"a,b"| s8
  classDef hidden fill:none,stroke:none
```

#### (f) left component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("0"))
  s1((("1")))
  s0 -->|"b"| s0
  s0 -->|"a"| s1
  s1 -->|"a"| s0
  s1 -->|"b"| s1
  classDef hidden fill:none,stroke:none
```

#### (f) right component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("0"))
  s1((("1")))
  s0 -->|"a"| s0
  s0 -->|"b"| s1
  s1 -->|"a"| s0
  s1 -->|"b"| s1
  classDef hidden fill:none,stroke:none
```

#### (f) product DFA — states are (left, right) pairs

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("(0,0)"))
  s1(("(0,1)"))
  s2(("(1,0)"))
  s3((("(1,1)")))
  s0 -->|"b"| s1
  s0 -->|"a"| s2
  s1 -->|"b"| s1
  s1 -->|"a"| s2
  s2 -->|"a"| s0
  s2 -->|"b"| s3
  s3 -->|"a"| s0
  s3 -->|"b"| s3
  classDef hidden fill:none,stroke:none
```

#### (g) left component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("0")))
  s1(("1"))
  s0 -->|"a,b"| s1
  s1 -->|"a,b"| s0
  classDef hidden fill:none,stroke:none
```

#### (g) right component

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("0"))
  s1((("1")))
  s0 -->|"b"| s0
  s0 -->|"a"| s1
  s1 -->|"a"| s0
  s1 -->|"b"| s1
  classDef hidden fill:none,stroke:none
```

#### (g) product DFA — states are (left, right) pairs

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("(0,0)"))
  s1((("(0,1)")))
  s2(("(1,0)"))
  s3(("(1,1)"))
  s0 -->|"b"| s2
  s0 -->|"a"| s3
  s1 -->|"a"| s2
  s1 -->|"b"| s3
  s2 -->|"b"| s0
  s2 -->|"a"| s1
  s3 -->|"a"| s0
  s3 -->|"b"| s1
  classDef hidden fill:none,stroke:none
```

**Code:** [`question04.ex`](question04.ex) · **Tests:** [`question04_test.exs`](question04_test.exs) · [↑ Chapter 1](../README.md)
