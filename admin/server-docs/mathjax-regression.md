# MathJax Regression Fixture

This document verifies the server-side Markdown protection of TeX notation
before cmark-gfm and the local MathJax browser runtime.

## Inline expressions

The phase `\(\tau\)` is a display parameter, not calibrated time.

For a sampled field, `\(f_s(x,y,z;\tau)=\sin(x+\tau)+x_1^2\)`.

The dollar-delimited equivalent is `$x_1^2+\tau$`.

## Display expressions

`\[
\Delta=\frac{3}{N-1},\qquad \mathbf{x}_{ijk}=
(-1.5+i\Delta,-1.5+j\Delta,-1.5+k\Delta)
\]`

`$$
S_c(\tau)=\{\mathbf{x}:f_s(\mathbf{x};\tau)=c\}.
$$`

## Literal code, not math

The following Markdown code fences and backticks must not be interpreted by
the inline-math preprocessor:

```cpp
// Literal example: \(x^2\), $x_1$, \[\tau\]
void Demonstrate() {}
```

An inline example: `\(\tau\)` must remain literal in source-code formatting.

## Deployment verification

This fixture is reachable as `/manual/mathjax-regression.md`. The served
HTML should preserve mathematical delimiters for local MathJax, include the
server legal footer and never expose internal `BEINLINEMATH`/`BEMATH` tokens.
