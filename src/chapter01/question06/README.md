# Exercise 1.6 — Designing DFAs, parts (a)–(n)

> Sipser, *Introduction to the Theory of Computation*, 3rd ed., Exercise 1.6 (p. 84).

## Problem

Give **state diagrams of DFAs** recognizing the following languages. In all
parts the alphabet is $`\Sigma = \lbrace \mathtt{0}, \mathtt{1} \rbrace`$.

- **(a)** $`\lbrace w \mid w \text{ begins with a } \mathtt{1} \text{ and ends with a } \mathtt{0} \rbrace`$
- **(b)** $`\lbrace w \mid w \text{ contains at least three } \mathtt{1}\text{s} \rbrace`$
- **(c)** $`\lbrace w \mid w \text{ contains the substring } \mathtt{0101} \rbrace`$, i.e. $`w = x\mathtt{0101}y`$ for some strings $`x`$ and $`y`$
- **(d)** $`\lbrace w \mid w \text{ has length at least 3 and its third symbol is a } \mathtt{0} \rbrace`$
- **(e)** $`\lbrace w \mid w \text{ starts with } \mathtt{0} \text{ and has odd length, or starts with } \mathtt{1} \text{ and has even length} \rbrace`$
- **(f)** $`\lbrace w \mid w \text{ doesn't contain the substring } \mathtt{110} \rbrace`$
- **(g)** $`\lbrace w \mid \text{the length of } w \text{ is at most } 5 \rbrace`$
- **(h)** $`\lbrace w \mid w \text{ is any string except } \mathtt{11} \text{ and } \mathtt{111} \rbrace`$
- **(i)** $`\lbrace w \mid \text{every odd position of } w \text{ is a } \mathtt{1} \rbrace`$
- **(j)** $`\lbrace w \mid w \text{ contains at least two } \mathtt{0}\text{s and at most one } \mathtt{1} \rbrace`$
- **(k)** $`\lbrace \varepsilon, \mathtt{0} \rbrace`$
- **(l)** $`\lbrace w \mid w \text{ contains an even number of } \mathtt{0}\text{s, or contains exactly two } \mathtt{1}\text{s} \rbrace`$
- **(m)** The empty set $`\emptyset`$
- **(n)** All strings except the empty string

## Background

The method of Section 1.1: **decide what the machine must remember** about
the part of the input read so far, make one state for each possibility,
then fill in $`\delta`$. Every state needs an arrow for both `0` and `1`; when
the outcome is already decided, the arrows go to an absorbing "yes" or
"dead" state.

A DFA is **minimal** if no two of its states are equivalent. States $`p`$ and
$`q`$ are equivalent if, for every continuation $`z`$, reading $`z`$ from $`p`$ and
from $`q`$ gives the same verdict. All 14 machines below are minimal, and the
tests check this.

## Solution

In each table, → marks the start state and \* marks accept states. State
names say what the state remembers.

### (a) begins with `1`, ends with `0` — 4 states

| state | `0` | `1` |
|---|---|---|
| → `start` | `dead` | `last1` |
| `last1` (began with 1, last is 1) | `last0` | `last1` |
| \* `last0` (began with 1, last is 0) | `last0` | `last1` |
| `dead` (began with 0) | `dead` | `dead` |

### (b) at least three `1`s — 4 states

$`\mathit{ones}_i`$ means "$`i`$ ones seen so far", with $`i`$ capped at 3. `0`
loops; `1` moves from $`\mathit{ones}_i`$ to $`\mathit{ones}_{\min(i+1,3)}`$. The
start state is $`\mathit{ones}_0`$ and the only accept state is
$`\mathit{ones}_3`$.

### (c) contains `0101` — 5 states

$`m_k`$ means "the longest suffix of the input that is a prefix of `0101` has
length $`k`$".

| state | `0` | `1` |
|---|---|---|
| → $`m_0`$ | $`m_1`$ | $`m_0`$ |
| $`m_1`$ (`0`) | $`m_1`$ | $`m_2`$ |
| $`m_2`$ (`01`) | $`m_3`$ | $`m_0`$ |
| $`m_3`$ (`010`) | $`m_1`$ | $`m_4`$ |
| \* $`m_4`$ (found) | $`m_4`$ | $`m_4`$ |

On a mismatch the machine does not always go back to $`m_0`$. After `010`
followed by `0`, the final `0` can still start `0101`, so
$`\delta(m_3, \mathtt{0}) = m_1`$.

### (d) length ≥ 3 and third symbol `0` — 5 states

The first two symbols don't matter: `len0` → `len1` → `len2` on either
symbol. Then `0` goes to the absorbing accept state `yes` and `1` goes to the
absorbing reject state `no`.

### (e) starts with `0` and odd length, or starts with `1` and even length — 3 states

Track (first symbol, parity of the length). The pairs "started with 0, odd
length" and "started with 1, even length" behave the same from then on: both
accept now, and both flip on every symbol. So they merge into one state
`yes`, and the other two pairs merge into `no`:

| state | `0` | `1` |
|---|---|---|
| → `start` | `yes` | `no` |
| \* `yes` | `no` | `no` |
| `no` | `yes` | `yes` |

### (f) doesn't contain `110` — 4 states

| state | `0` | `1` |
|---|---|---|
| → \* `none` | `none` | `one` |
| \* `one` (ends in `1`) | `none` | `two` |
| \* `two` (ends in `11`) | `found` | `two` |
| `found` | `found` | `found` |

### (g) length at most 5 — 7 states

$`\mathit{len}_0 \to \mathit{len}_1 \to \cdots \to \mathit{len}_6`$ on either
symbol, and $`\mathit{len}_6`$ (length ≥ 6) is absorbing. Accept
$`\mathit{len}_0, \ldots, \mathit{len}_5`$.

### (h) any string except `11` and `111` — 5 states

| state | `0` | `1` |
|---|---|---|
| → \* $`\varepsilon`$ | `other` | `w1` |
| \* `w1` (read `1`) | `other` | `w11` |
| `w11` (read `11`) | `other` | `w111` |
| `w111` (read `111`) | `other` | `other` |
| \* `other` (anything else) | `other` | `other` |

### (i) every odd position is a `1` — 3 states

Positions are numbered from 1, so the 1st, 3rd, 5th, … symbols must be `1`.

| state | `0` | `1` |
|---|---|---|
| → \* `next_odd` | `dead` | `next_even` |
| \* `next_even` | `next_odd` | `next_odd` |
| `dead` | `dead` | `dead` |

### (j) at least two `0`s and at most one `1` — 7 states

The state is (number of `0`s capped at 2, number of `1`s). A second `1` goes
to `dead`. That gives $`3 \times 2 + 1 = 7`$ states; the start state is
$`(0, 0)`$ and the accept states are $`(2, 0)`$ and $`(2, 1)`$.

### (k) $`\lbrace \varepsilon, \mathtt{0} \rbrace`$ — 3 states

From the accepting start state, `0` goes to an accepting state `zero` and
`1` goes to `dead`. Every symbol after `zero` goes to `dead`.

### (l) even number of `0`s, or exactly two `1`s — 8 states

This is the union of "parity of `0`s" (2 states) and "number of `1`s capped
at 3" (4 states), built with the product construction using **or**. A pair
$`(p, n)`$, where $`p`$ is the parity of the `0`s and $`n`$ the number of `1`s,
accepts iff $`p = 0`$ or $`n = 2`$. All $`2 \times 4 = 8`$ pairs are pairwise
distinguishable.

### (m) $`\emptyset`$ — 1 state

One non-accepting state with a self-loop on `0` and `1`.

### (n) all strings except $`\varepsilon`$ — 2 states

The start state is not accepting. Any symbol moves to an accepting state
that loops on both symbols.

## In code

- `dfa/1` writes each machine out by hand, using the state names above.
- `spec/2` defines each language directly, with string functions and
  counting.
- The tests check that every machine agrees with `spec/2` on all strings of
  length at most 10, and that it is minimal.

<!-- diagrams: generated by `mix chapter01.docs` -->

## State diagrams

#### (a)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("start"))
  s1(("dead"))
  s2((("last0")))
  s3(("last1"))
  s0 -->|"0"| s1
  s0 -->|"1"| s3
  s1 -->|"0,1"| s1
  s2 -->|"0"| s2
  s2 -->|"1"| s3
  s3 -->|"0"| s2
  s3 -->|"1"| s3
  classDef hidden fill:none,stroke:none
```

#### (b)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("ones0"))
  s1(("ones1"))
  s2(("ones2"))
  s3((("ones3")))
  s0 -->|"0"| s0
  s0 -->|"1"| s1
  s1 -->|"0"| s1
  s1 -->|"1"| s2
  s2 -->|"0"| s2
  s2 -->|"1"| s3
  s3 -->|"0,1"| s3
  classDef hidden fill:none,stroke:none
```

#### (c)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("m0"))
  s1(("m1"))
  s2(("m2"))
  s3(("m3"))
  s4((("m4")))
  s0 -->|"1"| s0
  s0 -->|"0"| s1
  s1 -->|"0"| s1
  s1 -->|"1"| s2
  s2 -->|"1"| s0
  s2 -->|"0"| s3
  s3 -->|"0"| s1
  s3 -->|"1"| s4
  s4 -->|"0,1"| s4
  classDef hidden fill:none,stroke:none
```

#### (d)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("len0"))
  s1(("len1"))
  s2(("len2"))
  s3(("no"))
  s4((("yes")))
  s0 -->|"0,1"| s1
  s1 -->|"0,1"| s2
  s2 -->|"1"| s3
  s2 -->|"0"| s4
  s3 -->|"0,1"| s3
  s4 -->|"0,1"| s4
  classDef hidden fill:none,stroke:none
```

#### (e)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("start"))
  s1(("no"))
  s2((("yes")))
  s0 -->|"1"| s1
  s0 -->|"0"| s2
  s1 -->|"0,1"| s2
  s2 -->|"0,1"| s1
  classDef hidden fill:none,stroke:none
```

#### (f)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("none")))
  s1(("found"))
  s2((("one")))
  s3((("two")))
  s0 -->|"0"| s0
  s0 -->|"1"| s2
  s1 -->|"0,1"| s1
  s2 -->|"0"| s0
  s2 -->|"1"| s3
  s3 -->|"0"| s1
  s3 -->|"1"| s3
  classDef hidden fill:none,stroke:none
```

#### (g)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("len0")))
  s1((("len1")))
  s2((("len2")))
  s3((("len3")))
  s4((("len4")))
  s5((("len5")))
  s6(("len6"))
  s0 -->|"0,1"| s1
  s1 -->|"0,1"| s2
  s2 -->|"0,1"| s3
  s3 -->|"0,1"| s4
  s4 -->|"0,1"| s5
  s5 -->|"0,1"| s6
  s6 -->|"0,1"| s6
  classDef hidden fill:none,stroke:none
```

#### (h)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("eps")))
  s1((("other")))
  s2((("w1")))
  s3(("w11"))
  s4(("w111"))
  s0 -->|"0"| s1
  s0 -->|"1"| s2
  s1 -->|"0,1"| s1
  s2 -->|"0"| s1
  s2 -->|"1"| s3
  s3 -->|"0"| s1
  s3 -->|"1"| s4
  s4 -->|"0,1"| s1
  classDef hidden fill:none,stroke:none
```

#### (i)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("next_odd")))
  s1(("dead"))
  s2((("next_even")))
  s0 -->|"0"| s1
  s0 -->|"1"| s2
  s1 -->|"0,1"| s1
  s2 -->|"0,1"| s0
  classDef hidden fill:none,stroke:none
```

#### (j)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("z0o0"))
  s1(("dead"))
  s2(("z0o1"))
  s3(("z1o0"))
  s4(("z1o1"))
  s5((("z2o0")))
  s6((("z2o1")))
  s0 -->|"1"| s2
  s0 -->|"0"| s3
  s1 -->|"0,1"| s1
  s2 -->|"1"| s1
  s2 -->|"0"| s4
  s3 -->|"1"| s4
  s3 -->|"0"| s5
  s4 -->|"1"| s1
  s4 -->|"0"| s6
  s5 -->|"0"| s5
  s5 -->|"1"| s6
  s6 -->|"1"| s1
  s6 -->|"0"| s6
  classDef hidden fill:none,stroke:none
```

#### (k)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("eps")))
  s1(("dead"))
  s2((("zero")))
  s0 -->|"1"| s1
  s0 -->|"0"| s2
  s1 -->|"0,1"| s1
  s2 -->|"0,1"| s1
  classDef hidden fill:none,stroke:none
```

#### (l)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("(0,0)")))
  s1((("(0,1)")))
  s2((("(0,2)")))
  s3((("(0,3)")))
  s4(("(1,0)"))
  s5(("(1,1)"))
  s6((("(1,2)")))
  s7(("(1,3)"))
  s0 -->|"1"| s1
  s0 -->|"0"| s4
  s1 -->|"1"| s2
  s1 -->|"0"| s5
  s2 -->|"1"| s3
  s2 -->|"0"| s6
  s3 -->|"1"| s3
  s3 -->|"0"| s7
  s4 -->|"0"| s0
  s4 -->|"1"| s5
  s5 -->|"0"| s1
  s5 -->|"1"| s6
  s6 -->|"0"| s2
  s6 -->|"1"| s7
  s7 -->|"0"| s3
  s7 -->|"1"| s7
  classDef hidden fill:none,stroke:none
```

#### (m)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("q"))
  s0 -->|"0,1"| s0
  classDef hidden fill:none,stroke:none
```

#### (n)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("eps"))
  s1((("nonempty")))
  s0 -->|"0,1"| s1
  s1 -->|"0,1"| s1
  classDef hidden fill:none,stroke:none
```

**Code:** [`question06.ex`](question06.ex) · **Tests:** [`question06_test.exs`](question06_test.exs) · [↑ Chapter 1](../README.md)
