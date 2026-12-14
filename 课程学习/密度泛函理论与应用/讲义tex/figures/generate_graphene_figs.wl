(* ::Package:: *)
(* Exact crystallographic & reciprocal-space calculation and figure export in Mathematica *)
(* Upright (vertical C-C bond, pointy-top hexagon) real-space graphene orientation *)

outDir = "C:/Users/ZhuanZ/.gemini/antigravity/brain/ce49f6ba-6d25-43c1-8020-09aaf0fb25d3/scratch/mma_figs";
If[!DirectoryQ[outDir], CreateDirectory[outDir]];

(* 1. Exact real-space lattice of graphene (upright hexagons, vertical C-C bonds) *)
dcc = 1.42;
aLat = Sqrt[3] * dcc;
a1 = aLat * {1, 0};               (* 0 deg, horizontal right *)
a2 = aLat * {-1/2, Sqrt[3]/2};    (* 120 deg, angle(a1, a2) = 120 deg *)
rA = {0, 0};
rB = (1/3) a1 + (2/3) a2;         (* = {0, dcc}, strictly vertical C-C bond of length 1.42 A *)

Print["|a1| = ", N[Norm[a1]], ", |a2| = ", N[Norm[a2]], ", angle(a1,a2) = ", VectorAngle[a1, a2]/Degree];
Print["rB = ", Simplify[rB], ", |rB - rA| = ", N[Norm[rB - rA]]];

(* 2. Exact reciprocal lattice from B = 2 Pi (A^-1)^T so a_i . b_j = 2 Pi delta_ij *)
{b1, b2} = Transpose[2 Pi * Inverse[{a1, a2}]];
bLen = Norm[b1];
Print["b1 = ", N[b1], ", b2 = ", N[b2], ", angle(b1,b2) = ", FullSimplify[VectorAngle[b1, b2]/Degree]];
Print["Check A.B^T / (2 Pi) = ", Simplify[{a1, a2} . Transpose[{b1, b2}] / (2 Pi)]];

(* 3. Exact Wigner-Seitz First Brillouin Zone via VoronoiMesh of reciprocal lattice points *)
recPts = Flatten[Table[m1 b1 + m2 b2, {m1, -2, 2}, {m2, -2, 2}], 1];
vmesh = VoronoiMesh[N[recPts]];
polys = MeshPrimitives[vmesh, 2];
bzPoly = First@Select[polys, RegionMember[#, {0., 0.}] &];
bzVerts = SortBy[bzPoly[[1]], ArcTan[#[[1]], #[[2]]] &];
Print["Exact 1st BZ vertices (in units of b1, b2): ",
  Chop[N[(Inverse[Transpose[{b1, b2}]] . #) & /@ bzVerts], 10^-6]];

(* High-symmetry points *)
ptGamma = {0, 0};
ptM = (1/2) b1;
ptK = (1/3) b1 + (1/3) b2;
Print["|Gamma-M| / |b1| = ", N[Norm[ptM]/Norm[b1]], " (exact 1/2)"];

cnFont = "SimSun";
mathLbl[s_, sz_: 12] := Style[s, FontFamily -> "Times New Roman", FontSize -> sz];
cnLbl[s_, sz_: 11] := Style[s, FontFamily -> cnFont, FontSize -> sz];

(* --- Panel 1(a): Upright real-space honeycomb lattice + conventional cell + a1, a2 --- *)
latPairs = Flatten[Table[{m, n}, {m, -3, 3}, {n, -3, 3}], 1];
winQ[{x_, y_}] := (-3.0 <= x <= 3.8) && (-2.5 <= y <= 4.3);
ptsA = Select[(#[[1]] a1 + #[[2]] a2 + rA) & /@ latPairs, winQ];
ptsB = Select[(#[[1]] a1 + #[[2]] a2 + rB) & /@ latPairs, winQ];

(* Nearest-neighbor vectors from A to B (vertical bond + two +-120 deg bonds) *)
nnVecs = {{0, dcc}, {Sqrt[3] dcc/2, -dcc/2}, {-Sqrt[3] dcc/2, -dcc/2}};
bonds = Select[
  Flatten[Table[{pA, pA + d}, {pA, ptsA}, {d, nnVecs}], 1],
  (winQ[#[[1]]] && winQ[#[[2]]]) &
];

cellPoly = Polygon[{rA, a1, a1 + a2, a2}];
angArcA = Circle[{0, 0}, 0.56, {0 Degree, 120 Degree}];

(* Right-angle midpoint marker at M = b1/2 (b1 is at 30 deg, edge normal is 30 deg, edge tangent is 120 deg) *)
rightAngM = Module[{u = Normalize[b1], v = {-Normalize[b1][[2]], Normalize[b1][[1]]}, s = 0.14 bLen/2},
  Line[{ptM - s u, ptM - s u + s v, ptM + s v}]
];

gReal = Graphics[{
  (* Honeycomb bonds *)
  {GrayLevel[0.65], Thickness[0.005], Line /@ bonds},
  (* Shaded conventional cell *)
  {RGBColor[0.2, 0.45, 0.85, 0.16], cellPoly},
  {RGBColor[0.15, 0.35, 0.75], Thickness[0.005], Dashing[{0.02, 0.015}],
    Line[{a1, a1 + a2, a2}]},
  (* Highlight intra-cell vertical bond d_CC *)
  {Black, Thickness[0.008], Line[{rA, rB}]},
  Text[mathLbl[Subscript[Style["d", Italic], "CC"], 10], 0.5 (rA + rB) + {0.26, 0.22}],
  (* Angle arc 120 deg *)
  {RGBColor[0.15, 0.35, 0.75], Thickness[0.004], angArcA},
  Text[mathLbl["120\[Degree]", 9.5], 0.80 {Cos[36 Degree], Sin[36 Degree]}],
  (* Cell label *)
  Text[Style["惯用原胞", FontFamily -> cnFont, FontWeight -> Bold, FontSize -> 10.5,
    RGBColor[0.12, 0.3, 0.7]], 0.68 a1 + 0.56 a2],
  (* Lattice sites A (black) and B (white-filled) *)
  {Black, Disk[#, 0.11] & /@ ptsA},
  {EdgeForm[{Black, Thickness[0.005]}], White, Disk[#, 0.11] & /@ ptsB},
  (* Bold vectors a1, a2 *)
  {RGBColor[0.1, 0.3, 0.78], Thickness[0.009], Arrowheads[0.045],
    Arrow[{rA, a1}], Arrow[{rA, a2}]},
  Text[mathLbl[Subscript[Style["a", Bold, Italic], 1], 13], a1 + {0.24, -0.22}],
  Text[mathLbl[Subscript[Style["a", Bold, Italic], 2], 13], a2 + {-0.34, 0.10}],
  (* Labels A and B *)
  Text[mathLbl[Style["A", Italic], 11.5], rA + {-0.26, -0.24}],
  Text[mathLbl[Style["B", Italic], 11.5], rB + {-0.25, 0.22}],
  (* Subtitle *)
  Text[Row[{cnLbl["(a) 实空间：惯用原胞与基矢 ", 10.5],
    mathLbl[Subscript[Style["a", Bold, Italic], 1], 11], cnLbl[", ", 10.5],
    mathLbl[Subscript[Style["a", Bold, Italic], 2], 11]}], {0.4, -2.95}]
},
  PlotRange -> {{-3.2, 4.0}, {-3.35, 4.5}},
  AspectRatio -> Automatic,
  ImageSize -> 270
];

(* --- Panel 1(b): Reciprocal space 2x2 grid + exact 1st BZ + full b1 (30 deg), b2 (90 deg) --- *)
nnRec = {b1, b2, b2 - b1, -b1, -b2, b1 - b2};
angArcB = Circle[{0, 0}, 0.24 bLen, {30 Degree, 90 Degree}];

gRec = Graphics[{
  (* Background 2x2 reciprocal parallelogram grid *)
  {GrayLevel[0.74], Thickness[0.0035],
    Table[Line[{-b1 + k b2, b1 + k b2}], {k, -1, 1}],
    Table[Line[{k b1 - b2, k b1 + b2}], {k, -1, 1}]},
  (* Half-way dashed lines at +-1/2 b1 and +-1/2 b2 *)
  {GrayLevel[0.62], Thickness[0.003], Dashing[{0.015, 0.015}],
    Table[Line[{-b1 + k b2, b1 + k b2}], {k, {-1/2, 1/2}}],
    Table[Line[{k b1 - b2, k b1 + b2}], {k, {-1/2, 1/2}}]},
  (* Dashed lines from Gamma to 6 nearest reciprocal lattice sites *)
  {GrayLevel[0.65], Dashing[{0.012, 0.012}], Line[{{0, 0}, #}] & /@ nnRec},
  (* Exact Wigner-Seitz 1st BZ polygon *)
  {GrayLevel[0.93], EdgeForm[{Black, Thickness[0.007]}], Polygon[bzVerts]},
  (* Shaded IBZ wedge Gamma - M - K *)
  {RGBColor[0.2, 0.45, 0.85, 0.22], Polygon[{ptGamma, ptM, ptK}]},
  {RGBColor[0.15, 0.35, 0.75], Dashing[{0.015, 0.012}], Thickness[0.004],
    Line[{ptGamma, ptK}]},
  (* Right-angle midpoint marker at M = b1/2 *)
  {GrayLevel[0.35], Thickness[0.0035], rightAngM},
  (* 60 deg arc *)
  {RGBColor[0.15, 0.35, 0.75], Thickness[0.004], angArcB},
  Text[mathLbl["60\[Degree]", 9.5], 0.36 bLen {Cos[76 Degree], Sin[76 Degree]}],
  (* Reciprocal lattice points *)
  {EdgeForm[{GrayLevel[0.35], Thickness[0.004]}], White,
    Disk[#, 0.032 bLen] & /@ Select[Flatten[Table[i b1 + j b2, {i, -1, 1}, {j, -1, 1}], 1], Norm[#] > 0.01 &]},
  (* Labels before arrows so arrows stay vivid *)
  Text[mathLbl["\[CapitalGamma]", 11.5], ptGamma + {-0.09 bLen, -0.09 bLen}],
  Text[Framed[mathLbl["M(1/2, 0)", 9.5], FrameStyle -> None, Background -> RGBColor[1, 1, 1, 0.85],
    FrameMargins -> 1], ptM + {0.26 bLen, -0.04 bLen}],
  Text[Framed[mathLbl["K(1/3, 1/3)", 9.5], FrameStyle -> None, Background -> RGBColor[1, 1, 1, 0.85],
    FrameMargins -> 1], ptK + {0.24 bLen, 0.11 bLen}],
  Text[cnLbl["第一 BZ", 10], {-0.12 bLen, -0.27 bLen}],
  (* Full-length vectors b1 and b2 *)
  {RGBColor[0.1, 0.3, 0.78], Thickness[0.009], Arrowheads[0.045],
    Arrow[{ptGamma, b1}], Arrow[{ptGamma, b2}]},
  Text[mathLbl[Subscript[Style["b", Bold, Italic], 1], 13], b1 + {0.11 bLen, 0.02 bLen}],
  Text[mathLbl[Subscript[Style["b", Bold, Italic], 2], 13], b2 + {0.09 bLen, 0.08 bLen}],
  (* High-symmetry points on top *)
  {Black, Disk[ptGamma, 0.032 bLen], Disk[ptM, 0.030 bLen], Disk[ptK, 0.030 bLen]},
  (* Subtitle *)
  Text[Row[{cnLbl["(b) 倒空间：第一布里渊区与 ", 10.5],
    mathLbl[Subscript[Style["b", Bold, Italic], 1], 11], cnLbl[", ", 10.5],
    mathLbl[Subscript[Style["b", Bold, Italic], 2], 11]}], {0, -1.58 bLen}]
},
  PlotRange -> {{-1.15 bLen, 1.25 bLen}, {-1.72 bLen, 1.65 bLen}},
  AspectRatio -> Automatic,
  ImageSize -> 275
];

fig1 = GraphicsGrid[{{gReal, gRec}}, Spacings -> {12, 0}, ImageSize -> 560];
Export[FileNameJoin[{outDir, "graphene_cell_bz.pdf"}], fig1];
Print["Exported graphene_cell_bz.pdf"];

(* ========================================================================= *)
(* 4. Exact MP k-point grids and symmetry orbits computed in Mathematica     *)
(* ========================================================================= *)
mpCoords[n_] := Table[(2 i - n - 1)/(2 n), {i, 1, n}];
gramB = Outer[Dot, {b1, b2}, {b1, b2}, 1];
candMats = Tuples[{-1, 0, 1}, {2, 2}];
hexGroupMats = Select[candMats,
  (Abs[Det[#]] == 1 && Simplify[Transpose[#] . gramB . # == gramB]) &];
wrapHalf[q_] := Mod[q + 1/2, 1] - 1/2 /. (-1/2 -> 1/2);

findOrbits[n_] := Module[{qs = Tuples[mpCoords[n], 2], validMats, visited = {}, orbits = {}, orb},
  validMats = Select[hexGroupMats,
    (Complement[Map[Function[pt, wrapHalf[# . pt]], qs], qs] === {}) &];
  Print["N = ", n, ": preserved symmetry operations = ", Length[validMats]];
  Do[
    If[!MemberQ[visited, q],
      orb = Sort@DeleteDuplicates[Map[Function[m, wrapHalf[m . q]], validMats]];
      visited = Join[visited, orb];
      AppendTo[orbits, orb];
    ],
    {q, qs}
  ];
  orbits
];

orbits3 = findOrbits[3];
orbits4 = findOrbits[4];

drawMarker["Square", col_, pt_, r_] := {col, Rectangle[pt - {r, r}, pt + {r, r}]};
drawMarker["Disk", col_, pt_, r_] := {col, Disk[pt, 1.1 r]};
drawMarker["Triangle", col_, pt_, r_] := {col, Polygon[{pt + {0, 1.35 r}, pt + {-1.2 r, -0.95 r}, pt + {1.2 r, -0.95 r}}]};
drawMarker["Diamond", col_, pt_, r_] := {col, Polygon[{pt + {0, 1.35 r}, pt + {-1.15 r, 0}, pt + {0, -1.35 r}, pt + {1.15 r, 0}}]};
drawMarker["OpenCircle", col_, pt_, r_] := {EdgeForm[{col, Thickness[0.007]}], White, Disk[pt, 1.15 r]};

mkRecBase[title_] := {
  {GrayLevel[0.80], Thickness[0.003],
    Table[Line[{-b1 + k b2, b1 + k b2}], {k, -1, 1}],
    Table[Line[{k b1 - b2, k b1 + b2}], {k, -1, 1}]},
  {RGBColor[0.75, 0.25, 0.25], Thickness[0.004], Dashing[{0.018, 0.014}],
    Line[{(-b1 - b2)/2, (b1 - b2)/2, (b1 + b2)/2, (-b1 + b2)/2, (-b1 - b2)/2}]},
  {GrayLevel[0.94], EdgeForm[{Black, Thickness[0.007]}], Polygon[bzVerts]},
  {RGBColor[0.15, 0.35, 0.78], Thickness[0.007], Arrowheads[0.042],
    Arrow[{{0, 0}, b1}], Arrow[{{0, 0}, b2}]},
  {EdgeForm[{GrayLevel[0.35], Thickness[0.004]}], White,
    Disk[b1, 0.028 bLen], Disk[b2, 0.028 bLen]},
  Text[mathLbl[Subscript[Style["b", Bold, Italic], 1], 12], b1 + {0.11 bLen, 0.02 bLen}],
  Text[mathLbl[Subscript[Style["b", Bold, Italic], 2], 12], b2 + {0.08 bLen, 0.08 bLen}],
  Text[title, {0, -1.52 bLen}]
};

orbits3Sorted = SortBy[orbits3, N[Norm[#[[1, 1]] b1 + #[[1, 2]] b2]] &];
styles3 = {{"Square", Black}, {"Disk", RGBColor[0.1, 0.35, 0.85]}, {"Triangle", RGBColor[0.85, 0.15, 0.15]}};

gMP3 = Graphics[{
  mkRecBase[cnLbl["(a) 3\[Times]3\[Times]1 MP（9 点 \[RightArrow] 3 个不可约点）", 10.5]],
  MapIndexed[
    Function[{orb, idx},
      With[{st = styles3[[idx[[1]]]]},
        Table[drawMarker[st[[1]], st[[2]], q[[1]] b1 + q[[2]] b2, 0.036 bLen], {q, orb}]
      ]
    ],
    orbits3Sorted
  ],
  Text[mathLbl["\[CapitalGamma]", 10.5], {-0.09 bLen, -0.09 bLen}],
  Text[mathLbl["K", 10.5], ptK + {0.09 bLen, 0.08 bLen}]
},
  PlotRange -> {{-1.15 bLen, 1.22 bLen}, {-1.66 bLen, 1.62 bLen}},
  AspectRatio -> Automatic,
  ImageSize -> 275
];

orbits4Sorted = SortBy[orbits4, N[Norm[#[[1, 1]] b1 + #[[1, 2]] b2]] &];
styles4 = {
  {"Disk", Black}, {"Disk", RGBColor[0.1, 0.35, 0.85]}, {"Triangle", RGBColor[0.1, 0.6, 0.25]},
  {"Square", RGBColor[0.6, 0.15, 0.6]}, {"Diamond", RGBColor[0.9, 0.45, 0.0]},
  {"OpenCircle", RGBColor[0.85, 0.15, 0.15]}
};

gMP4 = Graphics[{
  mkRecBase[cnLbl["(b) 4\[Times]4\[Times]1 MP（16 点 \[RightArrow] 6 个不可约点）", 10.5]],
  MapIndexed[
    Function[{orb, idx},
      With[{st = styles4[[idx[[1]]]]},
        Table[drawMarker[st[[1]], st[[2]], q[[1]] b1 + q[[2]] b2, 0.034 bLen], {q, orb}]
      ]
    ],
    orbits4Sorted
  ]
},
  PlotRange -> {{-1.15 bLen, 1.22 bLen}, {-1.66 bLen, 1.62 bLen}},
  AspectRatio -> Automatic,
  ImageSize -> 275
];

fig2 = GraphicsGrid[{{gMP3, gMP4}}, Spacings -> {12, 0}, ImageSize -> 560];
Export[FileNameJoin[{outDir, "graphene_mp_3vs4.pdf"}], fig2];
Print["Exported graphene_mp_3vs4.pdf"];
