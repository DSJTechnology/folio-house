# Folio House collection art

The collection and shelf ornaments were authored for this project by the Folio House production team with Codex. The models, mesh generators, shader code, line engravings, map, colour recipes, fictional publisher names and editorial word lists in this module are original project work. The globe uses a hand-plotted decorative coastline. The map is approximate.

## Art and sources

| Content | Editable source |
| --- | --- |
| Printed titles, authors, bindings, relief illustrations, fibre stock and set names | `tools/collection_print.py`, `game/collection.gd`, `game/collection/copy.gd` |
| Carved cases, sewn spines, recessed leaves, die geometry, winding profiles and fibre detail | `game/collection/cut.gd`, `book.gdshader`, `yarn.gdshader` and `die.gdshader` |
| The printed and globe textures, themed shelf sculptures and brass bookends | `tools/collection_keepers.py`, `game/keepsakes.gd`, `game/collection/objets.gd` and `memento.gdshader` |
| First illustrated studies | `tools/collection_study.py`, `tools/collection_keepers.py`, `art/collection_plate.png` and `art/collection_keepers.png` |

Printed titles, numbers and labels were typeset in Windows Georgia regular, bold and italic, using the fonts installed on the production workstation. Only rasterized print artwork is included in this module. No font binaries, external models, photos, scans, commercial assets or paid services were used for it. The names and catalogue records are fictional, with possible coincidental overlaps. No text from real publications was imported.

Python 3.13, Pillow 13.0 and NumPy 2.5.5 were used offline to make artwork. They are unnecessary for play. Rebuilding the masks on a Windows art workstation requires Pillow, NumPy and Georgia. Run `python tools/collection_print.py` and `python tools/collection_keepers.py` from the project folder. The first script replaces the type, engraving, numeral and finish masks plus the generated copy table. The second replaces the printed keepsakes, nautical chart and related study. Reimport the project in Godot after any change. Runtime reads the supplied raster art directly.

## Runtime notes

Book dimensions use metres, in thickness, height and depth order. The spine points along local +Z and the front board along +X. The same metadata controls the editor artwork lookup, the instanced copy and its held version. Twenty books form a series, seven dye shades a lot and seven polyhedra a set. The high reserve volumes are decorative. They share the type masks and use a cheaper mesh. Wound yarn has separate world and held meshes. Book repair and rewinding change the visible condition through the item data. Clear resin and hourglass glass use transparency, without physical ray tracing.

Cabinet furniture uses `setup(rows, room)` once and `refresh(row, used_width)` on each arrangement. Width includes gaps. The fitted C-scroll bracket follows the run. Completing a book row displays a themed keepsake and sometimes a matching print. Taking a volume out removes the completion display. These shelf fittings are decoration and have no individual inventory state. Their positions derive from the shelf contents on load.

## Validation

- `art/collection_audit.txt` covers the generator's upper limits of 1,920 books, 420 yarn bundles and 224 dice per room. Actual campaign counts are set by the game. The generator check includes repeatability, unique titles within each room, set membership, physical dimensions, shelf clearance, mesh winding and die marks.
- `art/collection_drop_final.txt` records 35 rotating dice over 360 Jolt frames. All settled to sleep, with a maximum measured contact penetration of 0.663 mm at the tested 0.45 mm engine setting.
- `art/collection_shelfcheck.txt` covers 96 complete sample rows for each of eight room themes in Vulkan, including bounding boxes and clearing them in mixed order. A headless renderer cannot read back MultiMesh transforms for this check.
- `art/collection_proofs` contains isolated model reviews rendered in Godot, with deliberate close framing and separated objects. These are art proofs. Campaign captures and packaged-game performance are recorded separately.

Use the Godot 4.7.2 console executable with `--path game --script` followed by the absolute path of `tools/collection_audit.gd`, `collection_drop.gd`, `collection_shelfcheck.gd` or `collection_lens.gd`. For the drop test add `--fixed-fps 60`. The lens script accepts `-- book`, `-- spines`, `-- yarn`, `-- label`, `-- hank`, `-- dice`, `-- resin`, `-- keepsakes`, `-- complete` or `-- stress`. It saves the selected proof in `art/collection_proofs`.

