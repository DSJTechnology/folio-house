# Folio House
*A restoration journal for Windows*

[**Download for Windows x64**](https://github.com/DSJTechnology/folio-house/releases/download/v1.1.0/FolioHouse-Windows.zip) · [Gameplay trailer](https://github.com/DSJTechnology/folio-house/releases/download/v1.1.0/Folio-House-Trailer.mp4) · [Illustrated guide](https://github.com/DSJTechnology/folio-house/releases/download/v1.1.0/Guide.pdf)

![Tidal Atlas in hand at the entrance to Sounding Hall](docs/folio-house.jpg)

Your great-aunt's collection has come back from a flood evacuation. The books are dry, the yarn has rolled under the furniture, and the Tuesday club is still missing its dice. Put the house in order before the neighbours come to visit.

Explore eight rooms, restore 9,984 pieces, match six pairs of needles and answer 24 requests from local readers. Fill one shelf at a time or borrow a trolley, set up a folding table and plan a room around your own filing system.

## Play

1. Download the [Windows ZIP](https://github.com/DSJTechnology/folio-house/releases/download/v1.1.0/FolioHouse-Windows.zip) and extract the whole archive.
2. Open **Windows → Folio House.exe**. Keep the adjacent **Folio House.pck** in place.
3. Choose **Begin restoration** and an empty journal. Look down for the green *Tidal Atlas*. Its first home is A 01, the bottom shelf of case A on the west wall.

| Action | Control |
| --- | --- |
| Walk and look | WASD and mouse |
| Pick up or file | E or left click |
| Inspect and turn | R and mouse |
| Set down | Q |
| Choose what to hold | Tap or hold Tab |
| Open the restoration journal | J |
| Save | F5 |

Version 1.1.0 is an unsigned Windows release candidate. It runs offline and needs a Vulkan-capable GPU. The Windows package includes the illustrated guide, gameplay trailer and an interactive before-and-after album.

## Edit the game

Clone this repository and open [game/project.godot](game/project.godot) in **Godot 4.7.2 stable**. Let the editor import the assets, then press **F5**. The editable game, generated art, source models, audio and tools are included here.

For the Windows export template, use the [complete source bundle](https://github.com/DSJTechnology/folio-house/releases/download/v1.1.0/FolioHouse-Source.zip). Copy its engine folder into the clone, or build directly from the extracted bundle. See the [build instructions](BUILD.md) and [release notes](Release%20notes.txt).

## Save files

The game saves locally. To keep a personal backup, close Folio House and copy the folder below to a private location.

~~~text
%APPDATA%\Godot\app_userdata\Folio House\
~~~

This repository holds the game project. It does not sync playthroughs. Keep personal saves out of public commits.

## Credits

[Production credits](Windows/Credits.txt) · [Godot and third-party notices](Windows/Godot-Notices.txt) · [Versioned releases](https://github.com/DSJTechnology/folio-house/releases)
