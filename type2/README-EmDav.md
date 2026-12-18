# IGS PGM Type 2 on Analogue Pocket

This development build uses one FPGA design for six packed game images. DoDonPachi II uses a separate Pocket core entry to set the screen rotation. The other five games use the landscape entry.

| Game | Image | Observed in board simulation |
| --- | --- | --- |
| DoDonPachi II – Bee Storm (World v102) | ddp2.rom | Rotated title screen, PUSH START and two credits |
| Dragon World 2001 (Japan v100) | dw2001.rom | Japanese challenge-mode explanation and two credits |
| Dragon World Pretty Chance (China v110) | dwpc.rom | Beginner/Expert selection and two credits after loading the full game through the APF slot |
| Knights of Valour 2 (v107) | kov2.rom | Chinese title artwork and a credit |
| Knights of Valour 2 Plus – Nine Dragons (v205) | kov2p.rom | Knights of Valour 2 title artwork and two credits |
| Martial Masters (v104, ARM v102 US) | martmast.rom | Player Select, fighter artwork and selection timer |

The original MiSTer release marks Dragon World Pretty Chance and Knights of Valour 2 Plus as not working. For Pretty Chance this port applies the donor BIOS region correction from the upstream reference simulator and releases the 68000 after the protection processor signals that its firmware is ready. Type 2 games have independent ARM scratch and work RAM windows. Pocket gameplay, sound and input still need a physical play test for each game.

The firmware loader accepts only board IDs 13 through 18 with zero flags. Each game entry supplies the length of its packed image. The 64 MiB SDRAM reserves 4 MiB for BIOS tiles and program, 8 MiB for cartridge tiles, 16 MiB for sprite masks and 36 MiB for sprite colours. CRAM0 holds ARM external and internal memory, shared RAM and the 68000 game program. CRAM1 holds game and BIOS audio. This layout accommodates the full 36 MiB of sprite colours and 12 MiB of audio in Martial Masters.

The v0.0.7 test image passed setup and hold timing at four operating corners. Minimum setup slack was +0.777 ns and minimum hold slack was +0.112 ns. All 576 active external-memory pin checks passed. The fitted PSRAM buses retained positive turnaround margins in both directions at every corner.

Build with Quartus Prime Lite 23.1std and Cyclone V support using Build.ps1. It assembles and exports both Pocket orientations after checking four timing corners. The private packed images belong on the card in Assets/igspgm/common. Simulation uses sim/game/Run-Simulation.ps1 and its ROM argument. The simulator models both physical CRAM interfaces as well as calibrated SDRAM and the APF slot request sequence.

Licenses and attribution for the upstream PGM RTL and its dependencies are included under vendor.