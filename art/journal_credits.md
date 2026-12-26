# Folio House journal and workshop

## Origins

The fern bookplate, illustrated equipment and collection plates, leather tooling, paper, ticket, fasteners, interface drawings, workshop meshes, grip layouts and loupe shader were created for this game by the Codex journal and workshop contributor. No stock model, third-party drawing or font file was imported. The meshes reuse the project's own walnut and hide textures. The journal uses locally available Windows fonts through Godot SystemFont, including Georgia, Segoe UI and, where available, Baskerville Old Face. The title screen credits page reads the engine license directly from Godot. The concept study and review captures are separate from playable content.

## Editing and rebuilding

- Run `tools/journal_art.ps1` in PowerShell with System.Drawing available to rebuild the original C# line art, plates and book textures. See `journal_study.png` and `journal_plateproof.png` for the visual studies. Normal play only needs the imported textures.
- `journal_craft.blend` and `journal_craft.glb` contain the eight measured tools. The arms of the swift rotate separately. Rebuild the source with Blender 4.5 using `--background --factory-startup --python tools/journal_craft.py`. The authoring script uses millimetres and exports metres. After importing the house textures, run Godot 4.7 with `--headless --path game --script ../tools/journal_pack.gd` to pack the GLB and material links into `game/journal/craft.scn`.
- Journal navigation uses arrows, Enter, Esc and clicks. The left and right arrows change tabs. F opens text entry on the catalogue page. Search accepts codes with or without spaces. Confirming a replacement defaults to keeping the existing save. The scanner magnifies real yarn through the lens. Hold the right mouse button during a scanner inspection to lower the optic.

## Review scope

`journal_audit.json` records the GLB reimport with 41,464 triangles across nine meshes and 14 materials, with zero audit errors or warnings. `tools/journal_test.gd` exercises isolated UI input using synthetic profiles and the game's controls, correspondence and tool text. `tools/journal_craft_test.gd` exercises the workbench, carried loads, 65° and 85° tray views, optical magnification, the right-button reveal and portable treatments. Captures prefixed `journal_play_` and `journal_craft_` are isolated Godot test views. These tests do not establish packaged playtime, final frame rate or save integrity. Tray placement uses a footprint calculation at real size. Workshop tools are presentation meshes at the bench and in hand, with interactions handled by the game.

