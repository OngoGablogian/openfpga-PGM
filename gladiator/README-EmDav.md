# EmDav IGS PolyGame Master — The Gladiator

This Analogue Pocket hardware-test build targets The Gladiator v107. Its core ID is `EmDav.IGSPGMGladiator`. It shares the IGS PolyGame Master platform under Arcade Multi with Demon Front v0.0.4. Each core has its own bitstream, menu entry and ROM filename.

## Install

Use Windows PowerShell to run the installer with the actual Pocket drive letter, the published SHA-256 of the hardware-test ZIP and your packed ROM.

```powershell
.\tools\Install-Gladiator.ps1 -Drive D: -Package 'path\EmDav-IGSPGM-Gladiator-v0.0.5.zip' -PackageSHA256 '<published SHA256>' -Rom 'path\theglad.rom'
```

The installer verifies the ZIP and ROM before staging files on the card and verifies the staged files by reading them back. It skips matching existing files and stops on a conflicting file.

To prepare the ROM from your game and motherboard archives, run the following command. It verifies all 13 chips by CRC32 and checks the packed stream against its SHA-256.

```powershell
.\tools\Pack-Gladiator.ps1 -Game 'path\theglad.zip' -Bios 'path\pgm.zip' -Output 'path\theglad.rom'
```

The expected file is 61,489,244 bytes with SHA-256 `73C3354D17D5C0B40EF9C82B1ED63944A1D36FD7CB10AB7F13334642296EC006`.

## Pocket test

Eject the card after installation. Open IGS PolyGame Master under Arcade Multi, select the Gladiator core, and launch The Gladiator. Check for the title or attract sequence, then use Select to insert a coin and Start to begin. Check character movement, attack buttons and sound during play.

## Build

Run `.\Build.ps1` with Quartus Prime Lite 23.1std and Cyclone V device support. The target is the Pocket 5CEBA4F23C8. The build exports the bit-reversed bitstream to `dist/Cores/EmDav.IGSPGMGladiator` after four timing checks. Run `.\tools\New-PocketPackage.ps1 -OutputZip .\EmDav-IGSPGM-Gladiator-v0.0.5.zip` to produce the install archive.

## Sources

- PGM board, graphics, audio, protection RTL, and game manifest: [Martin Donlon and contributors, MiSTer-devel/Arcade-IGSPGM_MiSTer](https://github.com/MiSTer-devel/Arcade-IGSPGM_MiSTer/tree/6f757e42779a93e940134018c25f08aafaf95b93). See `vendor/pgm/LICENSE`, individual headers and third-party licenses.
- Pocket integration: EmDav. The Analogue Pocket Framework sources retain their original headers and terms. FPGA-vendor-generated PLL and IO files retain their notices.

