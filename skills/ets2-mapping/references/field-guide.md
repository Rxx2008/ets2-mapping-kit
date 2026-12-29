> Historical examples. File names and positions refer to the training project. Use your local paths and the current skill guidance.

# ETS2 development guide for the Europe combo map

Start with east-up island positions, ferry and company tests, terrain paint rules, previous quay and shoreline placement and editor MCP controls. Earlier work is recorded in the coastal layout, depot and grass revision, shore geometry and v3. Recheck asset IDs and tools after game updates.

## Start with the view from the truck

1. Collect the route plan, Cityneo sketches, [satellite imagery](https://amti.csis.org/island-tracker/), dated photos, and driver videos. Use Gaode, Baidu, Google images, Douyin and Bilibili for different views. Record uncertainties about vegetation, access and structures. Latitude informs the search. Image colour alone cannot establish soil moisture or species.
2. Mark shore breaks, grass boundaries, bare patches, roofs, entrances, landing points and sight lines. Fit a local rotation and scale to known points on the Europe map. Check against an independent landmark. True north changes across this projection. Use the east-up screenshot. North is negative X and east is negative Z. Keep South Sand to the left of the runway and keep the four intermediate cays in order. Start around 1:19 overall and 1:3–1:5 in towns. Allow extra space for truck turns and readable island silhouettes.
3. Study a **stock SCS** coastal road, a landing and a grassy verge in a clean reference view. Start with [Greece's coast and vegetation](https://blog.scssoft.com/2024/10/greece-nature-to-admire.html) for composition. Find a greener stock verge separately. Verify asset origin with the mod stack in mind. Truck Dream Road and Amur are third-party references.
4. For each example save a cab screenshot, overhead view and property screenshots. Record sector and UID, road look and edge, shoulder width, terrain profile and offsets, main and blend tokens, opacity, vegetation ranges, density and exclusions, model look/variant and LOD transitions. Follow one cross-section from the tire contact surface out to the water. Compare it at the same camera height in the draft. This is the reference pass still needed before choosing replacements.

## What the G318 footage shows

[Tv_Ricado's film](https://www.bilibili.com/video/BV1LyS5zVE4a/) and the [project page](https://gicp.fun/s/skjias/#home) show work in progress. The site lists the riverside streets as demonstrated, the mountain road and parking area under refinement, and full route connection and testing as future work. The film shows rendered results. The implementation suggestions below are inferences.

| Sample | Visible arrangement | How to apply it |
|---|---|---|
| 00:05, 00:12, 00:20 | River walls, railings and lights follow both banks. A bridge frames the hotel and café. The statue stands in open space with dense façades behind it. | Establish the bank and frontage lines first. Give a landmark a clear approach view. Vary roof height and recess entrances while keeping doors connected to the walking surface. |
| 00:28 | On the right a thin uneven gravel margin opens into low green cover below a steep rock cut. Bushes interrupt the rock face. Across the road a wall separates pavement from a wooded drop. | Shape left and right profiles independently. Paint transitions at slope breaks. Reserve flatter pockets for plants and keep the immediate driving edge legible. |
| 00:31, 00:40 | A second road level appears through trees at a switchback. Higher up, low scrub exposes more of the ridge. Towers and guardrails give scale across the valley. | Plan the next view through gaps. Vary canopy and ground cover by exposure. On islands, leave views across water to the next cay and avoid a continuous ring of bushes. |
| 00:44, 00:52 | Parking follows the bend behind a divider. The steep roof, stupa and uphill path form a connected group. At closer range the entrance, railings and signs face the lot. | Lay out the usable apron and circulation first. Orient the building to its approach, fit the foundation, then place functional props. Check trailer swing and keep doors clear. |
| 01:00 | Foreground flags overlap a dark slope and a distant sunlit skyline. | Check silhouettes in low sun. Keep close detail on objects the driver can approach. |

The footage cannot establish DEM use, procedural generation, terrain versus mesh boundaries, shader names or exact editor settings. The route graphic at 00:36 is presentation material.

## Ground and vegetation acceptance rules

Inspect the ground material, the detail vegetation texture assignment and the side vegetation groups separately. Check detail model density and range in the installed def archive. Use overlapping bands for shorter grass, clumps and shrubs with per-cell exclusions for tracks and pads. Compare both a near-ground view and a whole-island view. A green aerial texture alone is insufficient. See [SCS biome prototyping](https://blog.scssoft.com/2026/11/soul-of-anatolia-building-biomes-with.html).

For editable terrain, store one material per logical corner and rebuild each affected quad. The local TruckLib setters accumulate bits when reused. Write a fresh record once and verify shared corners after reopening. Preserve geometry offsets separately.

Read the stock Greece terrain study and vertex test before editing. All 9,779 land vertex records in the original v3 sample had nearly zero X and Z. The native two-island experiment confirmed world XYZ equals starting node plus the stored vector for newly edited terrain vertices. Preserve horizontal components. The old overrides were replaced on the six islands. TruckLib reload alone cannot establish the rendered result.

- **Reject DONOTUSED, DO NOT USE, do_not_use, do_not_use_ets and equivalent Content Browser exclusions.** Check tags, warning icons, path, name and intended use. Missing metadata stays pending. An asset already placed elsewhere can still be obsolete.
- **Keep far, distant, LOD-only and far-model materials off all reachable and close-view surfaces.** Include roads, terrain under invisible routes, shoulders, edges, beach tracks, ferry ramps, prefabs, depot yards, blend layers and decals. Reserve distance assets for genuinely distant scenery. Treat mid as unsuitable for these close surfaces too. Inspect the actual model material chain even when the road look name seems fine.
- Check texture scale at tire height, grazing-angle blur, repeated patterns, seams, wet response, normal detail and colour under clear, overcast and low sun. Confirm physical surface, collision, sound and grip in a driving test. A green preview or large DDS alone proves little.
- Use native terrain items and road-side profiles for broad forms. Use local vertex offsets for berms, shallow depressions, shore slopes and submerged transitions. Keep precision near routes and simplify distant ground. Use Bézier patches sparingly for local joins. Inspect cross-sections for sudden drops. The v3 generator sets inland vertical offsets to zero, leaving the interior flat.
- Trace wet-looking grassy areas separately from pale sand and scattered scrub. Blend over irregular patches following elevation and drainage. Keep bare sand continuous in wheel paths. Set vegetation on terrain sides with ranges and density, then suppress ordinary and detail vegetation on tracks, pads, open sand and submerged cells. Review at both ends of each terrain item.
- **北岛** includes the west end, a narrow route, and only small houses or sheds supported by the imagery. Align doors to footpaths or work areas. **南沙洲** stays building-free with a driveable sand path. Check the invisible route's ground collision. Keep 中岛、南岛、北沙洲、中沙洲 free of human traces, with individual outlines and distinct sand/grass ratios. Check water from the landing and across sector seams.

### Historical v3 audit before the Yongxing revision

From this directory run `pwsh -File .\audit-xisha-materials.ps1`. It reads the current Europe sectors by the relocation manifest, counts main and blend references separately, and screens against the local extracted tag database. Area classification uses terrain UIDs and the water material. Counts include submerged cells and do not measure visible coverage. The installed def.scs confirmed names and paths. The extracted tags are older and require a live browser check.

| Token | Finding | Decision |
|---|---|---|
| share_549, share_550 | Mid beach sand and stony beach. 549 is the main layer on 11,647 北岛 and 6,858 南沙洲 quads. 550 occurs in blends. | Replace both on close ground. |
| share_117 | Mid grass and shrubs on the remaining 7,421 北岛 main quads and 2,556 blend slots. | Replace with close-range green cover where supported. |
| share_24, share_23 | Both tagged dry and desert. 24 covers all 1,402 remaining 南沙洲 main quads and 720 cay quads. 23 appears in blends. | Repaint according to grass and scrub boundaries. |
| share_217, share_259 | Low green grass and yellow sand blend layers. | Review colour and distance in context. |
| share_568 | Legacy water_pool.mat across 12 water sides. No matching local tag found. | Compare with a stock sea shoreline before reuse. |

No explicit far or do_not_use tag was confirmed for these eight terrain tokens. The script does not inspect embedded road, prefab or model materials. Check un11_min_d, un11_nar_in, their edges and the d_cust_5 depot separately. Do not rerun v3.ps1 as a fix. It still encodes the old selections.

## Files and authoring

| Data | Purpose and checks |
|---|---|
| .scs / loose mod directory | Mounted virtual paths. Resolve overrides in active load order. Keep source assets and backups outside the mounted mod. |
| map/europe.mbd and map/europe/sec… | Map descriptor and sector families. Preserve .base, .aux, .data and any companion files together. Track nodes, item UIDs and cross-sector links. Store 64-bit identifiers as strings when moving through JSON. |
| .sii / .sui | Unit definitions and includes. Follow token references through def/world, city, ferry, company, cargo and prefab definitions. Check duplicates and missing includes. |
| .blend → .pim, .pit, .pic, .pip, .pis, .pia | Authoring scene and applicable intermediate geometry, traits, collision, prefab, skeleton and animation files. Export only the types the asset needs. |
| .pmd, .pmg, .pmc, .ppd | Converted model description, geometry, collision and prefab data. Validate looks, variants, locators, connectivity and collision separately. |
| .mat → .tobj → .dds | Material effect and parameters, texture descriptor and sampling, texture pixels and mipmaps. Follow every slot. Check alpha, colour space, normal map packing, compression, UV scale and file paths against an equivalent asset. |

### Blender, LODs and signs

Use the working Blender 5.1 setup with the unofficial SCS tools and Blender MCP. Preserve 3.6 for legacy tools. The user's 5.3 test failed and 5.2 remains unverified. Check the exact addon build before switching. Use isolated preferences and a disposable scene for imports. Verify the conversion output location before running tools.

1. Match an SCS analogue by function, geometry, viewing distance and texture needs. Import through IO ConverterPIX Wrapper. The buoy test is a local example. Inspect the imported look and variant against the PIT and game view. Log warnings. Use authorized parts or create new geometry.
2. Record dimensions, origin, UV sets, vertex colours, normals, material slots, collision, shadow geometry, LOD references and switch distances. Preserve silhouette and remove unseen details progressively. Investigate baked effects per source LOD. Check popping, shading and night appearance in game.
3. For reflective signs, posts and barriers, start by inspecting a recent equivalent using eut2.retroreflective and its actual flavors. Check headlight return on-axis and off-axis, daylight colour, back faces and rain. Verify the preset in the [SCS shader list](https://modding.scssoft.com/wiki/Documentation/Tools/SCS_Blender_Tools/Supported_shaders) and the installed [Blender Tools](https://github.com/SCSSoftware/BlenderTools) build. Record undocumented effects as observations.
4. In the sign editor inspect board dimensions, mounting, face orientation, text, icons, arrows and margins. Capture the preview and approach at speed. Verify save and reopen in a backed-up test before claiming automation support.

### Companies and validation

For this map keep custom company prefabs underground, detached at every node. Connect surface road ends directly through the site or end the road independently. Keep the company marker and all job points at the actual driving surface. Compare linkage with a manually editable custom company. The company references its base and a native movable example omits the reciprocal slave entry and the native F8 UI map. Check the distance between every job point and its own depot, since a valid UID can still be hundreds of metres off site. Validate the company token and city on the map item separately from permanent definitions, editor files, icons and cargo. Confirm installed cargo.sii includes each cargo .sui. Close the map editor after work unless requested otherwise.

Verify an outgoing connection per port. For South Sand, reversing the Beidao pair to conn.rxx_s_sand.rxx_beidao restored the F8 anchor while retaining both routes. Resolve Cityneo names, artwork and ferry links against the plan. Match cargo to each operation using analogous SCS company in/out definitions. Check city and company tokens, depot prefab, spawn points, trailer clearance, route advisor, ferry arrival and a real delivery. The current logistics cargo set and typeset China Post label are provisional. For this project verify 128 × 32 alpha logos and their MAT/TOBJ/DDS chains with `node verify-companies.mjs`.

## Launch and change control

Use the regular Europe environment with user_map, zzgpt development and Cityneo active. Keep the normal reference mods and record baseline log entries. Use the established launch line.

```text
"<SteamLibrary>\steamapps\common\Euro Truck Simulator 2\bin\win_x64\eurotrucks2.exe" -edit europe -noworkshop -force_mods -64bit -unlimitedlog -rdevice dx11 -mm_pool_size 8192 -mm_max_resource_size 32 -mm_max_tmp_buffers_size 1000 -nointro
```

Steam confirmation succeeded on the interactive desktop. The prompt appeared inside the main Steam window, while the Steam console log showed ShowGameArgs for AppID 227300. Window IDs and coordinates can change. Confirm only a freshly verified Steam dialog for ETS2 with the expected arguments. Recheck foreground owner and button position immediately before clicking Continue. Stop on a mismatch, account prompt or elevation dialog. Keep Steam safeguards enabled.

Before edits, snapshot the current sectors and supporting mod files, verify stable hashes and avoid simultaneous editor and external writes. Use MCP window detection and screenshots before input. Check keyboard layout, focus, console and modal state. Use the documented camera bookmarks. Compare original UIDs, links, sector boundaries and log differences. Run validate-v3.ps1 only against the compatible v3 baseline. Test reload, cab view, mirrors, ferry transitions, night, rain and a trailer trip. Archive evidence and a rollback plan. Never overwrite newer edits with the old v3 snapshot or deploy v3merged wholesale.


