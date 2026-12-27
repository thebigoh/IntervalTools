(* Regression tests. Run with TestReport["IntervalToolsTests.wlt"] from the package directory. *)

Get[FileNameJoin[{DirectoryName[$TestFileName], "IntervalTools.wl"}]];

VerificationTest[Complement[Names["IntervalTools`*"], Select[Names["IntervalTools`*"], StringQ[ToExpression[# <> "::usage"]] &]], {}, TestID -> "usage-all-public-symbols"]

(* splitting *)
VerificationTest[SplitInterval[IntervalBox[{0, 1}, {0, 2}], Method -> "Each Dimension"],
 {IntervalBox[{0, 1/2}, {0, 2}], IntervalBox[{1/2, 1}, {0, 2}], IntervalBox[{0, 1}, {0, 1}], IntervalBox[{0, 1}, {1, 2}]}, TestID -> "split-each"]
VerificationTest[SplitInterval[IntervalBox[{0, 1}, {2, 2}]], {IntervalBox[{0, 1/2}, {2, 2}], IntervalBox[{1/2, 1}, {2, 2}]}, TestID -> "split-zero-width"]
VerificationTest[SplitInterval[Interval[{2, 2}], Method -> #] & /@ {"Every Dimension", "Fattest Dimension", "Random Dimension", "Each Dimension"}, Table[{Interval[{2, 2}]}, 4], TestID -> "split-point-box"]
VerificationTest[SplitInterval[Interval[{-2, -1}, {1, 2}]], {Interval[{-2, -1}], Interval[{1, 2}]}, TestID -> "split-gap"]

(* primitives *)
VerificationTest[{Mignitude[Interval[{-3, -2}, {1, 5}]], Mignitude[Interval[{-3, -1}, {4, 5}]], Mignitude[Interval[{-1, 2}]]}, {1, 1, 0}, TestID -> "mignitude"]
VerificationTest[IntervalCorner[{Interval[{-3, -2}, {1, 5}], Interval[{-3, -1}, {4, 5}], Interval[{1, 2}], Interval[{-3, -2}], Interval[{-1, 1}]}], {1, -1, 1, -2, 0}, TestID -> "corner"]
VerificationTest[Surd[Interval[{-1, 1}], -3], Interval[{-Infinity, -1}, {1, Infinity}], TestID -> "surd-pole"]
VerificationTest[Surd[Interval[{1, 8}], -3], Interval[{1/2, 1}], TestID -> "surd-negative-index"]
VerificationTest[Surd[Interval[{-8, -1}], -3], Interval[{-1, -1/2}], TestID -> "surd-negative-index-2"]
VerificationTest[{IntervalHull[Interval[]], IntervalHull[Interval[], Interval[]], IntervalHull[Interval[{1, 2}], Interval[]]}, {Interval[], Interval[], Interval[{1, 2}]}, TestID -> "hull-empty"]

(* ProveNonNegative *)
VerificationTest[First[ProveNonNegative[#1 - #2 + 1/2 &, #1 - #2 + 1/2 &, IntervalBox[{0, 3}, {0, 1}], SplittingMethod -> "Each Dimension"]] =!= {}, True, TestID -> "prove-each"]
VerificationTest[ProveNonNegative[#^2 - 2 &, #^2 - 2 &, Interval[{0, 0}]][[1, 1]], 0, TestID -> "prove-point"]
VerificationTest[ProveNonNegative[# &, Indeterminate &, Interval[{0, 1}], MaxDepth -> 0], {{}, Interval[{0, 1}], Interval[]}, TestID -> "prove-indeterminate"]

(* optimizers *)
SeedRandom[1]; (* "Random Dimension" can be slow for an unlucky seed *)
VerificationTest[With[{r = RigorousMinimize[#1^2 + (#2 - 1/3)^2 &, #1^2 + (#2 - 1/3)^2 &, IntervalBox[{-1, 3}, {-1, 3}], RangeTolerance -> 1/100, SplittingMethod -> #]}, 
    IntervalMemberQ[First[r], 0] && IntervalWidth[First[r]] < 1/50 && AnyTrue[Last[r], IntervalMemberQ[Interval[#[[1]]], 0] && IntervalMemberQ[Interval[#[[2]]], 1/3] &]] & /@ {"Every Dimension", "Fattest Dimension", "Random Dimension", "Each Dimension"}, {True, True, True, True}, TestID -> "minimize-2d", TimeConstraint -> 30]
VerificationTest[With[{r = RigorousMinimize[#^2 &, #^2 &, Interval[{-2, -1}, {1, 2}]]}, {IntervalMemberQ[First[r], 1], IntervalWidth[First[r]] < 2^-19, IntervalMemberQ[Last[r], -1], IntervalMemberQ[Last[r], 1]}], {True, True, True, True}, TestID -> "minimize-gap"]
VerificationTest[RigorousMinimize[#^2 - 2 &, #^2 - 2 &, Interval[{3, 3}]], {Interval[{7, 7}], Interval[{3, 3}]}, TestID -> "minimize-point"]
VerificationTest[With[{r = RigorousMinimize[#1^2 + (#2 - 1/3)^2 + #3^2 &, #1^2 + (#2 - 1/3)^2 + #3^2 &, IntervalBox[{-1, 3}, {-1, 3}, {-1, 2}], RangeTolerance -> 1/10]}, MatchQ[Last[r], {IntervalBox[{_, _}, {_, _}, {_, _}] ..}] && IntervalMemberQ[First[r], 0]], True, TestID -> "minimize-3d"]

(* zeros *)
VerificationTest[SimpleSolve[#^2 - 2 &, #^2 - 2 &, Interval[{0, 2}], 1/10], Interval[{11/8, 23/16}], TestID -> "simplesolve"]
VerificationTest[With[{r = SimpleSolve[#1^2 + #2^2 - 1 &, #1^2 + #2^2 - 1 &, IntervalBox[{0, 2}, {0, 2}], 1/4, SplittingMethod -> #]}, r =!= {} && AllTrue[r, Max[IntervalWidth[#]] <= 1/4 &] && AnyTrue[r, IntervalMemberQ[Interval[#[[1]]], 3/5] && IntervalMemberQ[Interval[#[[2]]], 4/5] &]] & /@ {"Every Dimension", "Fattest Dimension", "Random Dimension", "Each Dimension"}, {True, True, True, True}, TestID -> "simplesolve-2d", TimeConstraint -> 20]
VerificationTest[With[{r = NewtonsMethod[Cos, -Sin[#] &, Interval[{-2, -1}]]}, IntervalMemberQ[r, -Pi/2] && IntervalWidth[r] < 10^-6], True, TestID -> "newton-negative", TimeConstraint -> 10]
VerificationTest[With[{r = NewtonsMethod[#^2 - 2 &, 2 # &, #]}, IntervalMemberQ[r, #2] && Max[Map[Last[#] - First[#] &, List @@ r]] < 10^-6] & @@@ {{Interval[{-2, -1}], -Sqrt[2]}, {Interval[{1, 2}], Sqrt[2]}, {Interval[{0, Infinity}], Sqrt[2]}, {RealInterval, Sqrt[2]}, {RealInterval, -Sqrt[2]}}, {True, True, True, True, True}, TestID -> "newton-sqrt2", TimeConstraint -> 20]
VerificationTest[With[{r = NewtonsMethod[#^3 - # &, 3 #^2 - 1 &, Interval[{-2, 2}]]}, Map[IntervalMemberQ[r, #] &, {-1, 0, 1}]], {True, True, True}, TestID -> "newton-zero-at-midpoint", TimeConstraint -> 20]
VerificationTest[NewtonsMethod[#^2 - 2 &, 2 # &, Interval[{3, 4}]], Interval[], TestID -> "newton-none"]

(* integration and plots *)
VerificationTest[With[{r = IntervalIntegrate[#^2 &, #1, ErrorBound -> 1/100]}, IntervalMemberQ[r, #2] && IntervalWidth[r] < 2/100] & @@@ {{Interval[{0, 1}], 1/3}, {Interval[{0, 1}, {2, 3}], 20/3}}, {True, True}, TestID -> "integrate", TimeConstraint -> 20]
VerificationTest[Union[Map[Head, Rest[First[RigorousPlot[1/(# - 1/3) &, Interval[{-1, 2}], Interval[{-1000, 1000}]]]]]], {Rectangle}, TestID -> "plot-rectangles"]
VerificationTest[With[{g = First[IntervalGraphics[{IntervalBox[{0, 1}, {0, 1}], IntervalBox[{2, 2 + 1/1000}, {2, 2 + 1/1000}], IntervalBox[{3, 3}, {0, 1}]}, IntervalBox[{0, 4}, {0, 4}], Red]]}, {Cases[g[[1]], _Point | _Rectangle | Red], Cases[g[[2]], _Point | _Rectangle | Red]}],
 {{Red, Point[{4001/2000, 4001/2000}], Point[{3, 1/2}]}, {Rectangle[{0, 0}, {1, 1}]}}, TestID -> "graphics-small-boxes"]
VerificationTest[{MonotoneEnclosure[x^2, x, Interval[{2, 2}]], PiecewiseMonotoneEnclosure[x^2, x, {0}, Interval[{2, 2}]]}, {4, 4}, TestID -> "enclosure-at-point"]

(* Zeta and Zeta' act on each part *)
VerificationTest[Zeta[Interval[{2, 4}, {10, 11}]], Interval[{Zeta[11], Zeta[10]}, {Zeta[4], Zeta[2]}], TestID -> "zeta-parts"]
VerificationTest[Zeta'[Interval[{2, 4}, {10, 11}]], Interval[{Zeta'[2], Zeta'[4]}, {Zeta'[10], Zeta'[11]}], TestID -> "zeta-prime-parts"]
VerificationTest[{Zeta[Interval[{1, 2}, {3, Infinity}]], Zeta'[Interval[{1, 2}, {3, Infinity}]]}, {Interval[{1, Zeta[3]}, {Zeta[2], Infinity}], Interval[{-Infinity, Zeta'[2]}, {Zeta'[3], 0}]}, TestID -> "zeta-infinite-ends"]
VerificationTest[{Zeta[Interval[]], Zeta'[Interval[]], Zeta[Interval[{0, 2}]], Zeta'[Interval[{0, 1/2}, {2, 3}]], Zeta[Interval[{1, 1}]], Zeta'[Interval[{1, 1}, {2, 3}]]}, {Interval[], Interval[], Interval[{-Infinity, -1/2}, {Zeta[2], Infinity}], RealInterval, Interval[], Interval[{Zeta'[2], Zeta'[3]}]}, TestID -> "zeta-below-1"]
VerificationTest[With[{g = Interval[{3/2, 2}, {3, 5}]}, AllTrue[Join[Range[3/2, 2, 1/10], Range[3, 5, 1/4]], IntervalMemberQ[Zeta[g], Zeta[#]] && IntervalMemberQ[Zeta'[g], Zeta'[#]] &]], True, TestID -> "zeta-samples"]
VerificationTest[Zeta[{Interval[{0, 1/2}], Interval[{-5/2, -1}], Interval[{0, 1}], Interval[{-2, 0}, {2, 3}]}[[#]]] & /@ Range[4], {Interval[{Zeta[1/2], -1/2}], Interval[{-1/12, Zeta[-5/2]}], Interval[{-Infinity, -1/2}], Interval[{-1/2, 0}, {Zeta[3], Zeta[2]}]}, TestID -> "zeta-left-of-1"]
VerificationTest[{Zeta[Interval[{-3, 0}]], Zeta[Interval[{-3, 2}]], Zeta'[Interval[{0, 1/2}]]}, {RealInterval, RealInterval, RealInterval}, TestID -> "zeta-no-rule"]
VerificationTest[With[{g = Interval[{-5/2, 9/10}]}, AllTrue[Range[-5/2, 9/10, 1/10], IntervalMemberQ[Zeta[g], Zeta[#]] &]], True, TestID -> "zeta-left-samples"]

(* f[I] is the set of limits of f on (domain of f) \[Intersection] I *)
VerificationTest[{Surd[Interval[{-3, -2}, {1, 16}], 4], Surd[Interval[{-1, 1}], 4], Surd[Interval[{-1, 1}], -4], Surd[Interval[{-3, -2}], 4], Surd[Interval[{0, 0}, {1, 8}], -3], Surd[Interval[{1, 2}], 0]},
 {Interval[{1, 2}], Interval[{0, 1}], Interval[{1, Infinity}], Interval[], Interval[{1/2, 1}], Interval[]}, TestID -> "domain-surd"]
VerificationTest[{Log[Interval[{-1, 1}]], Log[Interval[{-1, 0}]], Log[Interval[{0, 0}, {1, 1}]], Log[Interval[{-3, -2}, {1, E}]], Log[2, Interval[{-1, 8}]]}, {Interval[{-Infinity, 0}], Interval[], Interval[{0, 0}], Interval[{0, 1}], Interval[{-Infinity, 3}]}, SameTest -> (And @@ MapThread[#1 === #2 || IntervalEqual[#1, #2] &, {#1, #2}] &), TestID -> "domain-log"]
VerificationTest[{Sqrt[Interval[{-1, 4}]], Sqrt[Interval[{-2, -1}]], Sqrt[Interval[{-1, 0}]], Interval[{-1, 4}]^(-1/2), Interval[{-1, 8}]^(2/3), 1/Interval[{0, 0}], 1/Interval[{0, 0}, {1, 2}], 1/Interval[{0, 3}], 1/Interval[{-1, 1}]},
 {Interval[{0, 2}], Interval[], Interval[{0, 0}], Interval[{1/2, Infinity}], Interval[{0, 4}], Interval[], Interval[{1/2, 1}], Interval[{1/3, Infinity}], Interval[{-Infinity, -1}, {1, Infinity}]}, TestID -> "domain-power"]
VerificationTest[{ArcSin[Interval[{0, 2}]], ArcCos[Interval[{0, 2}]], ArcCosh[Interval[{0, 1}]], ArcTanh[Interval[{0, 5}]], ArcTanh[Interval[{1, 5}]], ArcSec[Interval[{0, 1/2}]], ArcSec[Interval[{1/2, 2}]], ArcCoth[Interval[{0, 1}]]},
 {Interval[{0, Pi/2}], Interval[{0, Pi/2}], Interval[{0, 0}], Interval[{0, Infinity}], Interval[], Interval[], Interval[{0, Pi/3}], Interval[]}, TestID -> "domain-inverse"]
VerificationTest[{MonotoneEnclosure[Log[x], x, Interval[{0, 0}]], MonotoneEnclosure[Log[x], x, Interval[{0, 1}]], MonotoneEnclosure[x^2, x, Interval[{1, 2}, {3, 4}]], PiecewiseMonotoneEnclosure[1/x, x, {0}, Interval[{-1, 2}]], PiecewiseMonotoneEnclosure[Sign[x], x, {0}, Interval[{-1, 2}]], PiecewiseMonotoneEnclosure[x^2, x, {0}, Interval[{-1, 2}]], PiecewiseMonotoneEnclosure[Sin[x]/x, x, {0}, Interval[{-1, 2}]]},
 {Interval[], Interval[{-Infinity, 0}], Interval[{1, 4}, {9, 16}], Interval[{-Infinity, -1}, {1/2, Infinity}], Interval[{-1, -1}, {0, 0}, {1, 1}], Interval[{0, 4}], Interval[{Sin[2]/2, 1}]}, TestID -> "domain-monotone"]
VerificationTest[{Last[#], First[#], #[[2]]} &[ProveNonNegative[Sqrt, Sqrt, Interval[{-4, -1}]]], {Interval[{-4, -1}], {}, Interval[]}, TestID -> "domain-prove-empty"]
VerificationTest[Most[ProveNonNegative[2 - Log[#] &, 2 - Log[#] &, Interval[{-1, 1}]]], {{}, Interval[]}, TestID -> "domain-prove"]
VerificationTest[First[ProveNonNegative[Log, Log, Interval[{-1, 1}]]][[2]] < 0, True, TestID -> "domain-prove-fail"]
VerificationTest[RigorousMinimize[Sqrt, Sqrt, Interval[{-4, -1}], DetailedOutput -> #] & /@ {True, False}, {{Interval[], Interval[]}, {Interval[], Interval[]}}, TestID -> "domain-minimize-empty"]
VerificationTest[With[{r = Quiet[RigorousMinimize[# Log[#] &, # Log[#] &, Interval[{-1, 1}], DomainTolerance -> 2^-10, RangeTolerance -> 2^-10], Infinity::indet]}, {IntervalMemberQ[First[r], -1/E], IntervalMemberQ[Last[r], 1/E]}], {True, True}, TestID -> "domain-minimize", TimeConstraint -> 20]
(* an enclosure on a box where the function is not defined must not raise the lower bound *)
VerificationTest[With[{f = If[# < 1, 5 + Sqrt[-1 - #^2], #] &, e = Function[x, If[Max[x] <= 1, Interval[{5, 6}], x]]}, IntervalMemberQ[First[RigorousMaximize[f, e, Interval[{0, 3}]]], 3]], True, TestID -> "domain-maximize-undefined-box"]
VerificationTest[SimpleSolve[Log, Log, Interval[{-4, -1}], 1/4], Interval[], TestID -> "domain-solve"]
VerificationTest[With[{r = NewtonsMethod[Log, 1/# &, Interval[{0, 3}]]}, IntervalMemberQ[r, 1] && IntervalWidth[r] < 1/100], True, TestID -> "domain-newton", TimeConstraint -> 20]
VerificationTest[{IntervalIntegrate[Sqrt, Interval[{-1, 1}]], IntervalMemberQ[IntervalIntegrate[Sqrt, Interval[{0, 1}], ErrorBound -> 1/100], 2/3]}, {RealInterval, True}, TestID -> "domain-integrate", TimeConstraint -> 20]
VerificationTest[{Magnitude[Interval[]], Magnitude[Interval[{-3, 2}]], Mignitude[Interval[]]}, {0, 3, Infinity}, TestID -> "magnitude-empty"]

(* IntervalBox *)
VerificationTest[With[{b = IntervalBox[{-3, -1}, {0, 4}]}, {IntervalWidth[b], IntervalRadius[b], IntervalMidpoint[b], Magnitude[b], Mignitude[b], IntervalCorner[b], SimplistInteriorPoint[b], IntervalWidth[{b, b}]}],
 {{2, 4}, {1, 2}, {-2, 2}, {3, 4}, {1, 0}, {-1, 0}, {-2, 2}, {{2, 4}, {2, 4}}}, TestID -> "box-sides"]
(* inexact sides are not rounded outward *)
VerificationTest[With[{b = IntervalBox[{0.1, 0.7}, {-0.3, -0.2}]}, {IntervalCorner[b] === {0.1, -0.2}, IntervalHull[b] === b, IntervalSimplify[{b}] === {b}, SplitInterval[b][[1, 1, 1]] === 0.1}], {True, True, True, True}, TestID -> "box-inexact"]
VerificationTest[{IntervalHull[IntervalBox[{0, 1}, {0, 3}], IntervalBox[{4, 5}, {-1, 0}]], IntervalHull[IntervalBox[], IntervalBox[{1, 2}, {3, 4}]], IntervalHull[IntervalBox[], IntervalBox[]]},
 {IntervalBox[{0, 5}, {-1, 3}], IntervalBox[{1, 2}, {3, 4}], IntervalBox[]}, TestID -> "box-hull"]
VerificationTest[{IntervalSimplify[{}], IntervalSimplify[{IntervalBox[]}],
  IntervalSimplify[{IntervalBox[{0, 1}, {5, 6}], IntervalBox[{0, 1}, {1, 2}], IntervalBox[{1, 2}, {0, 1}], IntervalBox[{0, 1}, {0, 1}]}],
  IntervalSimplify[{IntervalBox[{0, 1}, {0, 5}], IntervalBox[{0, 1}, {1, 2}], IntervalBox[{0, 1}, {Sqrt[2], 6}]}],
  IntervalSimplify[Table[IntervalBox[{0, 1}, {0, 1}, {0, 1}], 2]]},
 {{}, {}, {IntervalBox[{0, 1}, {0, 2}], IntervalBox[{0, 1}, {5, 6}], IntervalBox[{1, 2}, {0, 1}]}, {IntervalBox[{0, 1}, {0, 6}]}, {IntervalBox[{0, 1}, {0, 1}, {0, 1}]}}, TestID -> "box-simplify"]
VerificationTest[With[{a = IntervalBox[{0, 1}, {0, 3}], b = IntervalBox[{0, 1}, {0, 2}], c = IntervalBox[{0, 1}, {0, 3}, {0, 1}]}, {IntervalEqual[a], IntervalEqual[a, a, a], IntervalEqual[a, b], IntervalEqual[a, a, b], IntervalEqual[a, c]}], {True, True, False, False, False}, TestID -> "box-equal"]
VerificationTest[Head /@ {SplitInterval[IntervalBox[{0, 1}, {0, 2}], Method -> #][[1]], SplitInterval[Interval[{0, 1}], Method -> #][[1]]} & /@ {"Every Dimension", "Fattest Dimension", "Random Dimension", "Each Dimension"}, Table[{IntervalBox, Interval}, 4], TestID -> "box-split-heads"]
VerificationTest[Round[{NRange[x^2 + y, {x, y}, IntervalBox[{-1, 2}, {0, 1}]], NRange[x^2, x, Interval[{-1, 2}]], NRange[x^2, {x}, Interval[{-3, -2}, {1, 2}]], NRange[x + y, {x, y}, {IntervalBox[{0, 1}, {0, 1}], IntervalBox[{2, 3}, {0, 1}]}]}, 1/100], {{0, 5}, {0, 4}, {1, 9}, {0, 4}}, TestID -> "box-nrange", TimeConstraint -> 20]
VerificationTest[With[{r = RigorousMinimize[#1^2 + #2^2 &, #1^2 + #2^2 &, IntervalBox[{-1, 3}, {-1, 3}], RangeTolerance -> 1/100, DetailedOutput -> False]}, MatchQ[Last[r], IntervalBox[{_, _}, {_, _}]] && AllTrue[List @@ Last[r], First[#] <= 0 <= Last[#] &]], True, TestID -> "box-minimize-hull"]
VerificationTest[Union[Map[Head, Join @@ Rest[ProveNonNegative[#1 #2 &, #1 #2 + 1/10 &, IntervalBox[{0, 1}, {-1/2, 1}], MaxDepth -> 3, Certificate -> #]]]] & /@ {True, False}, {{IntervalBox}, {IntervalBox}}, TestID -> "box-prove-heads"]
(* the sides must be turned into intervals: applied to the lists themselves, this gives {1, 3} *)
VerificationTest[With[{f = #1^2 - #1 #2 + #2^2 &}, {f @@ Interval /@ IntervalBox[{-1, 1}, {0, 2}], First[ProveNonNegative[f[##] - 1 &, f[##] - 1 &, IntervalBox[{-1, 1}, {0, 2}]]] =!= {}}], {Interval[{-2, 7}], True}, TestID -> "box-apply"]
(* a list of boxes is their union *)
VerificationTest[With[{f = #1^2 + #2^2 &, two = {IntervalBox[{-3, -2}, {0, 1}], IntervalBox[{1, 2}, {0, 1}]}},
  {IntervalMemberQ[First[RigorousMinimize[f, f, two]], 1], IntervalMemberQ[First[RigorousMaximize[f, f, two]], 10], Rest[ProveNonNegative[f, f, two]], SimpleSolve[f[##] - 9 &, f[##] - 9 &, two, 1/4] =!= {}, ProveNonNegative[f[##] - 2 &, f[##] - 2 &, two][[1, 2]] < 0}],
 {True, True, {{}, {IntervalBox[{-3, -2}, {0, 1}], IntervalBox[{1, 2}, {0, 1}]}}, True, True}, TestID -> "box-union", TimeConstraint -> 20]
VerificationTest[With[{f = (#1 - 1/3)^2 + (#2 - 1/5)^2 &}, With[{r = Last[RigorousMinimize[f, f, IntervalBox[{-1, 1}, {-1, 1}], RangeTolerance -> 1/100]]}, IntervalMemberQ[First[RigorousMinimize[f, f, r]], 0]]], True, TestID -> "box-refine", TimeConstraint -> 20]
(* empty domains *)
VerificationTest[With[{f = #1 + #2 &}, {RigorousMinimize[f, f, #], RigorousMinimize[f, f, #, DetailedOutput -> False], ProveNonNegative[f, f, #], SimpleSolve[f, f, #, 1]}] & /@ {IntervalBox[], {}}, Table[{{Interval[], {}}, {Interval[], IntervalBox[]}, {{}, {}, {}}, {}}, 2], TestID -> "box-empty-domain"]
VerificationTest[{RigorousMinimize[# &, # &, Interval[]], ProveNonNegative[# &, # &, Interval[]], SimpleSolve[# &, # &, Interval[], 1]}, {{Interval[], Interval[]}, {{}, Interval[], Interval[]}, Interval[]}, TestID -> "interval-empty-domain"]
(* unions of intervals *)
VerificationTest[{ProveNonNegative[#^2 - 1 &, #^2 - 1 &, Interval[{-3, -2}, {1, 2}]], First[ProveNonNegative[#^2 - 5 &, #^2 - 5 &, Interval[{-4, -3}, {1, 2}]]][[2]] < 0}, {{{}, Interval[], Interval[{-3, -2}, {1, 2}]}, True}, TestID -> "interval-prove-union"]
VerificationTest[With[{s = SimpleSolve[#^2 - 2 &, #^2 - 2 &, Interval[{-2, -1}, {1, 2}], 1/100]}, {Length[s], IntervalMemberQ[s, -Sqrt[2]], IntervalMemberQ[s, Sqrt[2]]}], {2, True, True}, TestID -> "interval-solve-union"]
VerificationTest[RigorousMaximize[#^2 &, #^2 &, Interval[{-2, -1}, {1, 2}], DetailedOutput -> #][[2]] & /@ {True, False} // Map[{Length[#], Min[#] == -2, Max[#] == 2} &], {{2, True, True}, {1, True, True}}, TestID -> "interval-maximize-union"]
(* arguments that are not valid domains or boxes *)
VerificationTest[Head[RigorousMinimize[#^2 &, #^2 &, {Interval[{0, 1}]}]], RigorousMinimize, {RigorousMinimize::domain}, TestID -> "box-message-minimize"]
VerificationTest[Head[RigorousMaximize[#1 + #2 &, #1 + #2 &, IntervalBox[Interval[{0, 1}], Interval[{0, 1}]]]], RigorousMaximize, {RigorousMaximize::domain}, TestID -> "box-message-interval-sides"]
VerificationTest[Head[ProveNonNegative[#^2 &, #^2 &, IntervalBox[{0, 1}]]], ProveNonNegative, {ProveNonNegative::domain}, TestID -> "box-message-prove"]
VerificationTest[Head[SimpleSolve[#1 + #2 &, #1 + #2 &, IntervalBox[{2, 1}, {0, 1}], 1/4]], SimpleSolve, {SimpleSolve::domain}, TestID -> "box-message-solve"]
VerificationTest[Head[SimpleSolve[Plus, Plus, {IntervalBox[{0, 1}, {0, 1}], IntervalBox[{0, 1}, {0, 1}, {0, 1}]}, 1/4]], SimpleSolve, {SimpleSolve::domain}, TestID -> "box-message-mixed-dimensions"]
VerificationTest[Head[IntervalGraphics[{}, IntervalBox[{0, 1}, {0, 1}, {0, 1}]]], IntervalGraphics, {IntervalGraphics::box}, TestID -> "box-message-graphics"]
VerificationTest[Head[IntervalWidth[IntervalBox[{2, 1}, {0, 1}]]], IntervalWidth, {IntervalWidth::box}, TestID -> "box-message-width"]
VerificationTest[Head[SplitInterval[IntervalBox[{0, 1}]]], SplitInterval, {SplitInterval::box}, TestID -> "box-message-split"]

(* Method -> "Newton": {value, bounds on the location} of the minimum and maximum, checked against exact values *)
newtonCheck[f_, int_, {min_, argmin_}, {max_, argmax_}] := With[{lo = Quiet[RigorousMinimize[f, f, int, Method -> "Newton"]], hi = Quiet[RigorousMaximize[f, f, int, Method -> "Newton"]]},
  {IntervalMemberQ[First[lo], min], IntervalMemberQ[Last[lo], argmin], IntervalMemberQ[First[hi], max], IntervalMemberQ[Last[hi], argmax]}];
VerificationTest[newtonCheck[(# - 1) (# - 3) (#^2 + 2) + 7 &, Interval[{0, 3}], {With[{r = Root[4 #^3 - 12 #^2 + 10 # - 8 &, 1]}, (r - 1) (r - 3) (r^2 + 2) + 7], Root[4 #^3 - 12 #^2 + 10 # - 8 &, 1]}, {13, 0}], {True, True, True, True}, TestID -> "newton-opt-quartic", TimeConstraint -> 20]
VerificationTest[newtonCheck[#/(1 + #^2) &, Interval[{-5, 5}], {-1/2, -1}, {1/2, 1}], {True, True, True, True}, TestID -> "newton-opt-bell", TimeConstraint -> 20]
VerificationTest[newtonCheck[Sqrt[#^2] + #/3 &, Interval[{-1, 2}], {0, 0}, {8/3, 2}], {True, True, True, True}, TestID -> "newton-opt-kink", TimeConstraint -> 20]
VerificationTest[newtonCheck[CubeRoot[#]^2 &, Interval[{-1, 1}], {0, 0}, {1, -1}], {True, True, True, True}, TestID -> "newton-opt-cusp", TimeConstraint -> 20]
VerificationTest[newtonCheck[1/# &, Interval[{-1, 1}], {-Infinity, 0}, {Infinity, 0}], {True, True, True, True}, TestID -> "newton-opt-pole", TimeConstraint -> 20]
VerificationTest[newtonCheck[ArcCot, Interval[{-1, 1}], {-Pi/2, 0}, {Pi/2, 0}], {True, True, True, True}, TestID -> "newton-opt-jump", TimeConstraint -> 20]
(* f is not defined at the left end, or on part of the interval *)
VerificationTest[newtonCheck[Log, Interval[{0, 1}], {-Infinity, 0}, {0, 1}], {True, True, True, True}, TestID -> "newton-opt-limit-at-end", TimeConstraint -> 20]
VerificationTest[newtonCheck[#^(5/2) + # &, Interval[{-1/100, 1}], {0, 0}, {2, 1}], {True, True, True, True}, TestID -> "newton-opt-domain-end", TimeConstraint -> 20]
VerificationTest[newtonCheck[(#^2 - 1)^(5/2) + # &, Interval[{-11/10, 2}], {-1.0898, -1.1}, {3^(5/2) + 2, 2}][[3 ;;]], {True, True}, TestID -> "newton-opt-domain-gap", TimeConstraint -> 20]
VerificationTest[newtonCheck[#^2 &, Interval[{-3, -2}, {1, 1}, {2, 3}], {1, 1}, {9, -3}], {True, True, True, True}, TestID -> "newton-opt-union", TimeConstraint -> 20]
VerificationTest[RigorousMinimize[(#^2 - 1)^2 &, (#^2 - 1)^2 &, RealInterval, Method -> "Newton"] // {IntervalMemberQ[First[#], 0], IntervalMemberQ[Last[#], -1], IntervalMemberQ[Last[#], 1], Length[Last[#]]} &, {True, True, True, 2}, TestID -> "newton-opt-unbounded", TimeConstraint -> 20]
VerificationTest[{RigorousMaximize[Sin, Sin, Interval[], Method -> "Newton"], RigorousMaximize[Sqrt, Sqrt, Interval[{-2, -1}], Method -> "Newton"]}, {{Interval[], Interval[]}, {Interval[], Interval[]}}, TestID -> "newton-opt-empty"]
(* the point of the method: few evaluations of the enclosure, and tight results *)
VerificationTest[Block[{n = 0}, With[{r = RigorousMinimize[Sin[#] + Sin[10 #/3] &, (n++; Sin[#] + Sin[10 #/3]) &, Interval[{27/10, 15/2}], Method -> "Newton"]}, {n < 100, IntervalWidth[First[r]] < 10^-8, IntervalWidth[Last[r]] < 10^-7}]], {True, True, True}, TestID -> "newton-opt-few-evaluations", TimeConstraint -> 20]
(* derivatives given by the caller *)
VerificationTest[With[{f = Abs[#]^3 - # &}, RigorousMinimize[f, f, Interval[{-1, 2}], Method -> {"Newton", 3 # Abs[#] - 1 &, 6 Abs[#] &}]] // {IntervalMemberQ[First[#], -2/(3 Sqrt[3])], IntervalMemberQ[Last[#], 1/Sqrt[3]]} &, {True, True}, TestID -> "newton-opt-given-derivatives", TimeConstraint -> 20]
VerificationTest[IntervalMemberQ[First[RigorousMinimize[#^(5/2) + # &, #^(5/2) + # &, Interval[{-1/100, 1}], Method -> {"Newton", 5/2 #^(3/2) + 1 &, 15/4 #^(1/2) &}]], 0], True, TestID -> "newton-opt-given-undefined", TimeConstraint -> 20]
VerificationTest[IntervalMemberQ[First[RigorousMaximize[Sin, Sin, Interval[{0, 3}], Method -> {"Newton", Function[x, Cos[x]], RealInterval &}]], 1], True, TestID -> "newton-opt-given-no-information", TimeConstraint -> 20]
(* a formula that cannot be checked, and invalid methods *)
VerificationTest[IntervalMemberQ[First[RigorousMinimize[Abs[# - 1/3] &, Abs[# - 1/3] &, Interval[{0, 1}], Method -> "Newton"]], 0], True, {RigorousMinimize::smooth}, TestID -> "newton-opt-not-smooth", TimeConstraint -> 20]
VerificationTest[Head[RigorousMaximize[Plus, Plus, IntervalBox[{0, 1}, {0, 1}], Method -> "Newton"]], RigorousMaximize, {RigorousMaximize::method}, TestID -> "newton-opt-box"]
VerificationTest[Head[RigorousMinimize[Sin, Sin, Interval[{0, 1}], Method -> "Other"]], RigorousMinimize, {RigorousMinimize::method}, TestID -> "newton-opt-invalid"]
(* bounds that are too large to compare must not make the domain look empty *)
VerificationTest[TimeConstrained[First[Quiet[RigorousMaximize[Exp[-#] &, Exp[-#] &, RealInterval]]], 2, "unfinished"] =!= Interval[], True, TestID -> "maximize-huge-values", TimeConstraint -> 20]

(* each command's usage message is repeated, as a comment, just before its code *)
VerificationTest[With[{code = Last[StringSplit[Import[FileNameJoin[{DirectoryName[$TestFileName], "IntervalTools.wl"}], "Text"], "Begin[\"`Private`\"]"]],
   options = {"SplittingMethod", "MaxDepth", "Certificate", "ErrorBound", "DomainBound", "DomainTolerance", "RangeTolerance", "DetailedOutput"}},
  Select[Complement[Names["IntervalTools`*"], options], StringFreeQ[code, "(*\n" <> ToExpression[# <> "::usage"] <> "\n*)"] &]], {}, TestID -> "usage-comments-match"]
