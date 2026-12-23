(* ::Package:: *)
(* Comparison of 4x4x1 MP vs 4x4x1 Gamma-center k-point grids on graphene *)

outDir = "C:/Users/ZhuanZ/.gemini/antigravity/brain/ce49f6ba-6d25-43c1-8020-09aaf0fb25d3/scratch/mma_figs";
If[!DirectoryQ[outDir], CreateDirectory[outDir]];

dcc = 1.42;
aLat = Sqrt[3] * dcc;
a1 = aLat * {1, 0};
a2 = aLat * {-1/2, Sqrt[3]/2};
{b1, b2} = Transpose[2 Pi * Inverse[{a1, a2}]];
bLen = Norm[b1];

(* Exact 1st BZ via VoronoiMesh *)
recPts = Flatten[Table[m1 b1 + m2 b2, {m1, -2, 2}, {m2, -2, 2}], 1];
vmesh = VoronoiMesh[N[recPts]];
bzPoly = First@Select[MeshPrimitives[vmesh, 2], RegionMember[#, {0., 0.}] &];
bzVerts = SortBy[bzPoly[[1]], ArcTan[#[[1]], #[[2]]] &];

cnFont = "SimSun";
mathLbl[s_, sz_: 11] := Style[s, FontFamily -> "Times New Roman", FontSize -> sz];
cnLbl[s_, sz_: 10] := Style[s, FontFamily -> cnFont, FontSize -> sz];

(* Symmetry group matrices in fractional (b1, b2) coordinates *)
gramB = Outer[Dot, {b1, b2}, {b1, b2}, 1];
hexGroupMats = Select[Tuples[{-1, 0, 1}, {2, 2}],
  (Abs[Det[#]] == 1 && Simplify[Transpose[#] . gramB . # == gramB]) &];
wrapHalf[q_] := Mod[q + 1/2, 1] - 1/2 /. (-1/2 -> 1/2);

findOrbitsFromGrid[qs_] := Module[{validMats, visited = {}, orbits = {}, orb},
  validMats = Select[hexGroupMats,
    (Complement[Map[Function[pt, wrapHalf[# . pt]], qs], qs] === {}) &];
  Print["Preserved symmetry ops = ", Length[validMats]];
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

(* Fold fractional coord into 1st BZ, preferring upper-right boundary (1/2,0), (0,1/2), (-1/2,1/2) on ties *)
foldToBZ[q_] := Module[{cands = Flatten[Table[q + {i, j}, {i, -1, 1}, {j, -1, 1}], 1]},
  First@SortBy[cands, {Round[N[Norm[#[[1]] b1 + #[[2]] b2]], 10^-6], -(#[[1]] + #[[2]]), -#[[1]]} &]
];

(* 4x4 MP grid and 4x4 Gamma-center grid *)
qsMP = Tuples[Table[(2 i - 5)/8, {i, 1, 4}], 2];
qsGam = Tuples[{-1/4, 0, 1/4, 1/2}, 2];

orbsMP = SortBy[findOrbitsFromGrid[qsMP], N[Norm[#[[1, 1]] b1 + #[[1, 2]] b2]] &];
orbsGam = SortBy[findOrbitsFromGrid[qsGam], N[Norm[foldToBZ[#[[1]]][[1]] b1 + foldToBZ[#[[1]]][[2]] b2]] &];
Print["MP orbits count = ", Length[orbsMP], ", sizes = ", Length /@ orbsMP];
Print["Gamma orbits count = ", Length[orbsGam], ", sizes = ", Length /@ orbsGam];

drawMarker["Square", col_, pt_, r_] := {col, Rectangle[pt - {r, r}, pt + {r, r}]};
drawMarker["Disk", col_, pt_, r_] := {col, Disk[pt, 1.15 r]};
drawMarker["Triangle", col_, pt_, r_] := {col, Polygon[{pt + {0, 1.38 r}, pt + {-1.22 r, -0.95 r}, pt + {1.22 r, -0.95 r}}]};
drawMarker["Diamond", col_, pt_, r_] := {col, Polygon[{pt + {0, 1.38 r}, pt + {-1.18 r, 0}, pt + {0, -1.38 r}, pt + {1.18 r, 0}}]};
drawMarker["OpenCircle", col_, pt_, r_] := {EdgeForm[{col, Thickness[0.008]}], White, Disk[pt, 1.18 r]};

mkBase[title_] := {
  {GrayLevel[0.82], Thickness[0.003],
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

stylesMP = {
  {"Disk", Black}, {"Disk", RGBColor[0.1, 0.35, 0.85]}, {"Triangle", RGBColor[0.1, 0.6, 0.25]},
  {"Square", RGBColor[0.6, 0.15, 0.6]}, {"Diamond", RGBColor[0.9, 0.45, 0.0]},
  {"OpenCircle", RGBColor[0.85, 0.15, 0.15]}
};

gMP = Graphics[{
  mkBase[cnLbl["(a) 4\[Times]4\[Times]1 MP 网格（16 点 \[RightArrow] 6 个不可约点，破坏 C6）", 9.8]],
  MapIndexed[
    Function[{orb, idx},
      With[{st = stylesMP[[idx[[1]]]]},
        Table[drawMarker[st[[1]], st[[2]], q[[1]] b1 + q[[2]] b2, 0.036 bLen], {q, orb}]
      ]
    ],
    orbsMP
  ]
},
  PlotRange -> {{-1.15 bLen, 1.22 bLen}, {-1.66 bLen, 1.62 bLen}},
  AspectRatio -> Automatic,
  ImageSize -> 275
];

stylesGam = {
  {"Square", Black},
  {"Disk", RGBColor[0.1, 0.35, 0.85]},
  {"Diamond", RGBColor[0.1, 0.6, 0.25]},
  {"Triangle", RGBColor[0.85, 0.15, 0.15]}
};

gGam = Graphics[{
  mkBase[cnLbl["(b) 4\[Times]4\[Times]1 \[CapitalGamma]-中心网格（16 点 \[RightArrow] 4 个不可约点，保持 D6h）", 9.8]],
  MapIndexed[
    Function[{orb, idx},
      With[{st = stylesGam[[idx[[1]]]]},
        Table[
          With[{qf = foldToBZ[q]},
            drawMarker[st[[1]], st[[2]], qf[[1]] b1 + qf[[2]] b2, 0.037 bLen]
          ],
          {q, orb}
        ]
      ]
    ],
    orbsGam
  ],
  Text[mathLbl["\[CapitalGamma]", 10.5], {-0.09 bLen, -0.09 bLen}],
  Text[mathLbl["M", 10], (1/2) b1 + {0.10 bLen, -0.05 bLen}]
},
  PlotRange -> {{-1.15 bLen, 1.22 bLen}, {-1.66 bLen, 1.62 bLen}},
  AspectRatio -> Automatic,
  ImageSize -> 275
];

fig = GraphicsGrid[{{gMP, gGam}}, Spacings -> {12, 0}, ImageSize -> 560];
Export[FileNameJoin[{outDir, "graphene_4x4_mp_vs_gamma.pdf"}], fig];
Print["Exported graphene_4x4_mp_vs_gamma.pdf"];
