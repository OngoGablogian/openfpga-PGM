# EmDav IGS PGM Classic for Analogue Pocket

The Classic profile supports Oriental Legend, Dragon World 3, Dragon World 3 EX and The Killing Blade. A fifth selector starts the PGM motherboard BIOS by itself. See the per-component license notices in the source tree.

## Build and verify

Run `.\Build.ps1` with Quartus Prime Lite 23.1std and Cyclone V device support. The target is the Pocket's 5CEBA4F23C8. The script fits, assembles, checks four timing corners, and writes the reversed FPGA image to `classic-release/Cores/EmDav.IGSPGMClassic/bitstream.rbf_r`. The `-ExportExistingFit` option reuses a previously assembled fit after checking the saved timing reports.

Run the two external-memory checks from this directory before packaging:

```powershell
.\tools\async-io\Test-AsyncPinPaths.ps1 -Tree (Get-Location).Path -Profile classic
.\tools\async-io\Test-TurnPins.ps1 -Tree (Get-Location).Path -Profile classic -Guarded
.\tools\New-ClassicPackage.ps1 -OutputZip .\EmDav-IGSPGM-Classic-v0.1.1.zip
```

The ROM-free installable ZIP contains the `Assets`, `Cores` and `Platforms` entries. Each selector refers to its corresponding user's packed ROM under `Assets/igspgm/common`.

The 0.1.1 source registers PSRAM output enable to leave a full bus-clock turnaround interval, corrects the RTC divider and uses a 506/747 fractional audio clock divider. Physical handheld play testing is a separate step after successful static timing analysis.