# EmDav IGS PolyGame Master for Analogue Pocket

Development target: Demon Front v105. This checkout specializes the PGM core for this cartridge. Other PGM games need their own memory layout and testing. The upstream game's status on MiSTer is independent of validation of this Pocket port.

## Build

Run `.\Build.ps1` in Windows PowerShell using Quartus Prime Lite 23.1std with Cyclone V device support. Use `-QuartusBin <path>` for a different installation. The build targets the Pocket 5CEBA4F23C8 and writes the byte-reversed output under `dist/Cores/EmDav.IGSPGM` after checking the reported slack. Hardware test results and other outstanding checks are recorded separately.

## Prepare game data

Use `.\tools\Pack-DemonFront.ps1 -Game 'path\dmnfrnt.zip' -Bios 'path\pgm.zip' -Output 'path\dmnfrnt.rom'`. The packer matches individual chips by CRC and constructs the load stream from the included MiSTer manifest. Add `-VerifyOnly` to check the inputs without writing a ROM. Keep the resulting file at `Assets/igspgm/common/dmnfrnt.rom` for hardware testing. The game and motherboard ROMs are user-supplied.

## Simulator and hardware test

See [the simulation instructions](sim/game/README.md) to run the Pocket board in Verilator using your packed ROM. The simulator can capture frames and send coin and start inputs. The physical Pocket test uses Select for coin, Start for one player, and the A, B, X and Y buttons for the four PGM action inputs.

After building successfully, create the hardware test archive with `.\tools\New-PocketPackage.ps1 -OutputZip .\EmDav-IGSPGM-v0.0.4.zip`. The script verifies the FPGA target, fit, timing and bitstream before printing the ZIP checksum. With the Pocket card mounted, install the package and your private ROM using the actual drive letter.

```powershell
$zipHash = ((Get-Content .\EmDav-IGSPGM-v0.0.4.zip.sha256) -split '\s+')[0]
.\tools\Install-PocketTest.ps1 -Drive D: -Package .\EmDav-IGSPGM-v0.0.4.zip -PackageSHA256 $zipHash -Rom 'path\dmnfrnt.rom'
```

To upgrade an existing v0.0.3 installation, add `-UpgradeFromV003` (use `-UpgradeFromV002` or `-UpgradeFromV001` for earlier releases) to the install command. The installer verifies the existing files and prints the card folder where it saved the original versions. To restore the previous release, invoke the installer with that original ZIP, its SHA256, the same drive and ROM arguments, and the corresponding `-RestoreV003From`, `-RestoreV002From` or `-RestoreV001From` option with the printed backup path.

Eject the card after verification, then open IGS PolyGame Master in the Arcade Multi category and select Demon Front.

## Sources

- PGM board, graphics, audio, protection RTL, and game manifest: [Martin Donlon and contributors, MiSTer-devel/Arcade-IGSPGM_MiSTer](https://github.com/MiSTer-devel/Arcade-IGSPGM_MiSTer/tree/6f757e42779a93e940134018c25f08aafaf95b93). See `vendor/pgm/LICENSE`, individual headers and third-party licenses.
- Pocket integration: EmDav. The Analogue Pocket Framework sources retain their original headers and terms. FPGA-vendor-generated PLL and IO files retain their notices.

