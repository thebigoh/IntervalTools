(* Regression tests. Run with TestReport["IntervalToolsTests.wlt"] from the package directory. *)

Get[FileNameJoin[{DirectoryName[$TestFileName], "IntervalTools.wl"}]];

VerificationTest[Complement[Names["IntervalTools`*"], Select[Names["IntervalTools`*"], StringQ[ToExpression[# <> "::usage"]] &]], {}, TestID -> "usage-all-public-symbols"]

(* splitting *)
VerificationTest[SplitInterval[{Interval[{0, 1}], Interval[{0, 2}]}, Method -> "Each Dimension"],
 {{Interval[{0, 1/2}], Interval[{0, 2}]}, {Interval[{1/2, 1}], Interval[{0, 2}]}, {Interval[{0, 1}], Interval[{0, 1}]}, {Interval[{0, 1}], Interval[{1, 2}]}}, TestID -> "split-each"]
VerificationTest[SplitInterval[{Interval[{0, 1}], Interval[{2, 2}]}], {{Interval[{0, 1/2}], Interval[{2, 2}]}, {Interval[{1/2, 1}], Interval[{2, 2}]}}, TestID -> "split-zero-width"]
VerificationTest[SplitInterval[{Interval[{2, 2}]}, Method -> #] & /@ {"Every Dimension", "Fattest Dimension", "Random Dimension", "Each Dimension"}, Table[{{Interval[{2, 2}]}}, 4], TestID -> "split-point-box"]
VerificationTest[SplitInterval[Interval[{-2, -1}, {1, 2}]], {Interval[{-2, -1}], Interval[{1, 2}]}, TestID -> "split-gap"]

(* primitives *)
VerificationTest[{Mignitude[Interval[{-3, -2}, {1, 5}]], Mignitude[Interval[{-3, -1}, {4, 5}]], Mignitude[Interval[{-1, 2}]]}, {1, 1, 0}, TestID -> "mignitude"]
VerificationTest[IntervalCorner[{Interval[{-3, -2}, {1, 5}], Interval[{-3, -1}, {4, 5}], Interval[{1, 2}], Interval[{-3, -2}], Interval[{-1, 1}]}], {1, -1, 1, -2, 0}, TestID -> "corner"]
VerificationTest[Surd[Interval[{-1, 1}], -3], Interval[{-Infinity, -1}, {1, Infinity}], TestID -> "surd-pole"]
VerificationTest[Surd[Interval[{1, 8}], -3], Interval[{1/2, 1}], TestID -> "surd-negative-index"]
VerificationTest[Surd[Interval[{-8, -1}], -3], Interval[{-1, -1/2}], TestID -> "surd-negative-index-2"]
VerificationTest[{IntervalHull[Interval[]], IntervalHull[Interval[], Interval[]], IntervalHull[Interval[{1, 2}], Interval[]]}, {Interval[], Interval[], Interval[{1, 2}]}, TestID -> "hull-empty"]

(* ProveNonNegative *)
VerificationTest[First[ProveNonNegative[#1 - #2 + 1/2 &, #1 - #2 + 1/2 &, {Interval[{0, 3}], Interval[{0, 1}]}, SplittingMethod -> "Each Dimension"]] =!= {}, True, TestID -> "prove-each"]
VerificationTest[ProveNonNegative[#^2 - 2 &, #^2 - 2 &, {Interval[{0, 0}]}][[1, 1]], {0}, TestID -> "prove-point"]
VerificationTest[ProveNonNegative[# &, Indeterminate &, {Interval[{0, 1}]}, MaxDepth -> 0], {{}, {{Interval[{0, 1}]}}, {}}, TestID -> "prove-indeterminate"]

(* optimizers *)
SeedRandom[1]; (* "Random Dimension" can be slow for an unlucky seed *)
VerificationTest[With[{r = RigorousMinimize[#1^2 + (#2 - 1/3)^2 &, #1^2 + (#2 - 1/3)^2 &, {Interval[{-1, 3}], Interval[{-1, 3}]}, RangeTolerance -> 1/100, SplittingMethod -> #]}, 
    IntervalMemberQ[First[r], 0] && IntervalWidth[First[r]] < 1/50 && AnyTrue[Last[r], IntervalMemberQ[#[[1]], 0] && IntervalMemberQ[#[[2]], 1/3] &]] & /@ {"Every Dimension", "Fattest Dimension", "Random Dimension", "Each Dimension"}, {True, True, True, True}, TestID -> "minimize-2d", TimeConstraint -> 30]
VerificationTest[With[{r = RigorousMinimize[#^2 &, #^2 &, {Interval[{-2, -1}, {1, 2}]}]}, {IntervalMemberQ[First[r], 1], IntervalWidth[First[r]] < 2^-19, AnyTrue[Last[r], IntervalMemberQ[First[#], -1] &], AnyTrue[Last[r], IntervalMemberQ[First[#], 1] &]}], {True, True, True, True}, TestID -> "minimize-gap"]
VerificationTest[RigorousMinimize[#^2 - 2 &, #^2 - 2 &, {Interval[{3, 3}]}], {Interval[{7, 7}], {{Interval[{3, 3}]}}}, TestID -> "minimize-point"]
VerificationTest[With[{r = RigorousMinimize[#1^2 + (#2 - 1/3)^2 + #3^2 &, #1^2 + (#2 - 1/3)^2 + #3^2 &, {Interval[{-1, 3}], Interval[{-1, 3}], Interval[{-1, 2}]}, RangeTolerance -> 1/10]}, MatchQ[Last[r], {{_Interval, _Interval, _Interval} ..}] && IntervalMemberQ[First[r], 0]], True, TestID -> "minimize-3d"]

(* zeros *)
VerificationTest[SimpleSolve[#^2 - 2 &, #^2 - 2 &, {Interval[{0, 2}]}, 1/10], {{Interval[{11/8, 23/16}]}}, TestID -> "simplesolve"]
VerificationTest[With[{r = SimpleSolve[#1^2 + #2^2 - 1 &, #1^2 + #2^2 - 1 &, {Interval[{0, 2}], Interval[{0, 2}]}, 1/4, SplittingMethod -> #]}, r =!= {} && AllTrue[r, Max[IntervalWidth[#]] <= 1/4 &] && AnyTrue[r, IntervalMemberQ[#[[1]], 3/5] && IntervalMemberQ[#[[2]], 4/5] &]] & /@ {"Every Dimension", "Fattest Dimension", "Random Dimension", "Each Dimension"}, {True, True, True, True}, TestID -> "simplesolve-2d", TimeConstraint -> 20]
VerificationTest[With[{r = NewtonsMethod[Cos, -Sin[#] &, Interval[{-2, -1}]]}, IntervalMemberQ[r, -Pi/2] && IntervalWidth[r] < 10^-6], True, TestID -> "newton-negative", TimeConstraint -> 10]
VerificationTest[With[{r = NewtonsMethod[#^2 - 2 &, 2 # &, #]}, IntervalMemberQ[r, #2] && Max[Map[Last[#] - First[#] &, List @@ r]] < 10^-6] & @@@ {{Interval[{-2, -1}], -Sqrt[2]}, {Interval[{1, 2}], Sqrt[2]}, {Interval[{0, Infinity}], Sqrt[2]}, {RealInterval, Sqrt[2]}, {RealInterval, -Sqrt[2]}}, {True, True, True, True, True}, TestID -> "newton-sqrt2", TimeConstraint -> 20]
VerificationTest[With[{r = NewtonsMethod[#^3 - # &, 3 #^2 - 1 &, Interval[{-2, 2}]]}, Map[IntervalMemberQ[r, #] &, {-1, 0, 1}]], {True, True, True}, TestID -> "newton-zero-at-midpoint", TimeConstraint -> 20]
VerificationTest[NewtonsMethod[#^2 - 2 &, 2 # &, Interval[{3, 4}]], Interval[], TestID -> "newton-none"]

(* integration and plots *)
VerificationTest[With[{r = IntervalIntegrate[#^2 &, #1, ErrorBound -> 1/100]}, IntervalMemberQ[r, #2] && IntervalWidth[r] < 2/100] & @@@ {{Interval[{0, 1}], 1/3}, {Interval[{0, 1}, {2, 3}], 20/3}}, {True, True}, TestID -> "integrate", TimeConstraint -> 20]
VerificationTest[Union[Map[Head, Rest[First[RigorousPlot[1/(# - 1/3) &, Interval[{-1, 2}], Interval[{-1000, 1000}]]]]]], {Rectangle}, TestID -> "plot-rectangles"]
VerificationTest[With[{g = First[IntervalGraphics[{{Interval[{0, 1}], Interval[{0, 1}]}, {Interval[{2, 2 + 1/1000}], Interval[{2, 2 + 1/1000}]}, {Interval[{3, 3}], Interval[{0, 1}]}}, {Interval[{0, 4}], Interval[{0, 4}]}, Red]]}, {Cases[g[[1]], _Point | _Rectangle | Red], Cases[g[[2]], _Point | _Rectangle | Red]}],
 {{Red, Point[{4001/2000, 4001/2000}], Point[{3, 1/2}]}, {Rectangle[{0, 0}, {1, 1}]}}, TestID -> "graphics-small-boxes"]
VerificationTest[{MonotoneEnclosure[x^2, x, Interval[{2, 2}]], PiecewiseMonotoneEnclosure[x^2, x, {0}, Interval[{2, 2}]]}, {4, 4}, TestID -> "enclosure-at-point"]

(* Zeta and Zeta' act on each part *)
VerificationTest[Zeta[Interval[{2, 4}, {10, 11}]], Interval[{Zeta[11], Zeta[10]}, {Zeta[4], Zeta[2]}], TestID -> "zeta-parts"]
VerificationTest[Zeta'[Interval[{2, 4}, {10, 11}]], Interval[{Zeta'[2], Zeta'[4]}, {Zeta'[10], Zeta'[11]}], TestID -> "zeta-prime-parts"]
VerificationTest[{Zeta[Interval[{1, 2}, {3, Infinity}]], Zeta'[Interval[{1, 2}, {3, Infinity}]]}, {Interval[{1, Zeta[3]}, {Zeta[2], Infinity}], Interval[{-Infinity, Zeta'[2]}, {Zeta'[3], 0}]}, TestID -> "zeta-infinite-ends"]
VerificationTest[{Zeta[Interval[]], Zeta'[Interval[]], Zeta[Interval[{0, 2}]], Zeta'[Interval[{0, 1/2}, {2, 3}]], Zeta[Interval[{1, 1}]]}, {Interval[], Interval[], RealInterval, RealInterval, RealInterval}, TestID -> "zeta-below-1"]
VerificationTest[With[{g = Interval[{3/2, 2}, {3, 5}]}, AllTrue[Join[Range[3/2, 2, 1/10], Range[3, 5, 1/4]], IntervalMemberQ[Zeta[g], Zeta[#]] && IntervalMemberQ[Zeta'[g], Zeta'[#]] &]], True, TestID -> "zeta-samples"]
VerificationTest[Zeta[{Interval[{0, 1/2}], Interval[{-5/2, -1}], Interval[{0, 1}], Interval[{-2, 0}, {2, 3}]}[[#]]] & /@ Range[4], {Interval[{Zeta[1/2], -1/2}], Interval[{-1/12, Zeta[-5/2]}], Interval[{-Infinity, -1/2}], Interval[{-1/2, 0}, {Zeta[3], Zeta[2]}]}, TestID -> "zeta-left-of-1"]
VerificationTest[{Zeta[Interval[{-3, 0}]], Zeta[Interval[{0, 2}]], Zeta'[Interval[{0, 1/2}]]}, {RealInterval, RealInterval, RealInterval}, TestID -> "zeta-no-rule"]
VerificationTest[With[{g = Interval[{-5/2, 9/10}]}, AllTrue[Range[-5/2, 9/10, 1/10], IntervalMemberQ[Zeta[g], Zeta[#]] &]], True, TestID -> "zeta-left-samples"]
