(* Regression tests. Run with TestReport["IntervalToolsTests.wlt"] from the package directory. *)

Get[FileNameJoin[{DirectoryName[$TestFileName], "IntervalTools.wl"}]];

VerificationTest[Complement[Names["IntervalTools`*"], Select[Names["IntervalTools`*"], StringQ[ToExpression[# <> "::usage"]] &]], {}, TestID -> "usage-all-public-symbols"]

(* splitting *)
VerificationTest[SplitInterval[IntervalBox[Interval[{0, 1}], Interval[{0, 2}]], Method -> "Each Dimension"],
 {IntervalBox[Interval[{0, 1/2}], Interval[{0, 2}]], IntervalBox[Interval[{1/2, 1}], Interval[{0, 2}]], IntervalBox[Interval[{0, 1}], Interval[{0, 1}]], IntervalBox[Interval[{0, 1}], Interval[{1, 2}]]}, TestID -> "split-each"]
VerificationTest[SplitInterval[IntervalBox[Interval[{0, 1}], Interval[{2, 2}]]], {IntervalBox[Interval[{0, 1/2}], Interval[{2, 2}]], IntervalBox[Interval[{1/2, 1}], Interval[{2, 2}]]}, TestID -> "split-zero-width"]
VerificationTest[SplitInterval[IntervalBox[Interval[{2, 2}]], Method -> #] & /@ {"Every Dimension", "Fattest Dimension", "Random Dimension", "Each Dimension"}, Table[{IntervalBox[Interval[{2, 2}]]}, 4], TestID -> "split-point-box"]
VerificationTest[SplitInterval[Interval[{-2, -1}, {1, 2}]], {Interval[{-2, -1}], Interval[{1, 2}]}, TestID -> "split-gap"]

(* primitives *)
VerificationTest[{Mignitude[Interval[{-3, -2}, {1, 5}]], Mignitude[Interval[{-3, -1}, {4, 5}]], Mignitude[Interval[{-1, 2}]]}, {1, 1, 0}, TestID -> "mignitude"]
VerificationTest[IntervalCorner[{Interval[{-3, -2}, {1, 5}], Interval[{-3, -1}, {4, 5}], Interval[{1, 2}], Interval[{-3, -2}], Interval[{-1, 1}]}], {1, -1, 1, -2, 0}, TestID -> "corner"]
VerificationTest[Surd[Interval[{-1, 1}], -3], Interval[{-Infinity, -1}, {1, Infinity}], TestID -> "surd-pole"]
VerificationTest[Surd[Interval[{1, 8}], -3], Interval[{1/2, 1}], TestID -> "surd-negative-index"]
VerificationTest[Surd[Interval[{-8, -1}], -3], Interval[{-1, -1/2}], TestID -> "surd-negative-index-2"]
VerificationTest[{IntervalHull[Interval[]], IntervalHull[Interval[], Interval[]], IntervalHull[Interval[{1, 2}], Interval[]]}, {Interval[], Interval[], Interval[{1, 2}]}, TestID -> "hull-empty"]

(* ProveNonNegative *)
VerificationTest[First[ProveNonNegative[#1 - #2 + 1/2 &, #1 - #2 + 1/2 &, IntervalBox[Interval[{0, 3}], Interval[{0, 1}]], SplittingMethod -> "Each Dimension"]] =!= {}, True, TestID -> "prove-each"]
VerificationTest[ProveNonNegative[#^2 - 2 &, #^2 - 2 &, IntervalBox[Interval[{0, 0}]]][[1, 1]], {0}, TestID -> "prove-point"]
VerificationTest[ProveNonNegative[# &, Indeterminate &, IntervalBox[Interval[{0, 1}]], MaxDepth -> 0], {{}, {IntervalBox[Interval[{0, 1}]]}, {}}, TestID -> "prove-indeterminate"]

(* optimizers *)
SeedRandom[1]; (* "Random Dimension" can be slow for an unlucky seed *)
VerificationTest[With[{r = RigorousMinimize[#1^2 + (#2 - 1/3)^2 &, #1^2 + (#2 - 1/3)^2 &, IntervalBox[Interval[{-1, 3}], Interval[{-1, 3}]], RangeTolerance -> 1/100, SplittingMethod -> #]}, 
    IntervalMemberQ[First[r], 0] && IntervalWidth[First[r]] < 1/50 && AnyTrue[Last[r], IntervalMemberQ[#[[1]], 0] && IntervalMemberQ[#[[2]], 1/3] &]] & /@ {"Every Dimension", "Fattest Dimension", "Random Dimension", "Each Dimension"}, {True, True, True, True}, TestID -> "minimize-2d", TimeConstraint -> 30]
VerificationTest[With[{r = RigorousMinimize[#^2 &, #^2 &, IntervalBox[Interval[{-2, -1}, {1, 2}]]]}, {IntervalMemberQ[First[r], 1], IntervalWidth[First[r]] < 2^-19, AnyTrue[Last[r], IntervalMemberQ[First[#], -1] &], AnyTrue[Last[r], IntervalMemberQ[First[#], 1] &]}], {True, True, True, True}, TestID -> "minimize-gap"]
VerificationTest[RigorousMinimize[#^2 - 2 &, #^2 - 2 &, IntervalBox[Interval[{3, 3}]]], {Interval[{7, 7}], {IntervalBox[Interval[{3, 3}]]}}, TestID -> "minimize-point"]
VerificationTest[With[{r = RigorousMinimize[#1^2 + (#2 - 1/3)^2 + #3^2 &, #1^2 + (#2 - 1/3)^2 + #3^2 &, IntervalBox[Interval[{-1, 3}], Interval[{-1, 3}], Interval[{-1, 2}]], RangeTolerance -> 1/10]}, MatchQ[Last[r], {IntervalBox[_Interval, _Interval, _Interval] ..}] && IntervalMemberQ[First[r], 0]], True, TestID -> "minimize-3d"]

(* zeros *)
VerificationTest[SimpleSolve[#^2 - 2 &, #^2 - 2 &, IntervalBox[Interval[{0, 2}]], 1/10], {IntervalBox[Interval[{11/8, 23/16}]]}, TestID -> "simplesolve"]
VerificationTest[With[{r = SimpleSolve[#1^2 + #2^2 - 1 &, #1^2 + #2^2 - 1 &, IntervalBox[Interval[{0, 2}], Interval[{0, 2}]], 1/4, SplittingMethod -> #]}, r =!= {} && AllTrue[r, Max[IntervalWidth[#]] <= 1/4 &] && AnyTrue[r, IntervalMemberQ[#[[1]], 3/5] && IntervalMemberQ[#[[2]], 4/5] &]] & /@ {"Every Dimension", "Fattest Dimension", "Random Dimension", "Each Dimension"}, {True, True, True, True}, TestID -> "simplesolve-2d", TimeConstraint -> 20]
VerificationTest[With[{r = NewtonsMethod[Cos, -Sin[#] &, Interval[{-2, -1}]]}, IntervalMemberQ[r, -Pi/2] && IntervalWidth[r] < 10^-6], True, TestID -> "newton-negative", TimeConstraint -> 10]
VerificationTest[With[{r = NewtonsMethod[#^2 - 2 &, 2 # &, #]}, IntervalMemberQ[r, #2] && Max[Map[Last[#] - First[#] &, List @@ r]] < 10^-6] & @@@ {{Interval[{-2, -1}], -Sqrt[2]}, {Interval[{1, 2}], Sqrt[2]}, {Interval[{0, Infinity}], Sqrt[2]}, {RealInterval, Sqrt[2]}, {RealInterval, -Sqrt[2]}}, {True, True, True, True, True}, TestID -> "newton-sqrt2", TimeConstraint -> 20]
VerificationTest[With[{r = NewtonsMethod[#^3 - # &, 3 #^2 - 1 &, Interval[{-2, 2}]]}, Map[IntervalMemberQ[r, #] &, {-1, 0, 1}]], {True, True, True}, TestID -> "newton-zero-at-midpoint", TimeConstraint -> 20]
VerificationTest[NewtonsMethod[#^2 - 2 &, 2 # &, Interval[{3, 4}]], Interval[], TestID -> "newton-none"]

(* integration and plots *)
VerificationTest[With[{r = IntervalIntegrate[#^2 &, #1, ErrorBound -> 1/100]}, IntervalMemberQ[r, #2] && IntervalWidth[r] < 2/100] & @@@ {{Interval[{0, 1}], 1/3}, {Interval[{0, 1}, {2, 3}], 20/3}}, {True, True}, TestID -> "integrate", TimeConstraint -> 20]
VerificationTest[Union[Map[Head, Rest[First[RigorousPlot[1/(# - 1/3) &, Interval[{-1, 2}], Interval[{-1000, 1000}]]]]]], {Rectangle}, TestID -> "plot-rectangles"]
VerificationTest[With[{g = First[IntervalGraphics[{IntervalBox[Interval[{0, 1}], Interval[{0, 1}]], IntervalBox[Interval[{2, 2 + 1/1000}], Interval[{2, 2 + 1/1000}]], IntervalBox[Interval[{3, 3}], Interval[{0, 1}]]}, IntervalBox[Interval[{0, 4}], Interval[{0, 4}]], Red]]}, {Cases[g[[1]], _Point | _Rectangle | Red], Cases[g[[2]], _Point | _Rectangle | Red]}],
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
VerificationTest[{Last[#], First[#], #[[2]]} &[ProveNonNegative[Sqrt, Sqrt, IntervalBox[Interval[{-4, -1}]]]], {{IntervalBox[Interval[{-4, -1}]]}, {}, {}}, TestID -> "domain-prove-empty"]
VerificationTest[Most[ProveNonNegative[2 - Log[#] &, 2 - Log[#] &, IntervalBox[Interval[{-1, 1}]]]], {{}, {}}, TestID -> "domain-prove"]
VerificationTest[First[ProveNonNegative[Log, Log, IntervalBox[Interval[{-1, 1}]]]][[2]] < 0, True, TestID -> "domain-prove-fail"]
VerificationTest[RigorousMinimize[Sqrt, Sqrt, IntervalBox[Interval[{-4, -1}]], DetailedOutput -> #] & /@ {True, False}, {{Interval[], {}}, {Interval[], IntervalBox[Interval[]]}}, TestID -> "domain-minimize-empty"]
VerificationTest[With[{r = Quiet[RigorousMinimize[# Log[#] &, # Log[#] &, IntervalBox[Interval[{-1, 1}]], DomainTolerance -> 2^-10, RangeTolerance -> 2^-10], Infinity::indet]}, {IntervalMemberQ[First[r], -1/E], AnyTrue[Last[r], IntervalMemberQ[First[#], 1/E] &]}], {True, True}, TestID -> "domain-minimize", TimeConstraint -> 20]
(* an enclosure on a box where the function is not defined must not raise the lower bound *)
VerificationTest[With[{f = If[# < 1, 5 + Sqrt[-1 - #^2], #] &, e = Function[x, If[Max[x] <= 1, Interval[{5, 6}], x]]}, IntervalMemberQ[First[RigorousMaximize[f, e, IntervalBox[Interval[{0, 3}]]]], 3]], True, TestID -> "domain-maximize-undefined-box"]
VerificationTest[SimpleSolve[Log, Log, IntervalBox[Interval[{-4, -1}]], 1/4], {}, TestID -> "domain-solve"]
VerificationTest[With[{r = NewtonsMethod[Log, 1/# &, Interval[{0, 3}]]}, IntervalMemberQ[r, 1] && IntervalWidth[r] < 1/100], True, TestID -> "domain-newton", TimeConstraint -> 20]
VerificationTest[{IntervalIntegrate[Sqrt, Interval[{-1, 1}]], IntervalMemberQ[IntervalIntegrate[Sqrt, Interval[{0, 1}], ErrorBound -> 1/100], 2/3]}, {RealInterval, True}, TestID -> "domain-integrate", TimeConstraint -> 20]
VerificationTest[{Magnitude[Interval[]], Magnitude[Interval[{-3, 2}]], Mignitude[Interval[]]}, {0, 3, Infinity}, TestID -> "magnitude-empty"]

(* IntervalBox *)
VerificationTest[With[{b = IntervalBox[Interval[{-3, -1}], Interval[{0, 4}]]}, {IntervalWidth[b], IntervalRadius[b], IntervalMidpoint[b], Magnitude[b], Mignitude[b], IntervalCorner[b], SimplistInteriorPoint[b], IntervalWidth[{b, b}]}],
 {{2, 4}, {1, 2}, {-2, 2}, {3, 4}, {1, 0}, {-1, 0}, {-2, 2}, {{2, 4}, {2, 4}}}, TestID -> "box-sides"]
VerificationTest[{IntervalHull[IntervalBox[Interval[{0, 1}], Interval[{0, 1}, {2, 3}]], IntervalBox[Interval[{4, 5}], Interval[{-1, 0}]]], IntervalHull[IntervalBox[Interval[{0, 1}, {2, 3}]]], IntervalHull[IntervalBox[Interval[]], IntervalBox[Interval[{1, 2}]]]},
 {IntervalBox[Interval[{0, 5}], Interval[{-1, 3}]], IntervalBox[Interval[{0, 3}]], IntervalBox[Interval[{1, 2}]]}, TestID -> "box-hull"]
VerificationTest[{IntervalSimplify[{}], IntervalSimplify[{IntervalBox[Interval[{0, 1}]], IntervalBox[Interval[{5, 6}]], IntervalBox[Interval[{1, 2}]]}],
  IntervalSimplify[{IntervalBox[Interval[{0, 1}], Interval[{0, 1}]], IntervalBox[Interval[{0, 1}], Interval[{1, 2}]], IntervalBox[Interval[{1, 2}], Interval[{0, 1}]]}],
  IntervalSimplify[Table[IntervalBox[Interval[{0, 1}], Interval[{0, 1}], Interval[{0, 1}]], 2]]},
 {{}, {IntervalBox[Interval[{0, 2}]], IntervalBox[Interval[{5, 6}]]}, {IntervalBox[Interval[{0, 1}], Interval[{0, 2}]], IntervalBox[Interval[{1, 2}], Interval[{0, 1}]]}, {IntervalBox[Interval[{0, 1}], Interval[{0, 1}], Interval[{0, 1}]]}}, TestID -> "box-simplify"]
VerificationTest[With[{a = IntervalBox[Interval[{0, 1}], Interval[{0, 3}]], b = IntervalBox[Interval[{0, 1}], Interval[{0, 1}, {2, 3}]], c = IntervalBox[Interval[{0, 1}]]}, {IntervalEqual[a], IntervalEqual[a, b], IntervalEqual[a, b, a], IntervalEqual[a, c], IntervalEqual[c, IntervalBox[Interval[{0, 2}]]]}], {True, True, True, False, False}, TestID -> "box-equal"]
VerificationTest[Head /@ {SplitInterval[IntervalBox[Interval[{0, 1}], Interval[{0, 2}]], Method -> #][[1]], SplitInterval[Interval[{0, 1}]][[1]]} & /@ {"Every Dimension", "Fattest Dimension", "Random Dimension", "Each Dimension"}, Table[{IntervalBox, Interval}, 4], TestID -> "box-split-heads"]
VerificationTest[Round[NRange[x^2 + y, {x, y}, IntervalBox[Interval[{-1, 2}], Interval[{0, 1}]]], 1/100], {0, 5}, TestID -> "box-nrange", TimeConstraint -> 20]
VerificationTest[With[{r = RigorousMinimize[#1^2 + #2^2 &, #1^2 + #2^2 &, IntervalBox[Interval[{-1, 3}], Interval[{-1, 3}]], RangeTolerance -> 1/100, DetailedOutput -> False]}, MatchQ[Last[r], IntervalBox[_Interval, _Interval]] && AllTrue[List @@ Last[r], IntervalMemberQ[#, 0] &]], True, TestID -> "box-minimize-hull"]
VerificationTest[Union[Map[Head, Join @@ Rest[ProveNonNegative[#1 #2 &, #1 #2 + 1/10 &, IntervalBox[Interval[{0, 1}], Interval[{-1/2, 1}]], MaxDepth -> 3, Certificate -> #]]]] & /@ {True, False}, {{IntervalBox}, {IntervalBox}}, TestID -> "box-prove-heads"]
(* a list is not a box *)
VerificationTest[Head[RigorousMinimize[#^2 &, #^2 &, {Interval[{0, 1}]}]], RigorousMinimize, {RigorousMinimize::box}, TestID -> "box-message-minimize"]
VerificationTest[Head[ProveNonNegative[#^2 &, #^2 &, IntervalBox[3]]], ProveNonNegative, {ProveNonNegative::box}, TestID -> "box-message-prove"]
VerificationTest[Head[SimpleSolve[#^2 &, #^2 &, {Interval[{0, 1}]}, 1/4]], SimpleSolve, {SimpleSolve::box}, TestID -> "box-message-solve"]
VerificationTest[Head[IntervalGraphics[{}, {Interval[{0, 1}], Interval[{0, 1}]}]], IntervalGraphics, {IntervalGraphics::box}, TestID -> "box-message-graphics"]

(* each command's usage message is repeated, as a comment, just before its code *)
VerificationTest[With[{code = Last[StringSplit[Import[FileNameJoin[{DirectoryName[$TestFileName], "IntervalTools.wl"}], "Text"], "Begin[\"`Private`\"]"]],
   options = {"SplittingMethod", "MaxDepth", "Certificate", "ErrorBound", "DomainBound", "DomainTolerance", "RangeTolerance", "DetailedOutput"}},
  Select[Complement[Names["IntervalTools`*"], options], StringFreeQ[code, "(*\n" <> ToExpression[# <> "::usage"] <> "\n*)"] &]], {}, TestID -> "usage-comments-match"]
