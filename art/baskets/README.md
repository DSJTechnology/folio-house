# Folio House handwork accessories

Both models and their surface patterns are original procedural work for this game. The case and basket share a gold fern, walnut, leather and brass. The floral print on the gathered basket lining is generated in the same workshop file as the joinery. No third-party artwork or fonts are used. The supplied native meshes include multiple levels of detail. The script adds four surfaces for the basket, three for the case body and three for the hinged lid.

## In the game

Instantiate game/baskets.gd and call `build(true)` for willow or `build(false)` for the case. Both rest on their bottom face at local Y zero, with the presentation side toward +Z. The caller owns the collision and any contents. The meshes include no duplicate yarn or dice. Dimensions below are in metres.

* The basket spans .418 including brass end knobs. Inside the cloth rim, the opening measures approximately .354 by .242. The padded floor is at .024 and the upper lip reaches .179. The rolled handle sweeps behind the opening and the needles reach .359. Keep the needle sleeve at X −.12, Z −.034 clear when filling.
* The case body is .296 wide by .176 deep and .062 tall before fittings. The velvet floor is at .019 and the clear interior measures about .259 by .140. The lid is a separate mesh and rotates about local X at (0, .062, −.088). Its open angle is −1.85 radians and closed angle is zero.
* The still-life previews in this directory check how the assets read in the room lighting. Sample views use the production collection meshes with manually posed contents to check the fit. The previews are independent of the user's progress and gameplay.

## Rebuilding

Run in the FolioHouse directory with Python, NumPy, Pillow and the same Godot console build used for the architectural workshop. The native resources reference the existing walnut and hide maps in game/house. Rebuilding only the accessories does not require rebaking the rooms. The intermediate .bin files and cambric.png are regenerable.

```powershell
$godot = Resolve-Path './engine/Godot_v4.7.2-stable_win64_console.exe'
python tools/baskets_bake.py
& $godot --headless --path game --script ../tools/baskets_pack.gd
& $godot --path game --position 100,100 --resolution 1120x630 --script ../tools/baskets_preview.gd -- 0
& $godot --path game --position 100,100 --resolution 1120x630 --script ../tools/baskets_preview.gd -- 2 samples
& $godot --path game --position 100,100 --resolution 1120x630 --script ../tools/baskets_preview.gd -- 3 samples
```
