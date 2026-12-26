# Architectural fittings and prints

Each wing has one static mesh of window treatments, decorative joinery, furniture fittings, fine brasswork, horticulture and art. The shared 2048 × 2048 atlas contains four coastal landscapes, four botanical plates, two charts, a stationery design, ceramic decoration and four brocades. The artwork, geometry and placements are defined in the Python sources. The plate and letter text use Georgia and Georgia Italic rasterized on Windows. No font files are included by this generator.

The glasshouse and games salon share a second 2048 × 2048 sheet. It contains an embroidered regatta, a woven lozenge pattern, four chess crests and a circular marquetry design. The three pulley racks, hanging hanks, silk shades, ceiling hangings and inlaid floor panels are fixed decorative features. Neither the hanks on the high drying frames nor the chess decorations are loose stock.

## Rebuilding

Run from the source root with Python 3, NumPy, SciPy, Pillow and Windows Georgia installed. The regular project textures must already be imported. Adjust the Godot binary path for your installation.

```powershell
python -B tools/dressing_prints.py
python -B tools/dressing_woven.py
python -B tools/dressing_bake.py
godot --headless --path game --script ../tools/dressing_pack.gd
```

For a single wing, add its zero-based number after the Python bake command and pass the same number after `--` on the packaging command. The intermediate PNG and binary meshes in `tools/dressing_work` can be regenerated. Ship the resources under `game/house`. No runtime imports or composition scripts are needed.

For a partial rebuild of the glasshouse and salon, pass `2 3` after the bake command and `-- 2 3` after the pack command. Partial rebuilds reuse the main atlas when it exists. A complete rebuild refreshes both sheets.

## Visual checks

Use the following sequence from the source root. The review camera renders the production house, light rig and initial stock from fixed positions. The first command hides only the new fittings. These are geometry comparisons with a review camera, independent of the restoration progress and gameplay tests.

```powershell
godot --path game --resolution 1120x630 --script ../tools/dressing_preview.gd -- before 0,1,2,3,4,5,6,7 0 1 3
godot --path game --resolution 1120x630 --script ../tools/dressing_preview.gd -- after 0,1,2,3,4,5,6,7 0 1 3
python -B tools/dressing_sheet.py before,after 0,1,2,3,4,5,6,7 0,1 480 comparison
```

Shots 0 and 1 cover the entrance and the far end at eye level. Additional camera positions are specific to individual rooms. Use 4 for the textile canopy, 8 for the fireplace annex, 10 for the observatory quadrant and 13 for the great hall vault.

