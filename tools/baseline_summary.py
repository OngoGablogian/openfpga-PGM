#!/usr/bin/env python3
"""Summarise the baseline builds as a Markdown table: logic, registers, RAM
blocks, DSP blocks and the worst timing margins of each bitstream, from the
quartus-reports-<folder> artifacts downloaded into one directory:
    python3 tools/baseline_summary.py reports/ > summary.md"""

import glob
import os
import re
import sys

ORDER = ("type1", "classic", "type2", "type3", "gladiator", "demonfront")


def field(text, label):
    m = re.search(r"(?m)^%s\s*:\s*(.+)$" % re.escape(label), text)
    return m.group(1).strip() if m else "?"


def worst(folder):
    """Smallest slack per check (setup, hold, ...) over all four corners."""
    best = {}
    for path in glob.glob(os.path.join(folder, "*.tsv")):
        with open(path, encoding="utf-8", errors="replace") as fh:
            for line in fh.read().splitlines()[1:]:
                row = line.split("\t")
                if len(row) == 7:
                    try:
                        slack = float(row[5])
                    except ValueError:
                        continue
                    best[row[3]] = min(slack, best.get(row[3], slack))
    return best


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else "reports"
    print("| Bitstream | Status | Logic (ALMs) | Registers | RAM blocks | DSP blocks | Setup | Hold | Seed |")
    print("|---|---|---|---|---|---|---|---|---|")
    for name in ORDER:
        folder = os.path.join(root, "quartus-reports-" + name)
        summary = os.path.join(folder, "ap_core.fit.summary")
        if not os.path.isfile(summary):
            print("| %s | no fit report | | | | | | | |" % name)
            continue
        with open(summary, encoding="utf-8", errors="replace") as fh:
            text = fh.read()
        slack = worst(folder)
        seed = "?"
        seed_file = os.path.join(folder, ".fit-seed")
        if os.path.isfile(seed_file):
            seed = open(seed_file).read().strip() or "?"
        fmt = lambda k: ("%+.3f ns" % slack[k]) if k in slack else "?"
        print("| %s | %s | %s | %s | %s | %s | %s | %s | %s |" % (
            name, field(text, "Fitter Status").split(" - ")[0],
            field(text, "Logic utilization (in ALMs)"), field(text, "Total registers"),
            field(text, "Total RAM Blocks"), field(text, "Total DSP Blocks"),
            fmt("setup"), fmt("hold"), seed))


if __name__ == "__main__":
    main()
