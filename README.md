# IGS PolyGame Master cores for Analogue Pocket (work in progress)

The start of merging EmDav's remaining IGS PolyGame Master Pocket cores into one core with several bitstreams, with the same features as [PGMCave](https://github.com/OngoGablogian/openfpga-PGMCave). The CAVE games and DoDonPachi II - Bee Storm stay in PGMCave.

## Step 1: baseline builds

Each folder holds one of EmDav's cores exactly as released (his `src` and `vendor` folders, plus `tools/Check-Corner.tcl`), so the workflow can measure how much logic, RAM and timing margin each one leaves:

| Folder | EmDav core | Version | Games |
|---|---|---|---|
| `type1` | PGM Type 1 | 0.0.2 | Knights of Valour Super Heroes, Photo Y2K, Puzzli 2, Puzzle Star |
| `classic` | IGS PGM Classic | 0.1.1 | Oriental Legend, Dragon World 3 / 3 EX, The Killing Blade, PGM BIOS |
| `type2` | IGS PGM Type 2 | 0.0.7 | Knights of Valour 2 (Plus), Martial Masters, Dragon World 2001, Dragon World Pretty Chance |
| `type3` | IGS PGM Type 3 | 0.1.0 | Spectral vs Generation, The Killing Blade Plus, Happy 6-in-1 |
| `gladiator` | IGS PGM Gladiator | 0.0.6 | The Gladiator |
| `demonfront` | IGS PGM | 0.0.4 | Demon Front |

`.github/workflows/baseline.yml` builds all six in parallel, the same way PGMCave is built (`tools/ci-build.sh`, `tools/finish_build.py`): map, fit, a timing check per corner (retrying the fit with other seeds if timing fails), then the bitstream. The **summary** job adds a table of each bitstream's logic, RAM blocks, DSP blocks and worst setup and hold margins to the run's page (also as the `baseline-summary` artifact). The Quartus reports and bitstreams are uploaded as artifacts.

### Building with GitHub Actions

As for PGMCave: the workflow installs Quartus Prime Lite 23.1 from a release in your private `quartus-installers` repo, so this repo needs the same `QUARTUS_REPO_TOKEN` secret (Settings → Secrets and variables → Actions). The first run installs Quartus and caches it for later runs.

## Credits

Pocket ports by EmDav (credits: EmDav and wolf). The PGM hardware, protection logic and game manifests come from Martin Donlon and the contributors to the [IGS PGM MiSTer core](https://github.com/MiSTer-devel/Arcade-IGSPGM_MiSTer). Each folder's `README-EmDav.md` is EmDav's original README for that core. The upstream PGM RTL is GPL version 2 or later: see `LICENSE` and `vendor/pgm/LICENSE` in each folder.
