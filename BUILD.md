# Building Folio House 1.1.0 for Windows

Folio House uses **Godot 4.7.2-stable**, GDScript, Forward+ and Jolt. The source includes the playable artwork, rooms, audio, starting layouts and Windows x64 release template. A normal build needs the standard Godot editor. The optional generators use separate tools, including Python and Blender.

**Using a Git clone?** Open `game/project.godot` directly for editor play. To use the Windows export preset, copy `engine/windows_release_x86_64.exe` from the [versioned source ZIP](https://github.com/DSJTechnology/folio-house/releases/download/v1.1.0/FolioHouse-Source.zip) into the same path in your clone. This large binary is distributed as a release asset.

## Open the project

1. Extract the source archive to a writable folder. Run PowerShell from the folder containing this file, `game`, `tools`, `engine` and `art`.
2. Get the standard Windows x86_64 editor for **4.7.2-stable** from the [Godot archive](https://godotengine.org/download/archive/). Extract **both** editor executables into `engine`. The small console launcher needs its neighbouring GUI executable.
3. Keep the supplied release template in place and check that the extracted tree matches this layout.

```text
engine/
    Godot_v4.7.2-stable_win64.exe
    Godot_v4.7.2-stable_win64_console.exe
    windows_release_x86_64.exe
game/
    project.godot
    export_presets.cfg
    main.tscn
```

Launch the GUI executable. In the Project Manager, import [game/project.godot](game/project.godot). Wait for the first asset import, then press **F5**. The editor generates `game/.godot` locally. Keep the supplied `.import` and `.uid` files with their sources. To open the project directly from PowerShell, run `& '.\engine\Godot_v4.7.2-stable_win64_console.exe' --path game --editor`.

The main scene intentionally contains one scripted node. [main.gd](game/main.gd) builds the house, player, collection and journal at runtime. Use the **Remote** scene tree during play to inspect them. One unit is one metre, with Y up and north along −Z.

## Export the release

Close any running copy of the destination game. These commands perform a fresh import pass, create the destination and run the preset in [export_presets.cfg](game/export_presets.cfg). They also work without opening the graphical editor first.

```powershell
$godot = (Resolve-Path '.\engine\Godot_v4.7.2-stable_win64_console.exe').Path
$build = New-Item -ItemType Directory -Force -Path '.\build'
$exe = Join-Path $build.FullName 'Folio House.exe'
& $godot --headless --path game --import
if ($LASTEXITCODE -ne 0) { throw 'Asset import failed' }
& $godot --headless --path game --export-release 'Windows Desktop' $exe
if ($LASTEXITCODE -ne 0) { throw 'Windows export failed' }
Get-Item -LiteralPath $exe, (Join-Path $build.FullName 'Folio House.pck')
```

Alternatively, create the `build` folder and use **Project → Export → Windows Desktop → Export Project**. Clear **Export With Debug**. Only the release template is bundled. Its preset path is `../engine/windows_release_x86_64.exe`, relative to `game`. If you need to replace it, use the same file from the official matching Godot export templates.

Keep **Folio House.exe** and **Folio House.pck** together. Launch the EXE to check the title screen and start a new profile. Keep `Windows/Credits.txt` and `Windows/Godot-Notices.txt` with the distribution. The preset leaves the executable unsigned and keeps its PCK external. Preserve the `*.pile` inclusion filter so the pack contains `layout/room0.pile` through `room7.pile`.

## Where to edit

These paths are relative to `game/`, which Godot calls `res://`.

| Area | Entry points |
| --- | --- |
| First-person play | `main.gd` handles movement, targeting, the hand, inscriptions, progression, travel and the ending. `deeds.gd` supplies room names, correspondence, maps and save helpers. |
| Storage | `stock.gd` manages item identities, rows, filing, loose bodies and snapshots. `fittings.gd` builds interactive cabinets. `salvage.gd` checks reachability. |
| Collection | `collection.gd` creates records and manages instances. `collection/` contains geometry, copy, shaders and prints. `keepsakes.gd` places bookends and ornaments. `specimen.gd` renders inspection models into catalogue portraits. |
| Interiors | `house.gd` loads `house/hall0.res` through `hall7.res` and lights the room. `house/dressing.gd` adds the fitted decorations. `passage.gd` uses `passage/cloister.res` for the Link Gallery. |
| Equipment | `craft.gd` shows workshop tools. `carriers.gd` and `baskets.gd` handle the basket and case. `trestle.gd` supplies the folding table. `needles.gd` and `needles/` supply the Dye Loft pairs and roll. |
| Journal | `journal.gd` draws the interface. `register.gd` lists sets and series. `fragments.gd` tracks hidden slips. `post.gd` defines 24 requests and replies, and `postbox.gd` presents the letters and pins. |
| Audio | `sound.gd` mixes the effects, ambience and music from `foley/`. |

Keep the identifiers of the 9,984 main pieces stable. Existing saves and the 102 pieces named in Visitors’ post depend on them. The 12 extra needles have separate state. Changing a row assignment should preserve the identity of its set.

Editor runs and exported copies share `%APPDATA%\Godot\app_userdata\Folio House\`, called `user://` below. The three slots are `folio0.sav` through `folio2.sav`. Settings and free-play access live in `keeper.bin`. Back up this folder, including the `.previous` copies, before changing save formats or item order.

## Check the source

Use the same PowerShell session as the export and run from the source root. Create the local review folder before running the checks.

```powershell
New-Item -ItemType Directory -Force -Path '.\review' | Out-Null
& $godot --headless --path game --script ../tools/collection_audit.gd
& $godot --headless --path game --fixed-fps 60 --script ../tools/collection_drop.gd
& $godot --headless --path game --script ../tools/passage_review.gd
& $godot --headless --path game --script ../tools/salvage_check.gd
& $godot --headless --path game --fixed-fps 60 --script ../tools/mail_audit.gd
& $godot --headless --path game --fixed-fps 60 --script ../tools/needles_probe.gd
```

Inspect the console for catalogue, die contact, gallery clearance, item recovery and needle errors. `review/letters11.txt` records the mail audit. Check all 24 letters against the campaign and free-play layouts. For a visual check of portraits and binding detail, run these two scripts with the renderer enabled.

```powershell
$review = (Resolve-Path '.\review').Path
& $godot --path game --script ../tools/specimen_test.gd '--' $review quick
& $godot --path game --script ../tools/print_detail_view.gd '--' $review bindings11 quick
```

## Check the Windows executable

Run one command at a time. Let the window close before starting the next check. The word after the test name is an output tag. Use fresh tags when repeating tests, particularly `first_key`. Tests use `user://tests/` for profiles and `user://proofs/` for reports, traces and pictures. Most visual checks name files with the tag followed by a dash and a shot label.

```powershell
& $exe '--' --folio-test visit_return reader11 | Out-Host
& $exe '--' --folio-test lists lists11 reader11 | Out-Host
& $exe '--' --folio-test cards cards11 | Out-Host
& $exe '--' --folio-test exchange exchange11 | Out-Host
& $exe '--' --folio-test trestle_test table11 | Out-Host
& $exe '--' --folio-test pairs pairs11 | Out-Host
& $exe '--' --folio-test mail mail11 | Out-Host
& $exe '--' --folio-test link doors11 | Out-Host
& $exe '--' --folio-test journey finish11 | Out-Host
& $exe --headless --fixed-fps 60 '--' --folio-test actions actions11 | Out-Host
& $exe --fixed-fps 60 '--' --folio-test first_key keycheck11 | Out-Host
& $exe '--' --folio-test frame timing11 | Out-Host
```

| Check | What to inspect |
| --- | --- |
| `visit_return` and `lists` | Inspection, Finds, filing, the saved pin and catalogue filters. `lists` copies Volume I from the last argument, here `reader11`. To check migration, supply an existing 1.0 test tag there. |
| `cards` and `exchange` | Stack selection by number and wheel, cancellation, hand order on reload, refusal of unlike rows, confirmation and reassignment. |
| `trestle_test` and `pairs` | Folding table placement, its three pads and packing. In the Dye Loft, test right and wrong sleeves and the saved pairs. |
| `mail` and `link` | Letter links, replies and pins. Check doors, a locked destination and the return journey. |
| `journey` | Inspect `finish11/journey.json` for eight rooms, an empty `errors` array, `ending` true and `unique` equal to 9984. Compare `room0-before.jpg` and `room0-after.jpg` through room 7. The test files by code, bypassing walking and aiming. It refreshes `user://tests/mechanics/folio0.sav` and `penultimate.sav` for later captures. |
| `actions` and `first_key` | The accelerated interaction test sets player positions. The continuous first-key test reads object state to plan keyboard and mouse inputs, files 20 pieces and travels to the second room. |
| `frame` | In `timing11.json` check the device, resolution, mean FPS and frame-time percentiles. Run at 1920 × 1080 with VSync off. Leave fixed FPS and movie recording off for timing. |

Some scripted checks set up inventory, progression or camera positions. They cannot establish human play time or guarantee performance on other PCs. Edit the drivers in `tools/` and run `python tools/publish_checks.py` to refresh `game/checks/` before importing and exporting again. See [DIRECTION.md](DIRECTION.md) for design intent.

## Capture gameplay

After the `journey` run, record individual takes using the Windows executable. The 1.1 capture tags end in `11`. Allow disk space for large AVI files. These examples assume the `review` folder already exists.

```powershell
& $exe --resolution 1600x900 --fixed-fps 30 --write-movie '.\review\keeper11.avi' '--' --folio-test film keeper11 main | Out-Host
& $exe --resolution 1600x900 --fixed-fps 30 --write-movie '.\review\atlas11.avi' '--' --folio-test film atlas11 main trailer | Out-Host
& $exe --resolution 1600x900 --fixed-fps 60 --write-movie '.\review\woolkey11.avi' '--' --folio-test first_key woolkey11 | Out-Host
```

`keeper11` records the opening with music. `atlas11` uses the same route with the score turned down for trailer mixing. `woolkey11` records a fresh first-key run. [film.gd](tools/film.gd) contains the other takes, including staged close-ups and visits using the completed profile. The matched room views come from `user://proofs/finish11/`. [trailer.py](tools/trailer.py) contains the edit. It needs the full set of encoded takes and matched photographs. Raw gameplay recordings are outside the source archive.

## Regenerate selected assets

These steps are optional. The source contains the finished resources. The generators overwrite their outputs. Use the source root as the working directory. The art tools were developed with Python 3.13, NumPy, Pillow, SciPy and the Windows Georgia typefaces. Reimport changed PNGs before packing resources that use them. Repeat the import and export after any changes.

### Book printing

Run the first two programs for titles, covers and shelf prints. Keep `game/collection/copy.gd` and the `type_0.png` through `type_7.png` sheets together. The last two commands draw and pack the three-ink illustrations from `review/prints/` into `binding_blocks.res` and `binding_finishes.res`.

```powershell
python tools/collection_print.py
python tools/collection_keepers.py
python tools/print_detail_blocks.py
& $godot --headless --path game --script ../tools/print_detail_pack.gd
```

### Architecture and room decoration

`tools/house_bake.py` supplies the shared joinery. Regenerate materials and glazing first if they changed. For a partial rebuild, pass the same zero-based room numbers to the wing generator and its packer.

```powershell
python tools/house_materials.py
python tools/house_glazing.py
& $godot --headless --path game --import
python tools/house_wings.py 0 1 2 3 4 5 6 7
& $godot --headless --path game --script ../tools/house_pack.gd '--' 0 1 2 3 4 5 6 7
python tools/dressing_prints.py
python tools/dressing_woven.py
python tools/dressing_bake.py
& $godot --headless --path game --script ../tools/dressing_pack.gd
```

The second group produces one `dressing_kit` mesh per room and the shared `dressing_prints.res` sheet. Rooms 2 and 3 also use `dressing_woven.res` for the textiles, pennants and inlays. For those two rooms alone, append `2 3` to the dressing bake and `'--' 2 3` to the dressing pack. This reuses the existing main sheet. [Dressing notes](tools/dressing_notes.md) gives the camera positions for visual comparisons.

### Knitting needles

```powershell
python tools/needles_build.py
& $godot --headless --path game --script ../tools/needles_pack.gd
& $godot --headless --path game --fixed-fps 60 --script ../tools/needles_probe.gd
```

The six designs in `game/needles/0.res` through `5.res` appear twice each. Keep them with `roll.res`, `print.res` and `linen.res`. Rerun `pairs` on the new export to check the gauges and placement in play.

### Other sources

| Asset | Rebuild path |
| --- | --- |
| Link Gallery and containers | Run `python tools/passage_bake.py` then `& $godot --headless --path game --script ../tools/passage_pack.gd`. The equivalent pair for the basket and case is `baskets_bake.py` and `baskets_pack.gd`. |
| Journal and workbench | `tools/journal_art.ps1` uses PowerShell and System.Drawing. With Blender 4.5, run `blender --background --factory-startup --python tools/journal_craft.py`. Run `& $godot --headless --path game --script ../tools/journal_pack.gd` to pack `art/journal_craft.glb`. |
| Desktop artwork | `python tools/bookplate.py --proof` builds the icon set in `art/`. Copy the resulting `Folio.ico` and `Folio.png` into `game/` to adopt the changes. |
| Sound | With FFmpeg on PATH, run `python tools/mix.py` to cut and mix the OpenAI Sound recordings from `recordings/` into `game/foley/`. See [Credits](Windows/Credits.txt) for production sources. |

## Rebuild the starting piles

If a room’s collision geometry, item dimensions or ordering changes, rebuild its starting transforms. For example, `& $godot --headless --path game --fixed-fps 60 --script ../tools/settle.gd -- 0` overwrites `game/layout/room0.pile`. Check the resulting pile from a fresh slot and rerun the access and campaign checks.

### Free-play starting positions

Each room also has three settled layouts under `game/layout/`, named `room0_v1.pile` through `room7_v3.pile`. On first entry a free-play profile selects one by seed and exchanges items of identical shape and size. Subsequent visits use the saved arrangement.

After changing a room, regenerate and check its three variants. Replace the final `0` with any list of room indices, or omit it to process all eight rooms.

```powershell
& $godot --headless --fixed-fps 60 --path game --script ../tools/free_layouts.gd -- 0
& $godot --headless --fixed-fps 60 --path game --script ../tools/free_layouts.gd -- verify 0
```

The first pass runs Jolt until the piles settle and retries unacceptable seeds. The Dye Loft adds rolling resistance to slow yarn bundles after 20 simulated seconds during generation. The second pass checks that each layout loads through the game's free-play code with no objects initially active. Both passes test pickup sight lines, reachable positions and access to the storage rows. Look for `failed=0` in each summary.
