> Historical examples. File names and positions refer to the training project. Use your local paths and the current skill guidance.

# Yongxing island relocation and terrain paint, 28 December 2026

The Europe map now places South Sand north of the built-up northern edge of Yongxing. The chosen translation is +1100 X and −2680 Z in editor metres. This is a placement relative to the existing map, with no claim of a surveyed GPS fit. The six island shapes and internal distances are preserved. The six original sea tiles move +768 X and −2680 Z to keep their nodes in sector +0116-0040. Three additional 800 m water panels cover the east side. The old island location is no longer the camera target.

| Camera | Console command |
|---|---|
| Beidao | goto 466590;415;-157595;0;-1.1 |
| South Sand | goto 467655;327;-156698;0;-1.1 |
| Whole chain | goto 467160;1050;-156780;0;-1.1 |

## What changed in the recording

I sampled the 68-minute recording visually and compared the native save with the preceding tide stage. At 06:05 the edge brush uses sparse red soil and grass. Around 15:40–17:30 the vertex brush refines transitions between green grass and sand. Around 32:00–34:50 small buildings, panels and scattered soil sit within the vegetation. The vegetation settings appear around 40:40, palm work around 52:10 and sand brush around 58:00. The last minutes include Beidao quay adjustments. The save adds 19 items including three terrain strips with v2_3fr vegetation, density 90 and 50–80 percent scale, plus hand-placed models, curves and a compound. All moved with the islands, including the two absolute child nodes and child bounds inside the compound. The Beidao paint follows the small soil clusters and intervening green cover. It retains the existing vegetation controls, road clearances, geometry, hidden water cells and edited quay.

## Paint diagnosis

TruckLib 0.5.4 exposes a material palette and quad records. The offset and normal records hold coordinate data. I found no separate serialized vertex, edge and block paint tables in this representation. Shared corners can still disagree across adjacent cells.

probe.cjs tests all 24 permutations of the four bits against edited neighbors. Both sides favor the same mapping. Among changed adjacent cells 621/650 comparisons on the left and 1059/1124 on the right agree. The residual mismatches and the absence of an isolated native brush experiment limit certainty. The mask is an empirical encoding for this map. Do not treat the Opacity field as a linear coverage slider.

| Corner relative to cell i × Rows + j | Bit selecting BlendMaterial |
|---|---|
| i, j | 2 |
| i+1, j | 8 |
| i, j+1 | 1 |
| i+1, j+1 | 4 |

Use MainMaterial for clear bits. Resolve material tokens through each local palette. Assign one token to each logical vertex. Join both terrain halves at j=0. An edge edit touches two vertices and a block touches four. Recompute the full ring of incident quads. If a cell would contain three tokens, separate the patches with a band of the base material. Keep inv boundaries explicit.

nibbles.ps1 reproduced bit accumulation on MainMaterial, BlendMaterial, Opacity and ColorBottomLeft. Repeated assignments of 1,2,0,8,4 read back as 1,3,3,11,15. Even assigning zero can leave the old value. Construct a fresh TerrainQuad, copy the retained colors and vegetation flags once, then write each material field once. This is a separate hazard from the earlier scalar generator, which already used fresh records. A no-op save preserved all 48,798 sampled land material triplets.

paint.cjs migrates only the original Beidao scalar recipe. Do not use it to reinterpret native masks. The old surface had 2,907 visible vertices with inconsistent labels under this decoding. The rebuilt surface has zero across 12,641 visible vertices. verify.ps1 reopens the files to check the masks including the center seam, the other five islands and the node moves. This is a consistency test. A native repaint, undo, save and reload test remains useful.

