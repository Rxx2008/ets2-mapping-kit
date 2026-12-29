> Historical examples. File names and positions refer to the training project. Use your local paths and the current skill guidance.

# Native terrain calibration on 北岛 and 南沙洲

The isolated islelab map contains only two land items copied from the v3 user_map. It preserves the positions, rotations, step size and side data with new UIDs. No water, roads, ferries, companies or buildings were included. The black surround is empty space. The working Europe map was read only.

## Verified coordinate convention

For a saved Terrain vertex override in the two straight, rotated 2 m grids with profile77, **world position = terrain.Node.Position + VertexData.Data**. The vector uses world axes. The forward node is not the origin. X and Y on the VertexData record select the grid column and row. The Y component inside Data is vertical. Keep these two meanings separate.

| Native action | Side and grid | Saved vector XYZ | Reconstructed world XYZ |
|---|---|---|---|
| South set Y from 2.20 to 2.70 | Left (61,5) | 122.1875, 0.5007813, 7.125 | 466560.34375, 2.70, −154194.34375 |
| South drag blue local axis | Left (61,5) | 123.25441, 0.5007813, 7.2763996 | 466561.40625, 2.70, −154194.1875 |
| North set Y from 2.20 to 1.85 | Right (108,16) | 191.59375, −0.34921873, −102.765625 | 465580.3125, 1.85, −155037.796875 |

Starting nodes were (466438.15625, 2.19921875, −154201.46875) and (465388.71875, 2.19921875, −154935.03125). The precision of the native position fields is 0.01 m. At these very large world coordinates the nearest float32 X values are 0.03125 m apart. Keep the relative vectors when editing an existing override. Only set Data.Y to targetWorldY minus nodeY for a height adjustment, preserving Data.X and Data.Z. For a fresh override derive the complete target position from the actual grid first. Do not rotate a saved vector a second time.

The two height changes created one override each without creating saved normals. The drag also caused tiny floating point changes elsewhere. diff.ps1 ignores vector differences of at most 0.0001 m. A native rebuild by itself produced no differences above that tolerance in the overrides.

**Limit**. The previous generator writes thousands of nearly zero horizontal vectors. The editor still showed recognizable island outlines. A special zero-vector convention, degenerate quads and how the engine handles them have not been distinguished. Do not bulk rewrite these records or assume the visible beach guarantees underwater collision. Test one known shore point with native reset and a wireframe section first. Curved roads and prefabs were outside this experiment.

## Native brush

Shift with a left dab in Material mode picked grass green low 01. No vegetation and No detail vegetation are separate tools. Early dabs on the already masked interior produced identical sector hashes. A 1×1 No detail vegetation dab farther out produced exactly one changed quad on North's right side. Index 5650 corresponds to 134 × 42 + 22. Ordinary vegetation stayed Normal, detail exclusion changed from false to true, and material indices 3/5 and opacity 3 remained. This is a useful test for keeping shrubs while clearing scatter. Inspect both channels for driveable ground.

## Evidence and replay

Run `pwsh -File terrain-lab/verify.ps1` from the workspace. Run `pwsh -File terrain-lab/diff.ps1 raised shifted` to inspect just the drag. The saved sequence is pre-native, rebuilt, raised, shifted, north and paint. Each directory contains its own descriptor and companion sector family. The mask and detail checkpoints matched north. Never deploy these practice sectors to Europe. The editor wrote to native/Euro Truck Simulator 2/mod/user_map/map under terrain-lab.

The local MCP notes describe the controls. In this run the initial black view cleared after Map → Recompute map on the practice copy. Check the frozen camera indicator and zoom before diagnosing missing terrain. Keep the editor closed during external writes.

## Visual references

The route plan lists 北岛 logistics and resources and 南沙洲 science. Keep the markers separate from surveyed ground elevations. [AMTI's Paracels index](https://amti.csis.org/island-tracker/paracels/) identifies North Island and South Sand. No real-world height survey or shoreline trace was made here.

Two sampled community video frames informed the study. In [ProMods Wales at 30:00](https://www.youtube.com/watch?v=AqncYtXLfPw&t=1800s) the right terrain panel shows 130 m, a down-mid far profile and spruce mix at 50–80% scale beside a grassy verge. Study the separation of foreground and wooded backdrop. In [Çanakkale at 10:10](https://www.youtube.com/watch?v=mS5ioLUtx8k&t=610s) a narrow green strip separates the road from a light rock edge. The image shows the arrangement but cannot identify its material tokens. These are community examples. The stock SCS data is in sides.csv.
