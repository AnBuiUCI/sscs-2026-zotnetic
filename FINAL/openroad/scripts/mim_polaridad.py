#!/usr/bin/env python3
"""MIM polarity in COMP and OPAM_LIN_flat: top plate to OUT, bottom plate to the cascode node.

    python3 scripts/mim_polaridad.py        (inside the container; klayout module)

WHY. A MIM is not an electrolytic: the PDK model is symmetric and takes either
sign of voltage. What its two terminals mean is WHICH PLATE: terminal 1 is the
top plate (FuseTop, reached through Via4 from Metal5), terminal 2 the bottom
plate (Metal4) -- `device csubcircuit cap_mim_2f0_m4m5_noshield *mimcap *m4` in
the magic tech file. The bottom plate carries the parasitic to substrate, so it
goes on the LOW-impedance node.

In both amplifiers (`sub_diff` in COMP, `sub_diff_2_LIN` in OPAM_LIN) the two
MIMs are the cascode (Ahuja) Miller compensation, from OUT to the folding nodes
net5 and net6. Those sit at the source of a cascode transistor, ~1/gm: low
impedance. OUT is the drain of the output stage, ro||ro: high impedance. So:
TOP -> OUT, BOTTOM -> net5 / net6.

What was there (issue sscs-chipathon-2026#58, d-m-bailey, 2026-12-04): in each
cell the LEFT MIM was already that way and the RIGHT one the other way round;
the schematic had its own, different, mix. netgen only matched because the
setup declared the MIM terminals permutable. The schematic is fixed in
XSCHEM/OPAM (C3 of sub_diff and of sub_diff_2_LIN rotated 180 deg); this script
flips the right MIM of each layout.

HOW, for each right MIM -- everything inside areas the chip-level router had
already kept clear (LEF obstructions), checked against the routing actually
placed over all 12 copies of each macro:
  * bottom plate -> internal node: its top-plate Metal5 strap, which already
    runs to the internal node's via stack, is cut 0.6 um short of the top plate
    and dropped onto a Metal4 tab of the bottom plate with a Via4. The tab sticks
    out of CAP_MK because magic only reads a Via4 as a via OUTSIDE CAP_MK
    (`layer via4 VIA4 and-not CAPM and-not mimarea`), which is also what the
    deck asks (MIMTM.10: the bottom plate connects through the upper via).
  * the Via3 that tied the bottom plate to OUT from below is removed;
  * top plate -> OUT: Metal5 from the top plate to the OUT via stack, the one
    the left MIM's strap already lands on.

Every edit is on shapes of the TOP cell only (the sub-cells' names are shared
with other macros and must not be touched). The originals are kept as
`<gds>.pre_mim.gds` and the script always starts from them.
"""

from __future__ import annotations

import shutil
import sys
from pathlib import Path

import klayout.db as db

ROOT = Path(__file__).resolve().parent.parent
LAYOUTS = ROOT.parent / "layouts_v2"

M3, V3, M4, V4, M5 = (42, 0), (40, 0), (46, 0), (41, 0), (81, 0)

#  um boxes. `quitar`: shapes that must exist in the top cell EXACTLY like this.
#  `poner`: new rectangles.
EDICIONES = {
    "COMP": {
        "gds": LAYOUTS / "COMP/COMP_flat_gf180.gds",
        "quitar": [
            (M5, (63.84, 10.29, 71.52, 10.89)),   # strap net5 stack -> top plate
            (V3, (90.79, 9.14, 91.05, 9.40)),     # bottom plate -> OUT, from below
        ],
        "poner": [
            (M5, (63.84, 10.29, 70.32, 10.89)),   # the strap, 0.6 um short of the top plate
            (M4, (69.40, 10.29, 70.40, 10.89)),   # tab of the bottom plate, out of CAP_MK
            (V4, (69.55, 10.46, 69.81, 10.72)),   # strap -> tab: bottom plate = net5
            (M5, (90.00, 9.40, 95.82, 10.37)),    # top plate -> OUT stack (x 95.5)
        ],
    },
    "OPAM_LIN_flat": {
        "gds": LAYOUTS / "OPAM_LIN_flat/OPAM_LIN_flat_flat_gf180.gds",
        "quitar": [
            (M5, (68.875, 14.76, 69.475, 27.26)),  # strap leg up into the top plate
            (V3, (68.745, 18.23, 69.005, 18.49)),  # bottom plate -> OUT, from below
        ],
        "poner": [
            (M5, (68.875, 14.76, 69.475, 17.30)),  # the leg, stopping below the plate
            (M4, (68.875, 16.60, 69.475, 17.70)),  # tab of the bottom plate, out of CAP_MK
            (V4, (69.045, 16.80, 69.305, 17.06)),  # leg -> tab: bottom plate = internal node
            (M5, (49.575, 19.26, 69.475, 19.86)),  # top plate -> ...
            (M5, (49.575, 18.06, 50.175, 19.86)),  # ... the OUT stack (x 49.9)
        ],
    },
}


def caja(c: tuple[float, ...]) -> db.Box:
    return db.Box(*(int(round(v * 1000)) for v in c))


def editar(nombre: str, e: dict) -> None:
    gds: Path = e["gds"]
    orig = gds.with_suffix(".pre_mim.gds")
    if not orig.exists():
        shutil.copy2(gds, orig)
    ly = db.Layout()
    ly.read(str(orig))
    top = ly.top_cell()
    assert top.name == nombre, top.name
    for (l, d), c in e["quitar"]:
        b = caja(c)
        cand = [s for s in top.shapes(ly.layer(l, d)).each_overlapping(b) if s.bbox() == b]
        if not cand:
            sys.exit(f"{nombre}: no shape {l}/{d} {c} in the top cell -- layout changed?")
        top.shapes(ly.layer(l, d)).erase(cand[0])
    for (l, d), c in e["poner"]:
        top.shapes(ly.layer(l, d)).insert(caja(c))
    ly.write(str(gds))
    print(f"  {nombre}: -{len(e['quitar'])} +{len(e['poner'])} shapes -> {gds.relative_to(ROOT.parent)}")


def main() -> int:
    for nombre, e in EDICIONES.items():
        editar(nombre, e)
    return 0


if __name__ == "__main__":
    sys.exit(main())
