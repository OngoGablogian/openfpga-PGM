# EmDav IGS PGM Type 3 expansion

This build targets the three packed game revisions below. It shares the igspgm platform with the separate Demon Front and Gladiator cores. Keep ROM files under Assets/igspgm/common.

| Game | File | Packed bytes |
| --- | --- | ---: |
| Spectral vs Generation v200 | svg.rom | 74,072,156 |
| The Killing Blade Plus v300 | killbldp.rom | 51,003,484 |
| Happy 6-in-1, 68K v101 / ARM v102CN | happy6.rom | 51,003,484 |

The core selects the protection configuration from the first two bytes of the game image. The SDRAM controller packs each game's graphics and samples into 64 MiB. Some logical tile and mask pages share physical addresses across games. The validated revisions never use both sides of a shared page at the same time. Happy 6 applies a two-stage address permutation during graphics and sample loading.

The Pocket ARM interface currently advances at a maximum of 25 MHz. The original SVG and Killing Blade Plus protection processors nominally exceed 33 MHz. Check gameplay speed, controls and audio on the handheld. The upstream MiSTer release labels Happy 6-in-1 as not working.

## Build and package

Run Build.ps1 from PowerShell with Quartus Prime Lite 23.1std and Cyclone V support installed. After all four timing checks pass, run tools/New-PocketPackage.ps1 with -OutputZip and a new ZIP path. The installable ZIP contains the bitstream, platform definition, core metadata and three game entries.

## Credits

PGM RTL and the game manifest definitions by Martin Donlon and contributors. See vendor/pgm/LICENSE and the original headers for individual components. Analogue Pocket integration by EmDav.
