(* ::Package:: *)

(* ::Title:: *)
(*IntervalTools*)


(* ::Subtitle:: *)
(*Tools for better using the Mathematica's Interval object.*)


(* Requires Mathematica 12.1 or later, for CreateDataStructure. *)

BeginPackage["IntervalTools`"];


(* ::Subtitle:: *)
(*Usage Messages*)


RealInterval::usage = "RealInterval is the interval Interval[{-Infinity, Infinity}].";

IntervalBox::usage = "IntervalBox[int1, int2, ..., intd] represents a d-dimensional box: the set of points {x1, x2, ..., xd} with each xi in inti. A function f of d variables is applied to a box with f @@ box, and box[[i]] gives inti.";

IntervalHull::usage = "IntervalHull[int1, int2, ...] gives the smallest single interval containing every inti.
IntervalHull[box1, box2, ...] gives the smallest IntervalBox, with a single interval for each side, containing every boxi.";

IntervalSimplify::usage = "IntervalSimplify[{box1, box2, ...}] gives a list of IntervalBox objects, typically shorter, with the same union. In dimension 1 overlapping and adjacent intervals are merged; in dimension 2 only boxes with the same first interval are merged; in higher dimensions only duplicates are removed.";

IntervalWidth::usage = "IntervalWidth[int] gives Max[int] - Min[int]. Gaps in a multi-part interval are ignored, and IntervalWidth[Interval[]] is -Infinity.
IntervalWidth[box] gives the list of the widths of the sides of an IntervalBox. Listable.";

IntervalRadius::usage = "IntervalRadius[int] gives half of IntervalWidth[int].
IntervalRadius[box] gives the list of the radii of the sides of an IntervalBox. Listable.";

IntervalMidpoint::usage = "IntervalMidpoint[int] gives (Min[int] + Max[int])/2. The result is Indeterminate for Interval[] and RealInterval, is infinite if only one end of int is infinite, and may lie in a gap of a multi-part interval.
IntervalMidpoint[box] gives the center of an IntervalBox, a list of the midpoints of its sides. Listable.";

Magnitude::usage = "Magnitude[int] gives the largest absolute value of a point of int, i.e. the least x >= 0 with int contained in Interval[{-x, x}]. Magnitude[Interval[]] is 0.
Magnitude[box] gives the list of the magnitudes of the sides of an IntervalBox. Listable.";

Mignitude::usage = "Mignitude[int] gives the smallest absolute value of a point of int; it is 0 exactly when int contains 0.
Mignitude[box] gives the list of the mignitudes of the sides of an IntervalBox. Listable.";

IntervalCorner::usage = "IntervalCorner[int] gives the point of int closest to 0.
IntervalCorner[box] gives the point of an IntervalBox closest to the origin, the \"corner\" of Gavriliu's thesis. Listable.";

IntervalEqual::usage = "IntervalEqual[int1, int2, ...] gives True if all of the inti have the same Min and the same Max, and False otherwise. Gaps are ignored, so Interval[{0, 1}, {2, 3}] and Interval[{0, 3}] count as equal.
IntervalEqual[box1, box2, ...] gives True if the boxi have the same dimension and their corresponding sides are equal in this sense.";

SimplistInteriorPoint::usage = "SimplistInteriorPoint[int] gives a point strictly between Min[int] and Max[int]: 0 if possible, and otherwise a dyadic rational with small denominator. It gives Undefined if int has no interior, and ignores gaps in a multi-part interval.
SimplistInteriorPoint[box] gives a point of R^d, the list of the simplest interior points of the sides of an IntervalBox. Listable.";

NRange::usage = "NRange[expr, {x1, x2, ...}, IntervalBox[int1, int2, ...]] gives a numerical estimate {min, max} of the range of expr for xi in inti, using NMinimize and NMaximize. The result is not rigorous.";

MonotoneEnclosure::usage = "MonotoneEnclosure[expr, x, int] gives the range of expr for x in int, assuming without checking that expr is continuous and monotone in x on the interior of each part of int. One-sided limits are used at the ends, so expr need not be defined there. If int is Interval[{a, a}], the result is the value of expr at a, not an Interval, or Interval[] if expr is not defined there.";

PiecewiseMonotoneEnclosure::usage = "PiecewiseMonotoneEnclosure[expr, x, {c1, c2, ...}, int] gives the range of expr for x in int, assuming without checking that expr is continuous and monotone between consecutive ci. One-sided limits are used at the ends of int and at the ci, so expr can have a pole or a jump at a ci. If int is Interval[{a, a}], the result is the value of expr at a, not an Interval, or Interval[] if expr is not defined there.";

SplitInterval::usage = "SplitInterval[int] splits int at SimplistInteriorPoint[int], giving a list of two intervals. An int with no interior is not split.
SplitInterval[box] splits an IntervalBox, giving a list of boxes whose union is the original box.
The option Method can be \"Every Dimension\" (default; 2^d boxes), \"Fattest Dimension\" (2 boxes, split along a widest side), \"Random Dimension\" (2 boxes), or \"Each Dimension\" (2d overlapping boxes, one pair for each side).";

RationalFunctionQ::usage = "RationalFunctionQ[expr, {x1, x2, ...}] gives True if expr is, as written, a rational function of the xi, and False otherwise. No simplification is attempted, so False means only that the form is not obviously rational.";

IntervalGraphics::usage = "IntervalGraphics[int] gives a Graphics object showing int on the horizontal axis.
IntervalGraphics[{box1, box2, ...}, IntervalBox[xint, yint]] gives a Graphics object showing the two-dimensional boxes, clipped to the bounded viewing window IntervalBox[xint, yint]. Boxes with area less than 2^-16 of the window are drawn as points.
IntervalGraphics[boxes, window, directives] applies graphics directives to those points.";

RigorousPlot::usage = "RigorousPlot[intF, dom, rng, opts] plots rectangles that cover the part of the graph of f with x in dom and f(x) in rng, where intF is an interval enclosure of f and dom and rng are bounded intervals. The opts are passed to Show.";

RationalizeInterval::usage = "RationalizeInterval[int] gives an interval with rational endpoints that contains int, exceeding it by less than 2^-50 at each end.
RationalizeInterval[int, eps] allows an excess of less than eps at each end. Each part of a multi-part interval is treated separately.";

ProveNonNegative::usage = "ProveNonNegative[f, intF, box] attempts to prove f >= 0 on an IntervalBox, where intF is an interval enclosure of f. It gives {fail, undecided, proved}.
fail is {} or {point, value}, one point where f is negative; the search stops when one is found. undecided and proved are lists of boxes. When fail and undecided are both {}, f >= 0 is proved at every point of the box where f is defined. Points where f is not defined are ignored.
Options: MaxDepth (default 10), the number of times to subdivide; SplittingMethod (default \"Every Dimension\"), as for Method in SplitInterval; Certificate (default True), where False keeps only the last undecided and the last proved box.";

IntervalIntegrate::usage = "IntervalIntegrate[intF, int] gives an interval containing the integral of f over the bounded interval int, where intF is an interval enclosure of f. f must be defined almost everywhere on int.
Options: ErrorBound (default 10^-4), the target width of the result; DomainBound (default 10^-5), the fraction of the width of int below which pieces are not subdivided further. The result can be wider than ErrorBound if DomainBound is reached first.";

SimpleSolve::usage = "SimpleSolve[f, intF, box, eps] gives a list of boxes, each of width at most eps in every dimension, whose union contains every zero of f in the given IntervalBox, where intF is an interval enclosure of f. Only intF is used; f itself is never evaluated. A box in the list need not contain a zero. The option SplittingMethod (default \"Fattest Dimension\") is as for Method in SplitInterval.";

NewtonsMethod::usage = "NewtonsMethod[f, intDf, int] gives an interval, possibly with several parts, that contains every zero of f in the interval int. Here f is a function of one variable and intDf is an interval enclosure of its derivative f', not of f. f must be continuous on each part of int and differentiable in its interior. The result Interval[] proves that f has no zero in int; a nonempty result does not prove that one exists.
Options: AccuracyGoal and PrecisionGoal (default 8), which set the target width; MaxRecursion (default 10).";

RigorousMinimize::usage = "RigorousMinimize[f, intF, box] gives {val, boxes}, where val is an interval containing the global minimum of f on the given IntervalBox and the union of boxes contains every point where it is attained. Here intF is an interval enclosure of f. Points where f is not defined are ignored, and the result is {Interval[], {}} if intF shows that f is not defined anywhere on the box.
Options: RangeTolerance and DomainTolerance (default 2^-20), where a box is not subdivided once its range or its largest side is smaller than the tolerance; SplittingMethod (default \"Fattest Dimension\"), as for Method in SplitInterval; DetailedOutput (default True), where False replaces the list of boxes by a single box containing them all, whose sides are Interval[] if there are none.";

RigorousMaximize::usage = "RigorousMaximize[f, intF, box] gives {val, boxes}, where val is an interval containing the global maximum of f on the given IntervalBox and the union of boxes contains every point where it is attained. Here intF is an interval enclosure of f. The options are those of RigorousMinimize.";

SplittingMethod::usage = "SplittingMethod is an option for ProveNonNegative, SimpleSolve, RigorousMinimize and RigorousMaximize that specifies how boxes are subdivided. Its values are those of the Method option of SplitInterval.";
MaxDepth::usage = "MaxDepth is an option for ProveNonNegative that specifies how many times a box can be subdivided.";
Certificate::usage = "Certificate is an option for ProveNonNegative that specifies whether to return all of the undecided and proved boxes (True) or only the last of each kind (False). Boxes that were subdivided are not returned.";
ErrorBound::usage = "ErrorBound is an option for IntervalIntegrate that specifies the target width of the result.";
DomainBound::usage = "DomainBound is an option for IntervalIntegrate that specifies the fraction of the width of the domain below which pieces are not subdivided.";
DomainTolerance::usage = "DomainTolerance is an option for RigorousMinimize and RigorousMaximize that specifies the side length below which a box is not subdivided.";
RangeTolerance::usage = "RangeTolerance is an option for RigorousMinimize and RigorousMaximize that specifies the width of the enclosed range below which a box is not subdivided.";
DetailedOutput::usage = "DetailedOutput is an option for RigorousMinimize and RigorousMaximize that specifies whether to return a list of boxes (True) or one box containing them all (False).";


(* ::Subtitle::Closed:: *)
(*Begin Private*)


Begin["`Private`"]


(* ::Subtitle::Closed:: *)
(*Additional Primitive Interval Enclosures*)


(* ::Text:: *)
(*These extensions assume infinite precision!*)


(* ::Text:: *)
(*For a function f with real domain A, f[I] is the set of all limits, in [-Infinity,Infinity], of f(x_n) with every x_n in the intersection of A and I. Points of I outside A are ignored, and f[I] is Interval[] if I does not meet A.*)


(* ::Subsection:: *)
(*Functions that are not real everywhere*)


(* Mathematica already works this way at poles, as in 1/Interval[{0,3}], but leaves expressions
   like Log[Interval[{-1,1}]] unevaluated. dom is the closure of the domain, and excluded lists the
   endpoints of dom that are not in the domain. *)

MissedPart[{a_, b_}, excluded_] :=
    a == b && AnyTrue[excluded, a == #&];

LeavesDomain[g_Interval, dom_Interval, excluded_List] :=
    TrueQ[Min[g] <= Max[g]] && (Not[IntervalMemberQ[dom, g]] || AnyTrue[List @@ g, MissedPart[#, excluded
        ]&]);

ToDomain[g_Interval, dom_Interval, excluded_List] :=
    Interval @@ Select[List @@ IntervalIntersection[g, dom], Not[MissedPart[#, excluded]]&];

RestrictToDomain[f_, dom_, excluded_] :=
    (Interval /: f[g_Interval] := f[ToDomain[g, dom, excluded]] /; LeavesDomain[g, dom, excluded]);


(* ArcCoth, ArcSec, ArcCsc and ArcSech reduce to these *)

Unprotect[Interval];

RestrictToDomain[Log, Interval[{0, Infinity}], {0}];

RestrictToDomain[ArcSin, Interval[{-1, 1}], {}];

RestrictToDomain[ArcCos, Interval[{-1, 1}], {}];

RestrictToDomain[ArcTanh, Interval[{-1, 1}], {-1, 1}];

RestrictToDomain[ArcCosh, Interval[{1, Infinity}], {}];

Interval /: Power[g_Interval, p_Rational] :=
    With[{
        excluded =
            If[p < 0,
                {0}
                ,
                {}
            ]
    },
        Power[ToDomain[g, Interval[{0, Infinity}], excluded], p] /; LeavesDomain[g, Interval[{0, Infinity
            }], excluded]
    ];

Interval /: Power[g_Interval, p_Integer?Negative] :=
    Power[ToDomain[g, Interval[{-Infinity, Infinity}], {0}], p] /; LeavesDomain[g, Interval[{-Infinity,
         Infinity}], {0}];

Protect[Interval];


(* ::Subsubsection:: *)
(*Zeta*)


(* ::Text:: *)
(*Zeta is decreasing on [-5/2,1) and on (1,Infinity]. Zeta' is increasing on (1,Infinity]. Neither is defined at 1. Where no rule is proved, the result is RealInterval.*)


(* Proof that Zeta'<0 on [-5/2,1).
   Let xi(s) = (s-1) Pi^(-s/2) Gamma(1+s/2) Zeta(s) and X = xi'/xi. Then
     (1)  Zeta'/Zeta(s) = 1/(1-s) + Log[Pi]/2 - psi(1+s/2)/2 + X(s),   psi = PolyGamma[0,.].
   Since xi(s) = xi(1-s), X(1-s) = -X(s) and X(1/2) = 0. By the Hadamard product, with zeros
   rho = beta + I gamma, X'(s) = Sum (gamma^2-(s-beta)^2)/Abs[s-rho]^4, which is positive on
   [-5/2,1) because Abs[gamma] > 14 and 0 < beta < 1. So X is increasing there.
   1/2 <= s < 1:  X >= 0, 1/(1-s) >= 2, psi(1+s/2) <= psi(3/2) < 0.037, so Zeta'/Zeta > 0.
   -2 < s <= 1/2: X >= X(-2) = -X(3) > -0.115, 1/(1-s) > 1/3, psi(1+s/2) <= psi(5/4) < -0.227,
                  so Zeta'/Zeta > 0.9.
   In both cases Zeta < 0, so Zeta' < 0.
   s = -2:        Zeta'(-2) = -Zeta(3)/(4 Pi^2) < 0.
   -5/2 <= s < -2: X < 0, 1/(1-s) < 1/3, psi(1+s/2) >= psi(-1/4) > 2.914, so Zeta'/Zeta < -0.5.
                  Here Zeta > 0, so Zeta' < 0.
   No rule is given for Zeta' below 1: that would need Zeta'' < 0, which is not proved here. *)

(* each gives a list of pairs *)

ZetaPart[{a_, b_}] :=
    Which[
        a == 1 == b,
            {}
        ,
        a >= 1,
            {
                {
                    If[b == Infinity,
                        1
                        ,
                        Zeta[b]
                    ]
                    ,
                    If[a == 1,
                        Infinity
                        ,
                        Zeta[a]
                    ]
                }
            }
        ,
        a < -5/2,
            {{-Infinity, Infinity}}
        ,
        b <= 1,
            {
                {
                    If[b == 1,
                        -Infinity
                        ,
                        Zeta[b]
                    ]
                    ,
                    Zeta[a]
                }
            }
        ,
        True,
            Join[ZetaPart[{a, 1}], ZetaPart[{1, b}]]
    ];

ZetaPrimePart[{a_, b_}] :=
    Which[
        a == 1 == b,
            {}
        ,
        a >= 1,
            {
                {
                    If[a == 1,
                        -Infinity
                        ,
                        Zeta'[a]
                    ]
                    ,
                    If[b == Infinity,
                        0
                        ,
                        Zeta'[b]
                    ]
                }
            }
        ,
        True,
            {{-Infinity, Infinity}}
    ];


Unprotect[Interval];

Interval /: Zeta[Interval[]] = Interval[];

Interval /: Zeta[g_Interval] :=
    Interval @@ Join @@ Map[ZetaPart, List @@ g] /; TrueQ[Min[g] <= Max[g]];

Interval /: Zeta'[Interval[]] = Interval[];

Interval /: Zeta'[g_Interval] :=
    Interval @@ Join @@ Map[ZetaPrimePart, List @@ g] /; TrueQ[Min[g] <= Max[g]];

Protect[Interval];


(* ::Subsection:: *)
(*CubeRoot*)


Unprotect[Interval];

Interval /: CubeRoot[g_Interval] :=
    Map[CubeRoot, g];

Protect[Interval];


(* ::Subsection:: *)
(*Surd*)


Unprotect[Interval];

Interval /: Surd[g_Interval, 0] :=
    Interval[]; (* undefined everywhere *)

Interval /: Surd[g_Interval, n_Integer?Negative] :=
    1 / Surd[g, -n];

Interval /: Surd[g_Interval, n_Integer?EvenQ] :=
    Surd[ToDomain[g, Interval[{0, Infinity}], {}], n] /; LeavesDomain[g, Interval[{0, Infinity}], {}];

Interval /: Surd[g_Interval, n_Integer] :=
    Map[Surd[#, n]&, g];

Protect[Interval];


(* ::Subtitle:: *)
(*Actual Code*)


(* ::Section::Closed:: *)
(*Interval Operations*)


(*
RealInterval is the interval Interval[{-Infinity, Infinity}].
*)

RealInterval = Interval[{-Infinity, Infinity}];


(*
IntervalBox[int1, int2, ..., intd] represents a d-dimensional box: the set of points {x1, x2, ..., xd} with each xi in inti. A function f of d variables is applied to a box with f @@ box, and box[[i]] gives inti.
*)

(* IntervalBox has no rules of its own, so it is as fast as a list. The functions that search a
   box check their argument once, with BoxQ. *)

BoxQ[IntervalBox[__Interval]] = True;

BoxQ[_] = False;

NotABox[f_, arg_] :=
    (Message[f::box, arg]; False);

Scan[(MessageName[#, "box"] = "`1` is not a box. A d-dimensional box is IntervalBox[int1, ..., intd], where each inti is an Interval.")&,
     {ProveNonNegative, SimpleSolve, RigorousMinimize, RigorousMaximize, NRange,
     IntervalGraphics}];


(*
IntervalHull[int1, int2, ...] gives the smallest single interval containing every inti.
IntervalHull[box1, box2, ...] gives the smallest IntervalBox, with a single interval for each side, containing every boxi.
*)

IntervalHull[Interval[]..] = Interval[];

IntervalHull[g___Interval] :=
    Interval[{Min[Map[Min, {g}]], Max[Map[Max, {g}]]}];

IntervalHull[] = Interval[];

IntervalHull[g_Real] :=
    Interval[g];

IntervalHull[boxes__IntervalBox] :=
    IntervalBox @@ Map[Apply[IntervalHull], Transpose[Map[Apply[List], {boxes}]]];


(*
IntervalSimplify[{box1, box2, ...}] gives a list of IntervalBox objects, typically shorter, with the same union. In dimension 1 overlapping and adjacent intervals are merged; in dimension 2 only boxes with the same first interval are merged; in higher dimensions only duplicates are removed.
*)

IntervalSimplify[{}] = {};

IntervalSimplify[boxes : {__IntervalBox}] :=
    Module[{firsts},
        Switch[Length[First[boxes]],
            1,
                Map[IntervalBox[Interval[#]]&, List @@ IntervalUnion @@ Map[First, boxes]]
            ,
            2,
                firsts = Union[Map[First, boxes]];
                Table[IntervalBox[x, IntervalUnion @@ Map[Last, Select[boxes, First[#] === x&]]], {x,
                     firsts}]
            ,
            _,
                Union[boxes]
        ]
    ];


(*
IntervalWidth[int] gives Max[int] - Min[int]. Gaps in a multi-part interval are ignored, and IntervalWidth[Interval[]] is -Infinity.
IntervalWidth[box] gives the list of the widths of the sides of an IntervalBox. Listable.
*)

SetAttributes[IntervalWidth, Listable];

IntervalWidth[g_Interval] :=
    Max[g] - Min[g];

IntervalWidth[g_Real] = 0;

IntervalWidth[box_IntervalBox] :=
    Map[IntervalWidth, List @@ box];

(* IntervalWidth[Interval[]] is 0, Infinity, or undefined? *)


(*
IntervalRadius[int] gives half of IntervalWidth[int].
IntervalRadius[box] gives the list of the radii of the sides of an IntervalBox. Listable.
*)

SetAttributes[IntervalRadius, Listable];

IntervalRadius[g_Interval] :=
    (Max[g] - Min[g]) / 2;

IntervalRadius[g_Real] :=
    0;

IntervalRadius[box_IntervalBox] :=
    Map[IntervalRadius, List @@ box];


(*
Mignitude[int] gives the smallest absolute value of a point of int; it is 0 exactly when int contains 0.
Mignitude[box] gives the list of the mignitudes of the sides of an IntervalBox. Listable.
*)

SetAttributes[Mignitude, Listable];

Mignitude[g_Interval] :=
    If[IntervalMemberQ[g, 0],
        0
        ,
        Min[Abs[List @@ g]]
    ];

Mignitude[g_Real] :=
    Abs[g];

Mignitude[box_IntervalBox] :=
    Map[Mignitude, List @@ box];


(*
Magnitude[int] gives the largest absolute value of a point of int, i.e. the least x >= 0 with int contained in Interval[{-x, x}]. Magnitude[Interval[]] is 0.
Magnitude[box] gives the list of the magnitudes of the sides of an IntervalBox. Listable.
*)

SetAttributes[Magnitude, Listable];

Magnitude[Interval[]] = 0;

Magnitude[g_Interval] :=
    Max[Abs[Max[g]], Abs[Min[g]]];

Magnitude[g_Real] :=
    Abs[g];

Magnitude[box_IntervalBox] :=
    Map[Magnitude, List @@ box];


SetAttributes[IntervalSign, Listable];

IntervalSign[g_Interval] :=
    Which[
        Max[g] <= 0,
            -1
        ,
        Min[g] >= 0,
            1
        ,
        True,
            0
    ];


(*
IntervalMidpoint[int] gives (Min[int] + Max[int])/2. The result is Indeterminate for Interval[] and RealInterval, is infinite if only one end of int is infinite, and may lie in a gap of a multi-part interval.
IntervalMidpoint[box] gives the center of an IntervalBox, a list of the midpoints of its sides. Listable.
*)

SetAttributes[IntervalMidpoint, Listable];

IntervalMidpoint[g_Interval] :=
    (Max[g] + Min[g]) / 2;

IntervalMidpoint[box_IntervalBox] :=
    Map[IntervalMidpoint, List @@ box];


(*
IntervalCorner[int] gives the point of int closest to 0.
IntervalCorner[box] gives the point of an IntervalBox closest to the origin, the "corner" of Gavriliu's thesis. Listable.
*)

SetAttributes[IntervalCorner, Listable];

IntervalCorner[g_Interval] :=
    With[{m = Mignitude[g]},
        If[g === Interval[] || IntervalMemberQ[g, m],
            m
            ,
            -m
        ]
    ];

IntervalCorner[box_IntervalBox] :=
    Map[IntervalCorner, List @@ box];


(*
IntervalEqual[int1, int2, ...] gives True if all of the inti have the same Min and the same Max, and False otherwise. Gaps are ignored, so Interval[{0, 1}, {2, 3}] and Interval[{0, 3}] count as equal.
IntervalEqual[box1, box2, ...] gives True if the boxi have the same dimension and their corresponding sides are equal in this sense.
*)

IntervalEqual[g_Interval] :=
    True;

IntervalEqual[g_Interval, h_Interval] :=
    Min[g] == Min[h] && Max[g] == Max[h];

IntervalEqual[g_Interval, h_Interval, j__Interval] :=
    IntervalEqual[g, h] && IntervalEqual[h, j];

IntervalEqual[a_IntervalBox] :=
    True;

IntervalEqual[a_IntervalBox, b_IntervalBox] :=
    Length[a] == Length[b] && And @@ MapThread[IntervalEqual, {List @@ a, List @@ b}];

IntervalEqual[a_IntervalBox, b_IntervalBox, c__IntervalBox] :=
    IntervalEqual[a, b] && IntervalEqual[b, c];


(*
SimplistInteriorPoint[int] gives a point strictly between Min[int] and Max[int]: 0 if possible, and otherwise a dyadic rational with small denominator. It gives Undefined if int has no interior, and ignores gaps in a multi-part interval.
SimplistInteriorPoint[box] gives a point of R^d, the list of the simplest interior points of the sides of an IntervalBox. Listable.
*)

SetAttributes[SimplistInteriorPoint, Listable];

SimplistInteriorPoint[Interval[]] = Undefined;

SimplistInteriorPoint[g_Interval] :=
    Module[{birthday = 0, a, b, sp1, sp2},
        {a, b} = MinMax[g];
        Which[
            b == a,
                Undefined
            ,
            a < 0 < b,
                0
            ,
            a == -Infinity,
                If[b == 0,
                    -1
                    ,
                    -2 ^ Floor[Log[2, -b] + 1]
                ]
            ,
            b == Infinity,
                If[a == 0,
                    1
                    ,
                    2 ^ Floor[Log[2, a] + 1]
                ]
            ,
            True,
                While[
                    sp1 = Floor[a, 2 ^ -birthday] + 2 ^ -birthday;
                    sp2 = Ceiling[b, 2 ^ -birthday] - 2 ^ -birthday;
                    sp1 != sp2
                    ,
                    If[sp1 < sp2,
                        birthday--
                        ,
                        birthday++
                    ]
                ];
                sp1
        ]
    ];

SimplistInteriorPoint[box_IntervalBox] :=
    Map[SimplistInteriorPoint, List @@ box];


(* A point of g itself: SimplistInteriorPoint[g] can be Undefined, or fall in a gap of g. *)

SetAttributes[SamplePoint, Listable];

SamplePoint[g_Interval] :=
    Module[{sip, parts},
        If[Min[g] == Max[g],
            Return[Min[g], Module]
        ];
        sip = SimplistInteriorPoint[g];
        If[IntervalMemberQ[g, sip],
            Return[sip, Module]
        ];
        parts = Map[Interval, List @@ g];
        SamplePoint[First[parts[[Ordering[N[IntervalWidth[parts]], -1]]]]]
    ];

SamplePoint[box_IntervalBox] :=
    Map[SamplePoint, List @@ box];


(* An enclosure that is not a real interval (Indeterminate, for example) gives no information.
   Interval[] is information: the function is not defined at any point of the box. *)

RealEnclosure[v_Interval] :=
    If[FreeQ[v, Indeterminate | ComplexInfinity | Undefined],
        v
        ,
        RealInterval
    ];

RealEnclosure[v_] :=
    If[TrueQ[Element[v, Reals]],
        Interval[{v, v}]
        ,
        RealInterval
    ];


(* Is v, the value of a function at a point, a real number? If not, the point is outside the domain. *)

RealValueQ[v_] :=
    With[{n = Quiet[N[v]]},
        NumberQ[n] && Head[n] =!= Complex
    ];

(* A value of f, as a lower bound for its maximum. *)

LowerBoundValue[v_] :=
    If[RealValueQ[v],
        v
        ,
        -Infinity
    ];


(*
SplitInterval[int] splits int at SimplistInteriorPoint[int], giving a list of two intervals. An int with no interior is not split.
SplitInterval[box] splits an IntervalBox, giving a list of boxes whose union is the original box.
The option Method can be "Every Dimension" (default; 2^d boxes), "Fattest Dimension" (2 boxes, split along a widest side), "Random Dimension" (2 boxes), or "Each Dimension" (2d overlapping boxes, one pair for each side).
*)

SplitInterval[g_Interval] :=
    Module[{sip},
        If[Min[g] == Max[g],
            Return[{g}, Module]
        ];
        sip = SimplistInteriorPoint[g];
        If[Length[g] == 1,
            {Interval[{Min[g], sip}], Interval[{sip, Max[g]}]}
            ,
            (* keep the gaps of a multi-part interval *)
            {IntervalIntersection[g, Interval[{Min[g], sip}]], IntervalIntersection[g, Interval[{sip,
                 Max[g]}]]}
        ]
    ];

SplitInterval[box_IntervalBox] :=
    SplitInterval[box, Method -> "Every Dimension"];

SplitInterval[box_IntervalBox, Method -> "Every Dimension"] :=
    Map[Apply[IntervalBox], Tuples[Map[SplitInterval, List @@ box]]];

(* sides with no interior are never split *)

SplitSide[box_IntervalBox, where_Integer] :=
    Map[ReplacePart[box, where -> #]&, SplitInterval[box[[where]]]];

SplittableSides[box_IntervalBox] :=
    Select[Range[Length[box]], Min[box[[#]]] < Max[box[[#]]]&];

SplitInterval[box_IntervalBox, Method -> "Fattest Dimension"] :=
    Module[{lengths = IntervalWidth[box]},
        SplitSide[box, RandomChoice[Flatten[Position[lengths, Max[lengths], {1}]]]]
    ];

SplitInterval[box_IntervalBox, Method -> "Random Dimension"] :=
    With[{sides = SplittableSides[box]},
        If[sides === {},
            {box}
            ,
            SplitSide[box, RandomChoice[sides]]
        ]
    ];

SplitInterval[box_IntervalBox, Method -> "Each Dimension"] :=
    With[{sides = SplittableSides[box]},
        If[sides === {},
            {box}
            ,
            Flatten[Map[SplitSide[box, #]&, sides], 1]
        ]
    ];

(* For searches that stop at width tol. "Each Dimension" and "Random Dimension" could otherwise
   go on splitting sides that are already short enough, and never finish. *)

SplitForSearch[box_IntervalBox, "Each Dimension", tol_] :=
    Flatten[Map[SplitSide[box, #]&, Select[SplittableSides[box], IntervalWidth[box[[#]]] >= tol&]], 1
        ];

SplitForSearch[box_IntervalBox, "Random Dimension", tol_] :=
    With[{sides = Select[SplittableSides[box], IntervalWidth[box[[#]]] >= tol&]},
        If[sides === {},
            {box}
            ,
            SplitSide[box, RandomChoice[sides]]
        ]
    ];

SplitForSearch[box_IntervalBox, method_, tol_] :=
    SplitInterval[box, Method -> method];


(* ::Section::Closed:: *)
(*Helper Functions*)


(*
RationalFunctionQ[expr, {x1, x2, ...}] gives True if expr is, as written, a rational function of the xi, and False otherwise. No simplification is attempted, so False means only that the form is not obviously rational.
*)

RationalFunctionQ[expr_, vars_] :=
    Which[
        Max[Map[Count[expr, #, All]&, vars]] == 0,
            True
        ,
        Head[expr] === Plus || Head[expr] === Times,
            And[RationalFunctionQ[First[expr], vars], RationalFunctionQ[Rest[expr], vars]]
        ,
        Head[expr] === Symbol,
            True
        ,
        Head[expr] === Power,
            IntegerQ[Last[expr]] && RationalFunctionQ[First[expr], vars]
        ,
        True,
            False
    ];


(*
RationalizeInterval[int] gives an interval with rational endpoints that contains int, exceeding it by less than 2^-50 at each end.
RationalizeInterval[int, eps] allows an excess of less than eps at each end. Each part of a multi-part interval is treated separately.
*)

RationalizeInterval[g_Interval, prec_ : 2^-50] :=
    Module[{RoundDown, RoundUp},
        RoundDown[num : (Infinity | -Infinity)] := num;
        RoundDown[num_] :=
            Module[{a, q, p, alpha, r, beta},
                {p[-1], q[-1]} = {1, 0};
                {p[0], q[0]} = {Floor[num], 1};
                a[0] = p[0];
                alpha[0] = num - a[0];
                r = 0;
                While[
                    alpha[r] > 0 && (OddQ[r] || num - p[r] / q[r] >= prec)
                    ,
                    beta = 1 / alpha[r];
                    a[r + 1] = Floor[beta];
                    alpha[r + 1] = beta - a[r + 1];
                    {p[r + 1], q[r + 1]} = a[r + 1] {p[r], q[r]} + {p[r - 1], q[r - 1]};
                    r++
                ];
                Return[p[r] / q[r]]
            ];
        RoundUp[num : (Infinity | -Infinity)] := num;
        RoundUp[num_] :=
            Module[{a, q, p, alpha, r, beta},
                {p[-1], q[-1]} = {1, 0};
                {p[0], q[0]} = {Floor[num], 1};
                a[0] = p[0];
                alpha[0] = num - a[0];
                r = 0;
                While[
                    alpha[r] > 0 && (EvenQ[r] || p[r] / q[r] - num >= prec)
                    ,
                    beta = 1 / alpha[r];
                    a[r + 1] = Floor[beta];
                    alpha[r + 1] = beta - a[r + 1];
                    {p[r + 1], q[r + 1]} = a[r + 1] {p[r], q[r]} + {p[r - 1], q[r - 1]};
                    r++
                ];
                Return[p[r] / q[r]]
            ];
        Map[{RoundDown[Min[#]], RoundUp[Max[#]]}&, g]
    ]


(* ::Section::Closed:: *)
(*Graphics*)


(*picturing a 1-dimensional interval object*)

(*
IntervalGraphics[int] gives a Graphics object showing int on the horizontal axis.
IntervalGraphics[{box1, box2, ...}, IntervalBox[xint, yint]] gives a Graphics object showing the two-dimensional boxes, clipped to the bounded viewing window IntervalBox[xint, yint]. Boxes with area less than 2^-16 of the window are drawn as points.
IntervalGraphics[boxes, window, directives] applies graphics directives to those points.
*)

IntervalGraphics[g_Interval] :=
    If[IntervalWidth[g] == 0,
        Graphics[Point[{0, Min[g]}]]
        ,
        Graphics[Union[Map[{Line[{{Min[#], 0}, {Max[#], 0}}], Point[{Min[#], 0}], Point[{Max[#], 0}]}&,
             List @@ g]]]
    ];


(*picturing a list of 2-dimensional boxes*)

IntervalGraphics[L : {___IntervalBox}, domain_, opts___] :=
    Module[{intTOrect, rectangles, domainarea, smallrectangles, largerectangles},
        intTOrect[IntervalBox[A_Interval, B_Interval]] :=
            Module[{cutA, cutB},
                cutA = IntervalIntersection[A, domain[[1]]];
                cutB = IntervalIntersection[B, domain[[2]]];
                Flatten[Table[Rectangle[{Min[cutA[[i]]], Min[cutB[[j]]]}, {Max[cutA[[i]]], Max[cutB[[
                    j]]]}], {i, Length[cutA]}, {j, Length[cutB]}]]
            ];
        rectangles = Flatten[Map[intTOrect, L]];
        domainarea = IntervalWidth[domain[[1]]] * IntervalWidth[domain[[2]]];
        smallrectangles = Select[rectangles, Times @@ (#[[2]] - #[[1]]) < domainarea / 2^16&];
        largerectangles = Complement[rectangles, smallrectangles];
        smallrectangles = smallrectangles /. Rectangle[{a_, b_}, {c_, d_}] :> Point[({a, b} + {c, d})
             / 2];
        (* separate lists, so that opts affect only the points *)
        Graphics[{Join[{Gray, opts}, smallrectangles], Join[{LightGray, EdgeForm[Directive[Thin, Dashed,
             Blue]]}, largerectangles]}]
    ] /; BoxQ[domain] || NotABox[IntervalGraphics, domain];


(*
RigorousPlot[intF, dom, rng, opts] plots rectangles that cover the part of the graph of f with x in dom and f(x) in rng, where intF is an interval enclosure of f and dom and rng are bounded intervals. The opts are passed to Show.
*)

RigorousPlot[gapF_, domain_Interval, range_Interval, opts___] :=
    Module[{rectangles, dw, dh, working, quality, out},
        dw = IntervalWidth[domain] / 256;
        dh = IntervalWidth[range] / 256;
        working = CreateDataStructure["Stack"];
        working["Push", domain];
        quality = CreateDataStructure["Stack"];
        While[
            Not[working["EmptyQ"]]
            ,
            Do[
                out = IntervalIntersection[RealEnclosure[gapF[in]], range];
                Which[
                    out === Interval[],
                        Null
                    , (* outside the range *)IntervalWidth[in] <= dw || IntervalWidth[out] <= dh,
                        quality["Push", {in, out}]
                    ,
                    True,
                        working["Push", in]
                ]
                ,
                {in, SplitInterval[working["Pop"]]}
            ]
        ];
        (* one rectangle for each part of each enclosure *)
        rectangles = Flatten[Map[Table[Rectangle[{x[[1]], y[[1]]}, N[{x[[2]], y[[2]]}]], {x, List @@
            First[#]}, {y, List @@ Last[#]}]&, quality["Elements"]]];
        Show[Graphics[Join[{Black}, rectangles]], opts]
    ]


(* ::Section::Closed:: *)
(*Odds and Ends for enclosures*)


(*
NRange[expr, {x1, x2, ...}, IntervalBox[int1, int2, ...]] gives a numerical estimate {min, max} of the range of expr for xi in inti, using NMinimize and NMaximize. The result is not rigorous.
*)

NRange[expr_, vars_List, box_] :=
    Module[{logicaldomain},
        logicaldomain = Table[Min[box[[i]]] <= vars[[i]] <= Max[box[[i]]], {i, Length[vars]}];
        {First[NMinimize[{expr, logicaldomain}, vars]], First[NMaximize[{expr, logicaldomain}, vars]]
            }
    ] /; BoxQ[box] || NotABox[NRange, box];


(* the value at a point, or Interval[] if it is not defined there *)

PointEnclosure[expr_, var_, a_] :=
    With[{v = Quiet[expr /. var -> a]},
        If[FreeQ[v, DirectedInfinity | Indeterminate | Undefined] && Element[v, Reals] =!= False,
            v
            ,
            Interval[]
        ]
    ];

MonotonePart[expr_, var_, {a_, b_}] :=
    Interval[{Limit[expr, var -> a, Direction -> "FromAbove"], Limit[expr, var -> b, Direction -> "FromBelow"
        ]}];

(* If int is a single point, the result is the value there. *)

(*
MonotoneEnclosure[expr, x, int] gives the range of expr for x in int, assuming without checking that expr is continuous and monotone in x on the interior of each part of int. One-sided limits are used at the ends, so expr need not be defined there. If int is Interval[{a, a}], the result is the value of expr at a, not an Interval, or Interval[] if expr is not defined there.
*)

MonotoneEnclosure[expr_, var_, int_Interval] :=
    PiecewiseMonotoneEnclosure[expr, var, {}, int];


(*
PiecewiseMonotoneEnclosure[expr, x, {c1, c2, ...}, int] gives the range of expr for x in int, assuming without checking that expr is continuous and monotone between consecutive ci. One-sided limits are used at the ends of int and at the ci, so expr can have a pole or a jump at a ci. If int is Interval[{a, a}], the result is the value of expr at a, not an Interval, or Interval[] if expr is not defined there.
*)

PiecewiseMonotoneEnclosure[expr_, var_, criticalvalues_List, int_Interval] :=
    Module[{AsInterval, OnPart},
        AsInterval[v_Interval] := v;
        AsInterval[v_] := Interval[{v, v}];
        OnPart[{a_, b_}] :=
            Module[{crits, ends},
                If[a == b,
                    Return[AsInterval[PointEnclosure[expr, var, a]], Module]
                ];
                crits = Select[criticalvalues, a <= # <= b&];
                ends = Sort[DeleteDuplicates[Join[{a, b}, crits], Equal], Less];
                (* one-sided limits on each piece, and the values at the exceptions themselves *)
                IntervalUnion @@ Join[Map[MonotonePart[expr, var, #]&, Partition[ends, 2, 1]], Map[AsInterval[
                    PointEnclosure[expr, var, #]]&, crits]]
            ];
        If[Length[int] == 1 && Min[int] == Max[int],
            PointEnclosure[expr, var, Min[int]]
            ,
            IntervalUnion @@ Map[OnPart, List @@ int]
        ]
    ];


(* ::Section::Closed:: *)
(*Solving Equations*)


(*
SimpleSolve[f, intF, box, eps] gives a list of boxes, each of width at most eps in every dimension, whose union contains every zero of f in the given IntervalBox, where intF is an interval enclosure of f. Only intF is used; f itself is never evaluated. A box in the list need not contain a zero. The option SplittingMethod (default "Fattest Dimension") is as for Method in SplitInterval.
*)

Options[SimpleSolve] = {SplittingMethod -> "Fattest Dimension"};

SimpleSolve[f_, gapF_, box_, domainepsilon_, OptionsPattern[]] :=
    Module[{x, working, finished, new, seen = <||>, method = OptionValue[SplittingMethod]},
        working = CreateDataStructure["Stack"];
        finished = CreateDataStructure["Queue"];
        working["Push", box];
        While[
            Not[working["EmptyQ"]]
            ,
            x = working["Pop"];
            If[IntervalMemberQ[RealEnclosure[gapF @@ x], 0],
                If[Max[IntervalWidth[x]] <= domainepsilon,
                    finished["Push", x]
                    ,
                    new = SplitForSearch[x, method, domainepsilon];
                    If[method === "Each Dimension", (* skip repeated boxes *)
                        new = Select[new, Not[KeyExistsQ[seen, #]]&];
                        Scan[(seen[#] = True)&, new]
                    ];
                    Scan[working["Push", #]&, new]
                ]
            ]
        ];
        Normal[finished]
    ] /; BoxQ[box] || NotABox[SimpleSolve, box];


(*
NewtonsMethod[f, intDf, int] gives an interval, possibly with several parts, that contains every zero of f in the interval int. Here f is a function of one variable and intDf is an interval enclosure of its derivative f', not of f. f must be continuous on each part of int and differentiable in its interior. The result Interval[] proves that f has no zero in int; a nonempty result does not prove that one exists.
Options: AccuracyGoal and PrecisionGoal (default 8), which set the target width; MaxRecursion (default 10).
*)

Options[NewtonsMethod] = {PrecisionGoal -> 8, AccuracyGoal -> 8, MaxRecursion -> 10};

NewtonsMethod[f_, df_, domain_Interval, OptionsPattern[]] :=
    Module[{epsilonbase, NewtonStep, Halves, WorkOnInterval},
        epsilonbase = 10 ^ -{OptionValue[AccuracyGoal], OptionValue[PrecisionGoal]};
        Halves[dom_] := Join @@ Map[Apply[List], SplitInterval[dom]];
        (* a list of pairs {a,b} that together contain all of the zeros in dom *)
        NewtonStep[dom_, epsilon_] :=
            Module[{m, fm, slope, new},
                m =
                    If[IntervalWidth[dom] === Infinity,
                        SamplePoint[dom]
                        ,
                        IntervalMidpoint[dom]
                    ];
                fm = f[m];
                (* a point where f is not defined, or a slope enclosure that is empty, says nothing *)

                If[Not[RealValueQ[fm]],
                    Return[Halves[dom], Module]
                ];
                slope = RealEnclosure[df[dom]] /. Interval[] -> RealInterval;
                (* 0/slope says nothing if slope contains 0 *)
                If[IntervalMemberQ[slope, 0] && PossibleZeroQ[fm],
                    Return[Halves[dom], Module]
                ];
                If[Min[slope] == 0 == Max[slope],
                    Return[{}, Module]
                ];(* a nonzero constant *)
                new = IntervalIntersection[dom, RealEnclosure[m - fm / slope]];
                new = RationalizeInterval[new, epsilon / 4];
                (* subdivide if the step made little progress *)
                If[Length[new] == 1 && IntervalWidth[new] >= 3/4 IntervalWidth[dom],
                    Halves[new]
                    ,
                    List @@ new
                ]
            ];
        WorkOnInterval[dom_, 0] := dom;
        WorkOnInterval[dom_, n_] := (*dom should be Interval[{a,b}]*)
            Module[{epsilon = epsilonbase . {1, Mignitude[dom]}},
                If[IntervalWidth[dom] < epsilon,
                    dom
                    ,
                    IntervalUnion @@ Map[WorkOnInterval[Interval[#], n - 1]&, NewtonStep[dom, epsilon
                        ]]
                ]
            ];
        IntervalUnion @@ Map[WorkOnInterval[Interval[#], OptionValue[MaxRecursion]]&, List @@ domain]

    ]


(* ::Section::Closed:: *)
(*Proving Inequalities*)


(*
ProveNonNegative[f, intF, box] attempts to prove f >= 0 on an IntervalBox, where intF is an interval enclosure of f. It gives {fail, undecided, proved}.
fail is {} or {point, value}, one point where f is negative; the search stops when one is found. undecided and proved are lists of boxes. When fail and undecided are both {}, f >= 0 is proved at every point of the box where f is defined. Points where f is not defined are ignored.
Options: MaxDepth (default 10), the number of times to subdivide; SplittingMethod (default "Every Dimension"), as for Method in SplitInterval; Certificate (default True), where False keeps only the last undecided and the last proved box.
*)

Options[ProveNonNegative] = {Certificate -> True, MaxDepth -> 10, SplittingMethod -> "Every Dimension"
    };

ProveNonNegative[F_, gapF_, box_, OptionsPattern[]] :=
    Module[
        {GoDeeper, stillworking = True, works = {}, unsettled = {}, fails = {}, seen = <||>}
        ,
        (* "Each Dimension" reaches the same box by several routes *)
        GoDeeper[depth_, sdm_] /; OptionValue[SplittingMethod] === "Each Dimension" && KeyExistsQ[seen,
             sdm] := Null;
        GoDeeper[depth_, sdm_] :=
            Module[{tb = RealEnclosure[gapF @@ sdm], middles, value},
                If[OptionValue[SplittingMethod] === "Each Dimension",
                    seen[sdm] = True
                ];
                If[TrueQ[Min[tb] >= 0],
                    works =
                        If[OptionValue[Certificate],
                            {works, sdm}
                            ,
                            sdm
                        ]
                    ,
                    middles = SamplePoint[sdm];
                    value = F @@ middles;
                    If[RealValueQ[value] && Negative[value],
                        fails = {middles, N[value, 50]};
                        stillworking = False
                    ];
                    If[stillworking,
                        If[depth == 0,
                            unsettled =
                                If[OptionValue[Certificate],
                                    {unsettled, sdm}
                                    ,
                                    sdm
                                ]
                            ,
                            Map[GoDeeper[depth - 1, #1]&, SplitInterval[sdm, Method -> OptionValue[SplittingMethod
                                ]]]
                        ]
                        ,
                        unsettled =
                            If[OptionValue[Certificate],
                                {unsettled, sdm}
                                ,
                                sdm
                            ]
                    ]
                ]
            ];
        GoDeeper[OptionValue[MaxDepth], box];
        {fails, Flatten[{unsettled}], Flatten[{works}]}
    ] /; BoxQ[box] || NotABox[ProveNonNegative, box];


(* ::Section::Closed:: *)
(*Integration*)


(*
IntervalIntegrate[intF, int] gives an interval containing the integral of f over the bounded interval int, where intF is an interval enclosure of f. f must be defined almost everywhere on int.
Options: ErrorBound (default 10^-4), the target width of the result; DomainBound (default 10^-5), the fraction of the width of int below which pieces are not subdivided further. The result can be wider than ErrorBound if DomainBound is reached first.
*)

Options[IntervalIntegrate] = {ErrorBound -> 10^-4, DomainBound -> 10^-5};

(* integrate over the parts of a multi-part interval, sharing out the error bound *)

IntervalIntegrate[gapF_, domain_Interval, opts : OptionsPattern[]] :=
    With[{parts = Map[Interval, List @@ domain], eb = OptionValue[ErrorBound]},
            Total[Map[IntervalIntegrate[gapF, #, ErrorBound -> eb * IntervalWidth[#] / Total[IntervalWidth[
                parts]], opts]&, Select[parts, IntervalWidth[#] > 0&]]]
        ] /; Length[domain] > 1 && Max[IntervalWidth[Map[Interval, List @@ domain]]] > 0;

IntervalIntegrate[gapF_, domain_Interval, OptionsPattern[]] :=
    Module[{internalIntegrate, domrat = OptionValue[DomainBound] * IntervalWidth[domain]},
        If[IntervalWidth[domain] == 0,
            Return[Interval[0]]
        ];
        internalIntegrate[dom_, eb_] :=
            Module[{length, ints, diameters, values, current, one, two},
                ints = SplitInterval[dom];
                diameters = Map[IntervalWidth, ints];
                values = Map[RealEnclosure[gapF[#]]&, ints];
                (* an empty enclosure means that f is not defined almost everywhere *)
                If[MemberQ[values, Interval[]],
                    Return[RealInterval, Module]
                ];
                values = values * diameters;
                current = Plus @@ values;
                length = IntervalWidth[dom];
                If[Or[length < domrat, IntervalWidth[current] < eb],
                    Return[current]
                ];
                one = N[internalIntegrate[ints[[1]], eb * diameters[[1]] / length], 30];
                two = N[internalIntegrate[ints[[2]], eb * diameters[[2]] / length], 30];
                Return[one + two]
            ];
        internalIntegrate[domain, OptionValue[ErrorBound]]
    ];


(* ::Section::Closed:: *)
(*Global Optimization*)


(*
RigorousMinimize[f, intF, box] gives {val, boxes}, where val is an interval containing the global minimum of f on the given IntervalBox and the union of boxes contains every point where it is attained. Here intF is an interval enclosure of f. Points where f is not defined are ignored, and the result is {Interval[], {}} if intF shows that f is not defined anywhere on the box.
Options: RangeTolerance and DomainTolerance (default 2^-20), where a box is not subdivided once its range or its largest side is smaller than the tolerance; SplittingMethod (default "Fattest Dimension"), as for Method in SplitInterval; DetailedOutput (default True), where False replaces the list of boxes by a single box containing them all, whose sides are Interval[] if there are none.
*)

Options[RigorousMinimize] = {DetailedOutput -> True, SplittingMethod -> "Fattest Dimension", DomainTolerance
     -> 2^-20, RangeTolerance -> 2^-20};

RigorousMinimize[F_, gapF_, box_, opts___] :=
    Module[{newF, newgapF, vals, domains},
        newF[x___] := -F[x];
        newgapF[x___] := -gapF[x];
        {vals, domains} = RigorousMaximize[newF, newgapF, box, opts];
        {-vals, domains}
    ] /; BoxQ[box] || NotABox[RigorousMinimize, box];

(*
RigorousMaximize[f, intF, box] gives {val, boxes}, where val is an interval containing the global maximum of f on the given IntervalBox and the union of boxes contains every point where it is attained. Here intF is an interval enclosure of f. The options are those of RigorousMinimize.
*)

Options[RigorousMaximize] = {DetailedOutput -> True, SplittingMethod -> "Fattest Dimension", DomainTolerance
     -> 2^-20, RangeTolerance -> 2^-20};

RigorousMaximize[F_, gapF_, box_, OptionsPattern[]] :=
    IntervalMaximize[F, gapF, box, OptionValue[DetailedOutput], OptionValue[SplittingMethod], OptionValue[
        DomainTolerance], OptionValue[RangeTolerance]] /; BoxQ[box] || NotABox[RigorousMaximize, box];

(* lowerbound and upperbound bound the maximum. The queues working, potential and successful hold
   the boxes left to split, the boxes small enough to stop at, and the boxes in the output. *)

IntervalMaximize[F_, gapF_, box_IntervalBox, DetailedOutput_, SplittingMethod_, DomainTolerance_, RangeTolerance_
    ] :=
    Module[
        {upperbound, lowerbound, working, potential, successful, rank, fmin, fmax, subdomains, dom, int,
             seen = <||>, where}
        ,
        (* Only values of F raise the lower bound. The minimum of an enclosure cannot, *)
        (* because F might not be defined anywhere in that box. *)
        lowerbound = LowerBoundValue[F @@ SamplePoint[box]];
        working = CreateDataStructure["PriorityQueue"];(* L *)
        int = RealEnclosure[gapF @@ box];
        working["Push", {Max[N[int, 2 - Log[10, RangeTolerance]]], int, box}];
        potential = CreateDataStructure["Queue"];(* C *)
        While[
            Not[working["EmptyQ"]]
            ,
            {rank, int, dom} = working["Pop"];
            If[int =!= Interval[] && Max[int] >= lowerbound,
                {fmin, fmax} = MinMax[int];
                lowerbound = Max[lowerbound, LowerBoundValue[F @@ SamplePoint[dom]]];
                If[fmax - fmin < RangeTolerance || Max[IntervalWidth[dom]] < DomainTolerance,
                    potential["Push", {fmax, dom}]
                    ,
                    subdomains = SplitForSearch[dom, SplittingMethod, DomainTolerance];
                    If[SplittingMethod === "Each Dimension",(* skip repeated boxes *)
                        subdomains = Select[subdomains, Not[KeyExistsQ[seen, #]]&];
                        Scan[(seen[#] = True)&, subdomains]
                    ];
                    subdomains = Map[{RealEnclosure[gapF @@ #], #}&, subdomains];
                    subdomains = Select[subdomains, First[#] =!= Interval[] && Max[First[#]] >= lowerbound&
                        ];
                    subdomains = Map[{N[Max[#1[[1]]]], #1[[1]], #1[[2]]}&, subdomains];
                    Scan[working["Push", #]&, subdomains]
                ]
            ]
        ];
        (* Work done, now prepare the output *)
        successful = CreateDataStructure["Queue"]; (* output *)
        upperbound = -\[Infinity];
        While[
            Not[potential["EmptyQ"]]
            ,
            {fmax, dom} = potential["Pop"];
            If[fmax >= lowerbound,
                upperbound = Max[upperbound, fmax];
                successful["Push", dom]
            ]
        ];
        where =
            If[DetailedOutput,
                IntervalSimplify[Normal[successful]]
                ,
                If[successful["EmptyQ"],
                    Map[Interval[]&, box]
                    ,
                    IntervalHull @@ Normal[successful]
                ]
            ];
        {
            If[successful["EmptyQ"],
                Interval[]
                ,
                Interval[{lowerbound, upperbound}]
            ]
            ,
            where
        }
    ];


(* ::Subtitle:: *)
(*End the package*)


End[]

EndPackage[]
