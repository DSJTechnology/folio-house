# Folio House architectural workshop

The eight interiors, joinery, rose window, furniture, curtains of foliage, stationary equipment, observatory, exterior garden, tile, timber, plaster, hide, carpets and fire and night shaders are original procedural artwork for Folio House, generated here by the Codex architecture contributor. No downloaded models, textures, commercial products, stock assets or third-party art packs are included. The two design studies use the local Windows Georgia font for rasterized notes. No font file is bundled.

## Coordinates

The player looks north along −Z. One unit is one metre with Y up and +Z out of the front of a cabinet. Main interior surfaces are at X ±6.5 and Z ±9.5. The usable gallery level is Y 3.2. The east stair rises north, except in the fireplace wing where it rises south. The southwest and northeast sides are connected by a southern gallery in rooms 0 and 1, a northern crossing in 5 and both returns in 7. Enter room 3’s fireside annex from the east, room 4’s chart office through the north arch, room 5’s reading alcove from the upper west gallery, and room 6’s strongroom through its open circular door.

Furniture blocking uses simple boxes and stair ramps. Hero fittings, sorting stock and audio have their own scripts. Wall-bound book runs, sample hanks, games, clocks and small furnishings are decorative. Lamps, moving firelight and dust operate independently of the stock.

## Editable sources

Godot reads the native PackedScene resources in game/house without external programs. The Python files recreate geometry and source texture maps, then house_pack.gd converts the temporary binary arrays into native Godot resources. These scripts use local Python 3.13, NumPy 2.5.5, Pillow 13.0.0 and SciPy 1.18.1 as authoring tools. Their packages are not part of the game and can be installed into a separate environment. The version used for the game was Godot 4.7.2, Forward+.

Run the following in PowerShell from the FolioHouse root with the console edition of Godot at the chosen path. The art studies and material generation are optional unless editing those particular sources. To regenerate geometry for an individual room, pass only that room number to the last two commands.

```powershell
$godot = Resolve-Path './engine/Godot_v4.7.2-stable_win64_console.exe'
python tools/house_sketch.py
python tools/house_materials.py
python tools/house_glazing.py
& $godot --headless --path game --import
python tools/house_wings.py 0 1 2 3 4 5 6 7
& $godot --headless --path game --script ../tools/house_pack.gd -- 0 1 2 3 4 5 6 7
```

The armchairs, turning profiles, staircases and reserved shelving share code in tools/house_bake.py. The other wings extend that kit in tools/house_wings.py. The temporary hall*.bin files in this directory are regenerable and excluded from delivery. The art pipeline groups surfaces by finish and location, generates their UVs, tangents and normals, then serializes the mesh, collision data, lights and centerlines for reserved books.

## Review evidence

Joinery.png and Wings.png are the original design sheets. The eight draftN-0.png images are actual in-engine art-review views with empty interactive cases, drawn through tools/house_preview.gd. They exclude loose stock and the player HUD. The remaining draft images are working angles from art production, including early variants. The release team maintains the full-game captures separately.

The clearance.txt report uses the player capsule at 1,744 sample points. All 936 bay approaches and 808 ladder stops were clear of architecture in this isolated test. The scripts exclude loose stock. The walkN.txt logs contain fixed-step movement with the same capsule, acceleration, gravity, slope limit and snap length as the player. The recorded avatar climbed and returned from every west gallery, including room 5’s side study, and walked into and out of all four adjoining rooms. Room 2 is single-level with no enclosed annex. One combined, uncapped multi-room test logged a temporary Jolt job-pool warning. All individual scene reruns completed without warnings or blocked steps. These are geometry tests separate from the full campaign.

```powershell
& $godot --headless --path game --script ../tools/house_clearance.gd
foreach ($r in 0,1,3,4,5,6,7) {
    & $godot --headless --fixed-fps 60 --path game --script ../tools/house_walk.gd -- $r
}
& $godot --path game --resolution 1120x630 --script ../tools/house_preview.gd -- 7 0 2 3
```

