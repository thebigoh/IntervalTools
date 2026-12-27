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
- `ProveNonNegative` proves f ≥ 0 at the points of the box where f is defined. `RigorousMinimize`, `RigorousMaximize` and `SimpleSolve` also consider only those points.
- This definition does not reveal whether f is defined on all of I. `NewtonsMethod` needs f to be continuous on each part of its interval and differentiable in the interior, and `IntervalIntegrate` needs f to be defined almost everywhere. Neither checks this.
- Powers with a fractional exponent are real only for nonnegative bases, as in Mathematica: `(-8)^(1/3)` is not real. Use `CubeRoot` or `Surd` for real odd roots.

## Boxes

A d-dimensional box is `IntervalBox[int1, ..., intd]`, the set of points `{x1, ..., xd}` with each `xi` in `inti`. For example, `IntervalBox[Interval[{1, 2}], Interval[{1, 5}]]` is a rectangle. A list is never a box: it is a point of R^d, or several separate intervals or boxes.

- Functions that work on a box, such as `ProveNonNegative`, `SimpleSolve`, `RigorousMinimize` and `RigorousMaximize`, need an `IntervalBox`, even in one dimension: `RigorousMinimize[f, intF, IntervalBox[Interval[{0, 1}]]]`. The boxes they return are also `IntervalBox` objects.
- `NewtonsMethod`, `IntervalIntegrate`, `RigorousPlot`, `MonotoneEnclosure` and `PiecewiseMonotoneEnclosure` are for functions of one variable, and take an `Interval`.
- `f @@ box` applies a function of d variables to a box, and `box[[i]]` is its i-th side.
- `IntervalWidth[box]`, `IntervalMidpoint[box]` and similar functions give a list with one entry for each side.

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
