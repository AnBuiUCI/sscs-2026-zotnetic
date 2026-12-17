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
M1, V1, M2, V2 = (34, 0), (35, 0), (36, 0), (38, 0)
COMP_, NPLUS, CONT = (22, 0), (32, 0), (33, 0)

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
        #  FAB DRC, sscs-chipathon-2026#210 (2026-12-16). MIMTM.10 in the foundry
        #  deck: NO Via3 may touch a bottom-plate Metal4, wherever it is (the
        #  open deck only forbids it under FuseTop). The LEFT MIM reached its
        #  bottom plate with a Via3 from the net5 M3 pad underneath it. Now:
        #  tab -> Via4 -> Metal5 bridge -> Via4 -> Metal4 island -> Via3 -> M3
        #  -> Via2 -> the net5 Metal2 line, at x = 63, where neither the chip's
        #  M3 nor its M4 straps pass (checked over the 12 placements) and 30 um
        #  from the virtual plate (MIMTM.1 asks 1.2).
        "quitar_fab": [
            (V3, (31.51, 15.74, 31.77, 16.00)),   # bottom plate <- net5, from below
        ],
        "poner_fab": [
            #  The tab hangs off the plate's BOTTOM edge. On its right edge it
            #  put the chip's Metal4 strap at x 33.81 within 1.11 um of the
            #  plate (MIMTM.1 asks 1.2) -- found by the chip-level sign-off.
            (M4, (30.00, 14.30, 31.00, 15.30)),   # tab of the bottom plate, out of CAP_MK
            (V4, (30.37, 14.50, 30.63, 14.76)),
            (M5, (30.00, 14.30, 63.20, 14.90)),   # bridge, below the plate
            (M5, (62.60, 14.30, 63.20, 16.07)),   # up to the island
            (V4, (62.87, 15.74, 63.13, 16.00)),
            (M4, (62.80, 15.67, 63.20, 16.07)),   # island
            (V3, (62.87, 15.74, 63.13, 16.00)),
            (M3, (62.80, 15.67, 63.20, 16.07)),
            (V2, (62.87, 15.74, 63.13, 16.00)),
            (M2, (62.80, 15.67, 63.20, 16.07)),   # on the net5 Metal2 line
            #  LU.4_MV (fab): the corner (94.79, 19.23) of the PMOS at the right
            #  edge was 15.96 um from the nearest n-well tap. One more tap in
            #  the row under the VDD rail, a copy of the one at x = 82.97.
            (COMP_, (92.30, 30.46, 92.78, 30.94)),
            (NPLUS, (92.12, 30.28, 92.96, 31.12)),
            (CONT, (92.43, 30.59, 92.65, 30.81)),
            (M1, (92.12, 30.46, 92.96, 30.56)),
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
        #  FAB DRC MIMTM.10 (see COMP): the LEFT MIM's bottom plate took a Via3
        #  from the M3 pad below it. Below the MIM the chip's M3/M4 routing
        #  leaves no room, so the connection goes ABOVE it, where nothing runs:
        #  a tab on the plate's top edge -> Via4 -> Metal5 -> Via4 -> island
        #  -> Via3/Via2/Via1 down to the plate net's Metal1 line at x = 33.0.
        "quitar_fab": [
            (V3, (12.305, 18.23, 12.565, 18.49)),
        ],
        "poner_fab": [
            (M4, (32.70, 27.70, 33.40, 28.90)),   # tab of the bottom plate, out of CAP_MK
            (V4, (32.92, 28.45, 33.18, 28.71)),
            (M5, (32.75, 28.30, 33.35, 30.75)),   # bridge (top metal: >= 0.44 wide)
            (V4, (32.92, 30.37, 33.18, 30.63)),
            (M4, (32.85, 30.30, 33.25, 30.70)),   # island, 2 um above the virtual plate
            (V3, (32.92, 30.37, 33.18, 30.63)),
            (M3, (32.85, 30.30, 33.25, 30.70)),
            (V2, (32.92, 30.37, 33.18, 30.63)),
            (M2, (32.85, 30.30, 33.25, 30.70)),
            (V1, (32.92, 30.37, 33.18, 30.63)),
            (M1, (32.85, 30.30, 33.25, 30.70)),   # on the plate net's Metal1 line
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
    for (l, d), c in e["quitar"] + e.get("quitar_fab", []):
        b = caja(c)
        cand = [s for s in top.shapes(ly.layer(l, d)).each_overlapping(b) if s.bbox() == b]
        if not cand:
            sys.exit(f"{nombre}: no shape {l}/{d} {c} in the top cell -- layout changed?")
        top.shapes(ly.layer(l, d)).erase(cand[0])
    poner = e["poner"] + e.get("poner_fab", [])
    for (l, d), c in poner:
        top.shapes(ly.layer(l, d)).insert(caja(c))
    ly.write(str(gds))
    nq = len(e["quitar"]) + len(e.get("quitar_fab", []))
    print(f"  {nombre}: -{nq} +{len(poner)} shapes -> {gds.relative_to(ROOT.parent)}")


def main() -> int:
    for nombre, e in EDICIONES.items():
        editar(nombre, e)
    return 0


if __name__ == "__main__":
    sys.exit(main())
