> Historical examples. File names and positions refer to the training project. Use your local paths and the current skill guidance.

# Shorelines, road materials and fuel service

This is the successor to the coast revision. It updates six islands in the live Europe map, sector +0116-0039.

## Local references

* stock.ps1 reads the installed SCS Greece sectors +0012+0019 and +0014+0021. The sample includes nine blkw1md segments with the 1_blkw look, terrain decal 28 with hlf_straight and share_217 or tx_53, decal 29 with grass_y_lght, and BLKW single painted lines with color variants 1 and 2.
* AmurMap 1.0.2 has its Khabarovsk airport model luk_amur26 near 288578, -281499. Within 480 m I counted 37 terrain_decal_2m curves with starta, half_wiggly, enda, dirt_brown and dlc_balt_10. The fire station near 288388, -281785 has six veh_26005 trucks. The apron combines blke40 links, separate painted lines and shr_1d004 dirt overlays including var2_soft. See fire station.
* Near the Khabarovsk garage, 290024, -280331, the approach uses balt10, balt11, terrain curbs and a 2 m terrain stripe. The garage row has narrow ru_26 grass Bezier patches with 5 by 5 cells and adjacent terrain blending dlc_balt_10, ru_26 and 119. Sampled mixed opacity values include 5, 8, 10, 12 and 14. Check both material indices before interpreting opacity.
* The user's open 4 m decal was 0x61bc9599808000a5. Its model is 28 with dirt_light and terrain 105. This unrelated work was saved and preserved before rebuilding.

## Construction notes

The beach_flat_02 model has a long shallow skirt on negative local X and a short raised lip on positive X. contour.cjs interpolates the 0.082 m sea crossing of the saved design grid and orders the curve with land to its right. fit.cjs adds nodes at changes of direction and caps long spans on straighter runs. Examine sharp corners and both ends of the southern spit. The nominal centre of a beach asset is not the edge of the visible surf.

## Placement revision

The previous greece_01009 bank has a short rear face. The replacement greece_25003 uses bank_concrete_01_gr, var1, concrete, start1 and end1. Both long faces extend below the water. Its 5 m width hides the trimmed cells. Subtract 2.22 m from the local grade to place the cap about 28 cm above it. The helipad needs clearance from the inner face. Check the seaward face, the inside and the northern run.

Keep the regular 2 m XZ lattice. In plan.cjs the nearest bank segment sets the sign for the cut. Hide the seaward quads with inv in both material slots. Their boundary stays under the cap. Keep the dry vertices level over the joint, then drop only the hidden terrain. Avoid stretching a strip of visible triangles down the ocean face.

South Sand has no terrain decal curves. The two islands use sand as main and the lawn as blend throughout the transition, including the pale apron, with a continuous 0–15 ramp. Keep alternate grass tones and soil inside the established core. Do not reverse the ramp. Compare the boundary and the southern spit.

The beach guide is deliberately offshore. Interpolate the sea crossing from the mesh, simplify it with fit.cjs, then displace each node 1.05 m seaward using a world-space normal. Use a shared tangent at the closed seam. The elevation is -0.016 m. The rejected 1.8 m test separated the inner edge of the foam from the beach. Check the spit from two angles before accepting any increase. The unsigned waterline distances in geometry.txt now include this deliberate displacement. Compare offset ranges instead of targeting zero.

The invisible landing road uses one 4 m decal path with material 203. The fork keeps separate BLKW track surfaces at different elevations. Remove competing ground decals before adding another pass. The road uses 0.4 m attached shoulders. Inspect moving views because still images cannot rule out all depth flicker. Keep the original bare cay coarse and the grassy cays on 2 m spacing.

The old freestanding pump and fork-owned trigger have been replaced by the same rus_07004 prefab and ru_gasmer variant found in AmurMap. TruckLib creates two Service items of type GasStation directly from the PPD. Keep both linked to the station. Do not add a duplicate fuel item. The helipad has BLKW yellow markings. The tetrapods come from the user's rxx_dolos1_1 mixed group on a small terrain strip. Preserve the separate company prefabs underground. Both Beidao editor company definitions specify d_cust_5, so recheck the PLA token after native saves. I observed duplicate China Post assignments on disk and restored the PLA token. The cause has not been isolated.

## Checks and recovery

From the workspace root run node terrain-lab/tide/check.cjs and pwsh -File terrain-lab/tide/verify.ps1 -Installed. compare.ps1 compares the live log and hashes. Inspect island_check for UID matches. Visiting Khabarovsk loads other mods and can add unrelated errors, so check the island log separately first.


The input to this revision matched prior/stage exactly. That directory holds the previous installed sector files. before and clean remain the original source and its unmodified TruckLib round trip. Reusing those matched files avoids layering duplicate items. They include the user's earlier saved work. The current output is stage. With the editor closed and the live hashes unchanged, apply.ps1 -Rollback restores prior/stage. The island_check MCP tool targets the current stage. Never apply an old build over newer edits.

The geometry checks test the six grids and the saved edits. Installed checks also require both full-depth wall runs, regular vertices and the absence of South Sand terrain decals. The checks cover data and placement. Fuel purchases, trailer movement and frame timing require separate gameplay tests.

