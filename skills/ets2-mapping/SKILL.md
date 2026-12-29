---
name: ets2-mapping
description: Plan, edit, diagnose and verify ETS2 maps with the Windows ETS2 editor MCP, native map editor, SCS definitions and optional TruckLib. Use for terrain, roads, coastlines, depots, ferries, satellite alignment and map regression checks.
---

# ETS2 map editing

Start with the user's installed map, mod priority, game version and latest saved sectors. Ask which map only if the workspace and request are ambiguous. Treat examples from the Xisha project as case studies. Read references/east-up.md for the tested editable company flags, ferry direction and orientation corrections. It supersedes older island examples. Read references/field-guide.md before editing. Use references/paint.md for mask encoding and references/terrain.md for native vertex experiments. Read references/coast.md for road, wall and depot examples.

## Protect the user's work

1. Discover the actual game installation, Documents or custom game home, map name and loaded dependencies. List windows and check for unsaved changes before touching files. Rebase on a fresh native save. Never overlay generated sectors on an older copy while the live editor has edits.
2. Snapshot the MBD, affected sectors and companion files, definitions and current log. Record hashes and changed UIDs. Keep practice work separate. Use a new staged directory for each attempt. Guard installs and rollback against intervening changes. Do not distribute the game, extracted assets, user profiles or logs.
3. Check the loaded map and focus before every input. The MCP uses full window pixels including title bar. Double the preview coordinates. Screens can contain overlays. Use screen for DirectX. Verify click results. Use goto for exact repeatable views, WASD for continuity, Space for free camera only after checking mode. Inspect any Steam prompt and match game, arguments and focus before confirming an authorized launch.

## Plan and build

- Trace reference shorelines, travel paths, clearances, building footprints, bare ground and vegetation groups. Register at least two landmarks and check a third. Declare which direction is up. On the supplied east-up project, geographic east is negative Z and north is negative X. A north-up source rotated to east-up maps (dx,dz) to (dz,-dx). Rotate slopes, vectors, quaternions, child items, spawn nodes and bounds too. Recompute sector membership. Keep connected chains together.
- Study a comparable stock area. Inspect actual prefab descriptors, geometry, look, terrain tags and vegetation. Match a compact yard to its measured footprint. Keep hidden custom bases detached and underground when requested. Keep service markers accessible. Match a native custom depot's slave linkage and explicitly test moving its points. Use distinct city/prefab pairs where editor saves collapse duplicate company identities. Check cargo definitions, parking orientation, yard access and trailer clearance.
- Check all ferry data includes, resolved port token, localization, route units, mod precedence and log failures. Compare source and destination roles with a working port. Inspect F8 at multiple zoom levels. A route line alone does not confirm the entrance icon. Check actual travel in game separately.
- Keep the finest mesh near playable edges. Use coarser grids for open sea. Preserve unseen cells and manual edits. Check wheel contact, shoulder height and branch connectivity. Use shared-corner paint and fresh records. Test single-corner repaint, adjacent stroke, undo and native save/reopen on a disposable copy.
- Place shore curves at the water intersection. Check both faces of walls at driver height. Keep terrain inside the cap, avoid stretched diagonals and remove coplanar overlays. Check models at normal LOD. Inspect satellite-sized soil patches, edge variation, shrub groups and grass detail separately.

## Verify

Reopen staged data and compare untouched bytes, topology, masks, company identities and sector links. Recheck live hashes. Load the native editor, compare log differences by UID, inspect overhead and road views and the F8 map. Distinguish file checks, visual checks and actual driving. Report untested behavior and rollback location. Close a clean session you launched when requested. Never discard unsaved work.

