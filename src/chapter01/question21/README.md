# Exercise 1.21 — DFA → regex by state elimination (Lemma 1.60)

> Sipser, *Introduction to the Theory of Computation*, 3rd ed., Exercise 1.21 (p. 86).

## Problem

Use the procedure described in **Lemma 1.60** to convert the following
finite automata to regular expressions. The book gives them as state
diagrams; they are listed in full here and drawn at the bottom of this page.
The alphabet is $`\Sigma = \lbrace \mathtt{a}, \mathtt{b} \rbrace`$.

**(a)** States $`\lbrace 1, 2 \rbrace`$, start state 1, accept states $`\lbrace 2 \rbrace`$.

| $`\delta`$ | `a` | `b` |
|---|---|---|
| → 1 | 1 | 2 |
| \* 2 | 2 | 1 |

**(b)** States $`\lbrace 1, 2, 3 \rbrace`$, start state 1, accept states $`\lbrace 1, 3 \rbrace`$.

| $`\delta`$ | `a` | `b` |
|---|---|---|
| → \* 1 | 2 | 2 |
| 2 | 2 | 3 |
| \* 3 | 1 | 2 |

## Background

**Lemma 1.60.** If a language is regular, then it is described by a regular
expression.

The proof goes through a **generalized NFA** (GNFA, Definition 1.64). A GNFA
is an NFA whose arrows are labelled by regular expressions. It has a start
state with no incoming arrows, a single accept state with no outgoing
arrows, and an arrow between every other ordered pair of states (an arrow
labelled $`\emptyset`$ when there is no real transition).

**Step 1 — DFA to GNFA.** Add a new start state $`s`$ with
$`s \xrightarrow{\varepsilon} q_0`$. Add a new accept state $`f`$ with
$`q \xrightarrow{\varepsilon} f`$ for every old accept state $`q`$. Replace
parallel arrows labelled $`a`$ and $`b`$ by one arrow labelled $`a \cup b`$.

**Step 2 — CONVERT.** While more than two states remain, remove ("rip") a
state $`q_{\text{rip}} \notin \lbrace s, f \rbrace`$. Then, for every pair
$`q_i \neq f`$ and $`q_j \neq s`$, relabel the arrow from $`q_i`$ to $`q_j`$:

```math
\delta'(q_i, q_j) = (R_1)(R_2)^{\ast}(R_3) \cup (R_4)
```

where

```math
R_1 = \delta(q_i, q_{\text{rip}}),\quad
R_2 = \delta(q_{\text{rip}}, q_{\text{rip}}),\quad
R_3 = \delta(q_{\text{rip}}, q_j),\quad
R_4 = \delta(q_i, q_j).
```

The new label covers both ways of getting from $`q_i`$ to $`q_j`$: through
$`q_{\text{rip}}`$ (looping there any number of times), or directly.

**Step 3.** When only $`s`$ and $`f`$ remain, the label on $`s \to f`$ is the
answer.

The simplifications $`\emptyset \cup R = R`$, $`\emptyset R = \emptyset`$,
$`\varepsilon R = R`$ and $`\emptyset^{\ast} = \varepsilon`$ are applied
throughout. They do not change the language.

## Solution

### (a)

**GNFA:** $`s \xrightarrow{\varepsilon} 1`$, $`1 \xrightarrow{\mathtt{a}} 1`$, $`1 \xrightarrow{\mathtt{b}} 2`$, $`2 \xrightarrow{\mathtt{b}} 1`$, $`2 \xrightarrow{\mathtt{a}} 2`$, $`2 \xrightarrow{\varepsilon} f`$.

**Rip 1** ($`R_2 = \mathtt{a}`$):

- $`s \to 2`$: $`\varepsilon \cdot \mathtt{a}^{\ast} \cdot \mathtt{b} \cup \emptyset = \mathtt{a}^{\ast}\mathtt{b}`$
- $`2 \to 2`$: $`\mathtt{b}\,\mathtt{a}^{\ast}\mathtt{b} \cup \mathtt{a}`$

**Rip 2** ($`R_2 = \mathtt{ba}^{\ast}\mathtt{b} \cup \mathtt{a}`$):

- $`s \to f`$: $`\mathtt{a}^{\ast}\mathtt{b}\,(\mathtt{ba}^{\ast}\mathtt{b} \cup \mathtt{a})^{\ast}\,\varepsilon`$

```math
\text{(a)} \quad \mathtt{a}^{\ast}\mathtt{b}(\mathtt{ba}^{\ast}\mathtt{b} \cup \mathtt{a})^{\ast}
```

This is the set of strings with an **odd number of `b`s**: state 2 means
"odd number of `b`s so far", and `a` never changes the state.

### (b)

**GNFA:** $`s \xrightarrow{\varepsilon} 1`$, $`1 \xrightarrow{\mathtt{a} \cup \mathtt{b}} 2`$, $`2 \xrightarrow{\mathtt{a}} 2`$, $`2 \xrightarrow{\mathtt{b}} 3`$, $`3 \xrightarrow{\mathtt{a}} 1`$, $`3 \xrightarrow{\mathtt{b}} 2`$, $`1 \xrightarrow{\varepsilon} f`$, $`3 \xrightarrow{\varepsilon} f`$.

**Rip 1** (no self-loop, so $`R_2 = \emptyset`$ and $`R_2^{\ast} = \varepsilon`$). The paths through 1 are $`s \to 1 \to \lbrace 2, f \rbrace`$ and $`3 \to 1 \to \lbrace 2, f \rbrace`$:

| arrow | new label |
|---|---|
| $`s \to 2`$ | $`\mathtt{a} \cup \mathtt{b}`$ |
| $`s \to f`$ | $`\varepsilon`$ |
| $`3 \to 2`$ | $`\mathtt{a}(\mathtt{a} \cup \mathtt{b}) \cup \mathtt{b}`$ |
| $`3 \to f`$ | $`\mathtt{a} \cup \varepsilon`$ |

**Rip 2** ($`R_2 = \mathtt{a}`$). The paths through 2 lead to 3:

| arrow | new label |
|---|---|
| $`s \to 3`$ | $`(\mathtt{a} \cup \mathtt{b})\mathtt{a}^{\ast}\mathtt{b}`$ |
| $`3 \to 3`$ | $`(\mathtt{a}(\mathtt{a} \cup \mathtt{b}) \cup \mathtt{b})\mathtt{a}^{\ast}\mathtt{b}`$ |

**Rip 3** ($`R_2`$ is the $`3 \to 3`$ label):

```math
\text{(b)} \quad (\mathtt{a} \cup \mathtt{b})\mathtt{a}^{\ast}\mathtt{b}\bigl((\mathtt{a}(\mathtt{a} \cup \mathtt{b}) \cup \mathtt{b})\mathtt{a}^{\ast}\mathtt{b}\bigr)^{\ast}(\mathtt{a} \cup \varepsilon) \;\cup\; \varepsilon
```

How to read it:

- $`\varepsilon`$: stay in state 1;
- otherwise go $`1 \to 2 \to 3`$, which is $`(\mathtt{a} \cup \mathtt{b})\mathtt{a}^{\ast}\mathtt{b}`$;
- loop from 3 back to 3 any number of times, either through 1 ($`\mathtt{a}(\mathtt{a} \cup \mathtt{b})`$) or directly to 2 ($`\mathtt{b}`$), then $`\mathtt{a}^{\ast}\mathtt{b}`$ back to 3;
- finally stop in 3 ($`\varepsilon`$) or take `a` to state 1 ($`\mathtt{a}`$).

**The elimination order changes the expression, not the language.**
Ripping in the order 3, 2, 1 instead gives

```math
((\mathtt{a} \cup \mathtt{b})(\mathtt{bb} \cup \mathtt{a})^{\ast}\mathtt{ba})^{\ast}((\mathtt{a} \cup \mathtt{b})(\mathtt{bb} \cup \mathtt{a})^{\ast}\mathtt{b} \cup \varepsilon)
```

which looks different but describes the same language.

## In code

- `dfa/1` gives the two DFAs, and `regex/2` is `GNFA.to_regex/2`. The
  optional second argument is the order in which states are ripped.
- `steps/2` returns every intermediate GNFA, so the elimination above can be
  printed and followed step by step.
- The tests check the two printed answers. They then try **every**
  elimination order for both DFAs and check that each resulting expression
  is equivalent to the original DFA (exactly, via minimal DFAs).

<!-- diagrams: generated by `mix chapter01.docs` -->

## State diagrams

#### (a)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0(("1"))
  s1((("2")))
  s0 -->|"a"| s0
  s0 -->|"b"| s1
  s1 -->|"b"| s0
  s1 -->|"a"| s1
  classDef hidden fill:none,stroke:none
```

#### (b)

```mermaid
flowchart LR
  start[" "]:::hidden --> s0
  s0((("1")))
  s1(("2"))
  s2((("3")))
  s0 -->|"a,b"| s1
  s1 -->|"a"| s1
  s1 -->|"b"| s2
  s2 -->|"a"| s0
  s2 -->|"b"| s1
  classDef hidden fill:none,stroke:none
```

**Code:** [`question21.ex`](question21.ex) · **Tests:** [`question21_test.exs`](question21_test.exs) · [↑ Chapter 1](../README.md)
