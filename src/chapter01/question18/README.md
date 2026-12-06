# Exercise 1.18 — Regular expressions for Exercise 1.6

> Sipser, *Introduction to the Theory of Computation*, 3rd ed., Exercise 1.18 (p. 86).

## Problem

Give **regular expressions** generating the languages of
[Exercise 1.6](../question06/README.md). The alphabet is
$`\Sigma = \lbrace \mathtt{0}, \mathtt{1} \rbrace`$, and the 14 languages are:

- **(a)** $`\lbrace w \mid w \text{ begins with a } \mathtt{1} \text{ and ends with a } \mathtt{0} \rbrace`$
- **(b)** $`\lbrace w \mid w \text{ contains at least three } \mathtt{1}\text{s} \rbrace`$
- **(c)** $`\lbrace w \mid w \text{ contains the substring } \mathtt{0101} \rbrace`$
- **(d)** $`\lbrace w \mid w \text{ has length at least 3 and its third symbol is a } \mathtt{0} \rbrace`$
- **(e)** $`\lbrace w \mid w \text{ starts with } \mathtt{0} \text{ and has odd length, or starts with } \mathtt{1} \text{ and has even length} \rbrace`$
- **(f)** $`\lbrace w \mid w \text{ doesn't contain the substring } \mathtt{110} \rbrace`$
- **(g)** $`\lbrace w \mid \text{the length of } w \text{ is at most } 5 \rbrace`$
- **(h)** $`\lbrace w \mid w \text{ is any string except } \mathtt{11} \text{ and } \mathtt{111} \rbrace`$
- **(i)** $`\lbrace w \mid \text{every odd position of } w \text{ is a } \mathtt{1} \rbrace`$
- **(j)** $`\lbrace w \mid w \text{ contains at least two } \mathtt{0}\text{s and at most one } \mathtt{1} \rbrace`$
- **(k)** $`\lbrace \varepsilon, \mathtt{0} \rbrace`$
- **(l)** $`\lbrace w \mid w \text{ contains an even number of } \mathtt{0}\text{s, or contains exactly two } \mathtt{1}\text{s} \rbrace`$
- **(m)** The empty set
- **(n)** All strings except the empty string

## Background

Regular expressions (Definition 1.52) are built from $`a \in \Sigma`$,
$`\varepsilon`$ and $`\emptyset`$ with union $`\cup`$, concatenation and star
$`{}^{\ast}`$. Two shorthands are standard:

- $`\Sigma`$ means $`(\mathtt{0} \cup \mathtt{1})`$, i.e. any one symbol;
- $`R^{+} = RR^{\ast}`$.

Star binds tightest, then concatenation, then union.

## Solution

| part | regular expression |
|---|---|
| a | $`\mathtt{1}\Sigma^{\ast}\mathtt{0}`$ |
| b | $`\Sigma^{\ast}\mathtt{1}\Sigma^{\ast}\mathtt{1}\Sigma^{\ast}\mathtt{1}\Sigma^{\ast}`$ |
| c | $`\Sigma^{\ast}\mathtt{0101}\Sigma^{\ast}`$ |
| d | $`\Sigma\Sigma\mathtt{0}\Sigma^{\ast}`$ |
| e | $`\mathtt{0}(\Sigma\Sigma)^{\ast} \cup \mathtt{1}\Sigma(\Sigma\Sigma)^{\ast}`$ |
| f | $`(\mathtt{0} \cup \mathtt{10})^{\ast}\mathtt{1}^{\ast}`$ |
| g | $`(\Sigma \cup \varepsilon)(\Sigma \cup \varepsilon)(\Sigma \cup \varepsilon)(\Sigma \cup \varepsilon)(\Sigma \cup \varepsilon)`$ |
| h | $`\varepsilon \cup \mathtt{1} \cup (\varepsilon \cup \mathtt{1} \cup \mathtt{11} \cup \mathtt{111})\mathtt{0}\Sigma^{\ast} \cup \mathtt{1111}\Sigma^{\ast}`$ |
| i | $`(\mathtt{1}\Sigma)^{\ast}(\varepsilon \cup \mathtt{1})`$ |
| j | $`\mathtt{00}\mathtt{0}^{\ast} \cup \mathtt{00}\mathtt{0}^{\ast}\mathtt{1}\mathtt{0}^{\ast} \cup \mathtt{010}\mathtt{0}^{\ast} \cup \mathtt{100}\mathtt{0}^{\ast}`$ |
| k | $`\varepsilon \cup \mathtt{0}`$ |
| l | $`\mathtt{1}^{\ast}(\mathtt{0}\mathtt{1}^{\ast}\mathtt{0}\mathtt{1}^{\ast})^{\ast} \cup \mathtt{0}^{\ast}\mathtt{1}\mathtt{0}^{\ast}\mathtt{1}\mathtt{0}^{\ast}`$ |
| m | $`\emptyset`$ |
| n | $`\Sigma\Sigma^{\ast}`$ (that is, $`\Sigma^{+}`$) |

### Reasoning for the harder parts

- **(e)** $`(\Sigma\Sigma)^{\ast}`$ is "even length". After a leading `0`, the
  rest must have even length (total length odd). After a leading `1`, the
  rest must have odd length, written $`\Sigma(\Sigma\Sigma)^{\ast}`$.
- **(f)** In a string without `110`, every `1` that is followed by a `0` is
  a *single* `1`. So the string is a sequence of blocks `0` and `10`,
  optionally ending in a run of `1`s, which is not followed by anything.
- **(g)** Each factor $`(\Sigma \cup \varepsilon)`$ contributes 0 or 1
  symbols, so five factors give every length from 0 to 5.
- **(h)** Classify $`w`$ by its first `0`:
  - $`w`$ has no `0`: then $`w = \mathtt{1}^{k}`$ with $`k \in \lbrace 0, 1 \rbrace`$ or $`k \ge 4`$, giving $`\varepsilon \cup \mathtt{1} \cup \mathtt{1111}\Sigma^{\ast}`$;
  - the first `0` comes after 0 to 3 leading `1`s: then anything may follow, giving $`(\varepsilon \cup \mathtt{1} \cup \mathtt{11} \cup \mathtt{111})\mathtt{0}\Sigma^{\ast}`$.

  (Strings with four or more leading `1`s and a later `0` are already in $`\mathtt{1111}\Sigma^{\ast}`$.)
- **(i)** Read the string two symbols at a time. Each pair must start with
  `1`, and a final odd-position symbol must be `1`.
- **(j)** With no `1`: two or more `0`s, $`\mathtt{000}^{\ast}`$. With exactly
  one `1`, split by the number of `0`s before it:
  - at least 2 before: $`\mathtt{000}^{\ast}\mathtt{10}^{\ast}`$;
  - exactly 1 before, so at least 1 after: $`\mathtt{0100}^{\ast}`$;
  - none before, so at least 2 after: $`\mathtt{1000}^{\ast}`$.
- **(l)** $`\mathtt{1}^{\ast}(\mathtt{01}^{\ast}\mathtt{01}^{\ast})^{\ast}`$
  groups the `0`s in pairs, with `1`s allowed anywhere.
  $`\mathtt{0}^{\ast}\mathtt{10}^{\ast}\mathtt{10}^{\ast}`$ is "exactly two
  `1`s".

## In code

- `regex/1` parses each expression from the notation shown in `source/1`.
  The ASCII forms are, for example, `"(0 ∪ 10)*1*"` and `"ΣΣ0Σ*"`.
- Each test turns the expression into an NFA with Lemma 1.55. It then checks
  the NFA against the **1.6 definition** of the language, on all strings of
  length at most 9.

<!-- diagrams: generated by `mix chapter01.docs` -->

**Code:** [`question18.ex`](question18.ex) · **Tests:** [`question18_test.exs`](question18_test.exs) · [↑ Chapter 1](../README.md)
