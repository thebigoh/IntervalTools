# IntervalTools

Mathematica code for handling infinite precision Interval objects.

Mathematica has a built-in handling of interval objects, for example Interval[{1,3}] is the closed interval of real numbers from 1 to 3. This package extends their use, assuming infinite precision endpoints, and implementing an interval version of Newton's method, the Moore-Skelboe algorithm for finding global minimums, and ProveNonNegative, a function that rigorously verifies that an expression is nonnegative.

## How functions act on intervals

Let f be a real-valued function with domain A, a subset of the real numbers, and let I be an interval, possibly with several parts. This package defines

> f(I) = { lim f(x_n) : x_n ∈ A ∩ I for every n },

taking every limit that exists in [-∞, ∞]. In words: **points of I where f is not defined are ignored, and limits are included.** The same definition applies to functions of several variables, with boxes in place of intervals.

Mathematica already does this at poles: `1/Interval[{0, 3}]` is `Interval[{1/3, Infinity}]`. The package applies it everywhere:

| Input | Result | Why |
| --- | --- | --- |
| `1/Interval[{-1, 1}]` | `Interval[{-Infinity, -1}, {1, Infinity}]` | the pole at 0 is ignored, and its one-sided limits are included |
| `Log[Interval[{-1, 1}]]` | `Interval[{-Infinity, 0}]` | only (0, 1] is in the domain |
| `Surd[Interval[{-3, -2}, {1, 16}], 4]` | `Interval[{1, 2}]` | the part below 0 is ignored |
| `Sqrt[Interval[{-2, -1}]]` | `Interval[]` | no point is in the domain |

What follows from this:

- An *interval enclosure* of f is a function that takes I to an interval containing f(I). It can be larger than f(I). If it gives `Interval[]`, then f is not defined anywhere on I.
- When the package has no good enclosure, as for `Zeta` below -5/2, the result is `Interval[{-Infinity, Infinity}]`, which is always correct.
- Mathematica leaves some expressions unevaluated, such as `Gamma[Interval[{0, 1}]]`. The provers, solvers, optimizers, `RigorousPlot` and `IntervalIntegrate` treat those the same way.
- `ProveNonNegative` proves f ≥ 0 at the points of the domain where f is defined. `RigorousMinimize`, `RigorousMaximize` and `SimpleSolve` also consider only those points.
- This definition does not reveal whether f is defined on all of I. `NewtonsMethod` needs f to be continuous on each part of its interval and differentiable in the interior, and `IntervalIntegrate` needs f to be defined almost everywhere. Neither checks this.
- Powers with a fractional exponent are real only for nonnegative bases, as in Mathematica: `(-8)^(1/3)` is not real. Use `CubeRoot` or `Surd` for real odd roots.

## Domains: intervals and boxes

**In one dimension, a domain is an `Interval`**, which can have several parts: `Interval[{0, 1}, {2, 3}]` is the union of [0, 1] and [2, 3].

**In higher dimensions, a domain is an `IntervalBox`.** `IntervalBox[{x1, x2}, {y1, y2}, ...]` is the product [x1, x2] × [y1, y2] × ..., with at least two sides, and x1 ≤ x2, y1 ≤ y2 and so on. The sides are pairs of numbers, not `Interval` objects, so a side cannot have a gap. A list of boxes of the same dimension stands for their union.

So `Interval[{0, 1}, {2, 3}]` is a union in **R**, and `IntervalBox[{0, 1}, {2, 3}]` is a rectangle in **R**².

`ProveNonNegative`, `SimpleSolve`, `RigorousMinimize`, `RigorousMaximize` and `NRange` accept all of these:

| Domain | Example | Sets of points in the result | If empty |
| --- | --- | --- | --- |
| an interval | `RigorousMinimize[f, intF, Interval[{0, 1}, {2, 3}]]` | one `Interval` | `Interval[]` |
| a box | `RigorousMinimize[f, intF, IntervalBox[{0, 1}, {2, 3}]]` | a list of boxes | `{}` |
| a list of boxes | `RigorousMinimize[f, intF, {box1, box2}]` | a list of boxes | `{}` |

The boxes returned by one search can therefore be the domain of the next one. (`NRange` gives only numbers.)

**To apply a function of several variables to a box, use `f @@ Interval /@ box`.** Do not use `f @@ box`: it applies f to lists of endpoints, and usually gives a wrong answer without any message. For f(x, y) = x² - xy + y² and `box = IntervalBox[{-1, 1}, {0, 2}]`:

| Input | Result |
| --- | --- |
| `f @@ Interval /@ box` | `Interval[{-2, 7}]`, an enclosure of the range |
| `f @@ box` | `{1, 3}`, which is meaningless |

Similarly, `box[[i]]` is the pair `{a, b}`, and `Interval[box[[i]]]` is the i-th side as an interval.

- `IntervalWidth[box]`, `IntervalMidpoint[box]` and similar functions give a list with one entry for each side.
- `IntervalBox[]` is the empty box. `RigorousMinimize` and `RigorousMaximize` give it with `DetailedOutput -> False` if there is nothing to enclose.
- `NewtonsMethod`, `IntervalIntegrate`, `RigorousPlot`, `MonotoneEnclosure` and `PiecewiseMonotoneEnclosure` are for functions of one variable only, and take an `Interval`.

## Newton's method in one-variable optimization

For a function of one variable, `RigorousMinimize` and `RigorousMaximize` have a second method:

    RigorousMinimize[f, intF, Interval[{0, 3}], Method -> "Newton"]

It first uses `NewtonsMethod` on f' to isolate the critical points, and then starts the Moore-Skelboe search from these pieces only:

- small intervals that contain the zeros of f';
- the endpoints of each part of the domain (or a short piece there, if f is not defined at the endpoint);
- pieces where f was not shown to be smooth, such as those around a pole or a cusp, and the unbounded pieces.

Everywhere else f' exists and is not 0, so f is strictly monotone there and the extreme values cannot be missed. This usually needs far fewer evaluations of `intF`, and gives tighter results. It can be slower if f has many critical points, or if f' and f'' are complicated.

- `Method -> "Newton"` differentiates f symbolically, and uses intervals to check where f is analytic. f must be given by a formula in standard functions; otherwise there is a message, and the default method is used.
- `Method -> {"Newton", df, intDDf}` uses your own derivative df and interval enclosure intDDf of f''. It assumes, **without checking**, that f is continuous on each part of the domain, and twice differentiable in the interior except where intDDf is unbounded.
- `Method -> "MooreSkelboe"` is the default. It does not use derivatives.

With either method, a search on an unbounded interval might not finish if f, or the enclosure `intF`, is unbounded near infinity in the direction of the optimum.

## Metadata
      Author: Kevin O'Bryant
      Date:   May 7, 2020
      License:Feel free to use and reuse however, noncommercially, but I'd appreciate a citation if you have one to give. And prior permission for commercial use.

## Getting Started
Put IntervalTools.wl in the directory FileNameJoin[{$UserBaseDirectory, "Applications"}]

Use "<< IntervalTools`" (without the double-quotes, but with the backward quote) to load the package.

Use "?IntervalTools`*" to get a list of the added functions.

Files with "example" in their name contain examples, and the notebooks at https://www.nt.math.ubc.ca/BeMaObRe2/ contain more examples.

Unit tests are in the IntervalToolsUnitTests.nb file, and regression tests are in IntervalToolsTests.wlt.
