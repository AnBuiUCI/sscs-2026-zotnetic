#!/usr/bin/env python3
"""netgen LVS of the HIERARCHICAL deliverable, extracted without flattening.

    python3 scripts/lvs_jerarquico.py   # out_integration/B26_A_hier.gds

`lvs_netgen.py` flattens the top in magic before extracting (see its
`extract_top`), which is right for the flat deliverable but would hide exactly
what the organizers now check: their LVS (d-m-bailey/extra_be_checks,
`run_full_lvs`) extracts the GDS hierarchically with magic and compares with
netgen. This does the same with our own setup: magic `extract all` on the
hierarchy as it is, `ext2spice -hierarchy on`, and netgen against the same
reference as `lvs_config.json` (`out_integration/B26_A_lvs.spice`). netgen
flattens whatever layout sub-cell the reference does not have, so a flat
reference is fine.

The point of running it: `def_to_gds.py::flatten_all` records that magic once
lost every macro's well tap when the hierarchy was rebuilt by KLayout's DEF
reader. If that came back, this is where it shows.
"""

from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lvs_netgen as L  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
INT = ROOT / os.environ.get("INT_OUT", "out_integration")
GDS = Path(os.environ.get("LVS_GDS", INT / "B26_A_hier.gds"))
REF = Path(os.environ.get("LVS_REF", INT / "B26_A_lvs_hier.spice"))
TOP = "B26_A"
#: `org` = the organizers' extraction options, `simple` = magic's defaults
#: (`ext2spice lvs` only). Both keep the hierarchy.
RECETA = os.environ.get("LVS_RECETA", "org")
ORG = ("extract no all\nextract do aliases\nextract do local\n"
       "extract unique notopports\nextract\next2spice lvs\n"
       "ext2spice merge conservative\next2spice short resistor\n"
       "ext2spice -o {out} {top}.ext\n")
SIMPLE = "extract all\next2spice lvs\next2spice -o {out} {top}.ext\n"
WORK = ROOT / "work_lvs_hier"


def extract_hier(work: Path, gds: Path) -> Path:
    work.mkdir(parents=True, exist_ok=True)
    (work / ".ext").mkdir(exist_ok=True)
    out = work / f"{TOP}_extracted.spice"
    out.unlink(missing_ok=True)
    script = work / "extract_hier.tcl"
    #  The organizers' recipe, written out here (read from
    #  extra_be_checks/scripts/gds.analog.spice.tcl, not run from it):
    #  EXTRACT_FLATGLOB from tech/gf180mcuD/lvs_config.base.json, then
    #  `gds flatten yes`, which ALSO flattens every cell with few shapes. Without
    #  that, the serpentine `ppolyf_u_high_Rs_res_LR_*` stayed a black-box
    #  sub-circuit and its 60 segments could not be merged in series
    #  (measured: 1490 devices against 1442).
    script.write_text(
        "drc off\ngds drccheck off\n"
        + "".join(f"gds flatglob {{{g}}}\n" for g in (
            "*nmos_*_*[A-Z]*", "*mim_*_*[A-Z]*", "*ppolyf_*_*[A-Z]*", "*pmos_*_*[A-Z]*"))
        + "gds flatten yes\n"
        f"gds read {gds}\n"
        f"load {TOP}\n"
        f"cd {work}\n"
        + (ORG if RECETA == "org" else SIMPLE).format(out=out.name, top=TOP)
        + 
        "quit -noprompt\n")
    r = subprocess.run(
        [L.MAGIC, "-dnull", "-noconsole", "-rcfile", L.MAGICRC, script.name],
        cwd=work, capture_output=True, text=True, timeout=14400, check=False,
        env={"PATH": "/usr/bin:/bin", "PDK_ROOT": "/foss/pdks", "HOME": "/tmp"})
    (work / "magic.log").write_text(r.stdout + r.stderr)
    if not out.exists():
        sys.exit(f"magic did not extract; see {work / 'magic.log'}")
    return out


def main() -> int:
    layout = extract_hier(WORK, GDS)
    n_sub = sum(1 for ln in layout.read_text().splitlines()
                if ln.lower().startswith(".subckt"))
    print(f"  extracted {GDS.name}: {n_sub} subcircuits (hierarchical)")
    ref = L.as_subckt_calls(REF, WORK)
    model = L.hoja_poly(ref)
    if model and model != "ppolyf_u_1k":
        layout = L._hoja_resistencia(layout, model, WORK)
    layout = L.align_ports(layout, ref, TOP, WORK)
    report = INT / "lvs_netgen_B26_A_hier.rpt"
    ok, log = L.compare(layout, ref, TOP, report,
                        L.setup_with_cap_permute(WORK, layout, ref, permute_mim=False))
    (INT / "lvs_netgen_B26_A_hier.log").write_text(log)
    print(f"  {TOP} (hierarchical) "
          f"{'Circuits match uniquely' if ok else 'DOES NOT MATCH'} -> {report.name}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
