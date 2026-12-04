#!/usr/bin/env python3
"""LVS of the two RAW netlists: the final schematic against the extracted layout.

    python3 scripts/lvs_crudo.py
        schematic  ../XSCHEM/simulation/lvs/B26_A_19pin.spice
                   (xschem, top_is_subckt=1 -- run_b26a_final.sh exports it)
        layout     out_integration/B26_A_hier_extracted.spice
                   (magic's output of lvs_jerarquico.py, copied byte for byte)
        report     out_integration/lvs_crudo_B26_A.{rpt,log}

`lvs_jerarquico.py` compares against `B26_A_lvs_hier.spice`, a reference that
`lvs_reference_hier.py` derives from the schematic netlist (top renamed to
B26_A, 0 V probes merged, simulation cards dropped). This one compares the two
files AS THEIR TOOLS WROTE THEM, nothing rewritten in between. What makes that
work is all on netgen's side:

  * the setup: the PDK one plus `ppolyf_u` / 2k / 3k (gf180mcuD_setup_polyres).
    The two MIM terminals are NOT permutable (they were until 2026-12-04, and
    that hid a MIM wired upside down in COMP and OPAM_LIN -- #58): terminal 1
    is the top plate, terminal 2 the bottom one, on both sides;
  * netgen removes the four 0 V `Vmeas` probes of WEIGHT by itself ("Removing
    zero-valued device vsrc ... makes a better match");
  * the top names differ (B26_A vs B26_A_19pin) and are named in the command.

Two things to know when exporting the schematic: `top_is_subckt` (not
`top_subckt`, which xschem ignores in silence), and NOT `lvs_netlist=1`: that
one writes the transistors as `M` devices while magic writes `X` calls, and
netgen then sees the 5 V inverters of COMP_OUT as two different kinds of cell.
"""

from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lvs_netgen as L  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
#: B26_A_19pin in the design tree, B26_A in the GitHub repo (same schematic)
ESQ_TOP = os.environ.get("ESQ_TOP", "B26_A_19pin")
ESQ = ROOT.parent / f"XSCHEM/simulation/lvs/{ESQ_TOP}.spice"
LAY = ROOT / "out_integration/B26_A_hier_extracted.spice"
RPT = ROOT / "out_integration/lvs_crudo_B26_A.rpt"
WORK = ROOT / "work_lvs_crudo"


def main() -> int:
    for f in (ESQ, LAY):
        if not f.exists():
            sys.exit(f"missing {f}")
    WORK.mkdir(parents=True, exist_ok=True)
    setup = L.setup_with_cap_permute(WORK, LAY, ESQ, permute_mim=False)
    r = subprocess.run(
        [L.NETGEN, "-batch", "lvs", f"{LAY} B26_A", f"{ESQ} {ESQ_TOP}",
         str(setup), str(RPT)],
        cwd=WORK, capture_output=True, text=True, timeout=3600, check=False)
    log = r.stdout + r.stderr
    RPT.with_suffix(".log").write_text(log)
    rpt = RPT.read_text() if RPT.exists() else ""
    ok = "Circuits match uniquely" in log.split("Final result:")[-1]
    print(f"  {LAY.name} vs {ESQ.name}: "
          f"{'Circuits match uniquely' if ok else 'DOES NOT MATCH'} -> {RPT.name}")
    if "property errors" in rpt:
        print("  property errors in:",
              " ".join(rpt.split("The following cells had property errors:")[-1].split()[:6]))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
