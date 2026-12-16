#!/usr/bin/env python3
"""Hierarchical B26_A, with no density fill: the deliverable the organizers asked for.

    python3 scripts/gds_jerarquico.py      # -> out_integration/B26_A_hier.gds

WHY (sscs-ose/sscs-chipathon-2026#58, 2026-11-30, d-m-bailey):
  * "It looks like your layout had been flattened. Hierarchical designs
    required to pass LVS. Please restore the layout hierarchy."
  * "dummy fill layers will be added during integration. Please remove them."

`def_to_gds.py` flattens on purpose (see `flatten_all`: magic lost the well
taps when KLayout rebuilt the macros' hierarchy), and `decap_fill.py` flattens
again after adding the decap tiles. Those files stay as they are: this script
rebuilds the SAME layout from the same routed DEFs, without flattening, and
then PROVES it is the same layout -- per layer, the flattened hierarchical cell
XOR the flat one must be empty. If it is not, nothing is written.

Hierarchy produced:

    B26_A                       top routing, pins, PR_bndry (one shape)
    |- GRADIENT_NAV2_V3         its own routing and PR boundary removed
    |  `- COMP x12, OPAM_LIN_flat x12, DECODER x4, WEIGHT_COMP x3
    |     (each with its device sub-cells, as drawn in layouts_v2/)
    |- GRADIENT_NAV2_V3_DECAP   the decap tiles, as shapes, at V3's placement
    `- ESD_CDM x11

The hierarchy follows the schematic (B26_A_19pin.sch): the decap is a code
block of B26_A there, so it is a child of B26_A here.

The decap tiles are taken as the difference between the flat V3 with decap and
the flat V3 without it, so they are exactly what `decap_fill.py` drew.

MIM POLARITY (2026-12-04, #58): `mim_polaridad.py` re-wired the left MIM of
COMP and of OPAM_LIN_flat in layouts_v2/. The flat references (V3 flat, B26_A
flat) still carry the old macros, so the XOR is no longer empty -- and must
differ ONLY where those edits are: per layer, hier XOR flat has to fall inside
the union of (new macro XOR `<gds>.pre_mim.gds`), placed at every instance of
the macro. Anything outside that is still an error.
"""

from __future__ import annotations

import fnmatch
import os
import re
import sys
from pathlib import Path

import klayout.db as kdb

sys.path.insert(0, str(Path(__file__).resolve().parent))
from def_to_gds import (MAP, SC_LIB, SC_REF, def_dbu, die_box,  # noqa: E402
                        normalizar_origen)

ROOT = Path(__file__).resolve().parent.parent
V3 = "GRADIENT_NAV2_V3"
V3_OUT = ROOT / f"out_v2_{V3}"
INT = ROOT / os.environ.get("INT_OUT", "out_integration")
WORK = INT / "jerarquico"
OUT_GDS = INT / "B26_A_hier.gds"
PRB = (0, 0)


def macro_lefs():
    return sorted(p for p in (ROOT / "lef").glob("*.lef")
                  if p.name not in ("vias.lef", "techlef_patched.tlef"))


def leer_def(def_path: Path, override: dict[str, Path]) -> kdb.Layout:
    """Same reader set-up as def_to_gds.py, macros substituted, NOT flattened."""
    #  ONLY the macros this DEF places. The top level places GRADIENT_NAV2_V3,
    #  whose GDS already carries COMP, OPAM_LIN_flat... with their ORIGIN
    #  applied; loading their LEF/GDS again and normalising would shift those
    #  cells a second time (measured: every leaf block off by its ORIGIN).
    usados = set(re.findall(r"^\s*-\s+\S+\s+(\S+)", def_path.read_text(), re.M))
    lefs = [p for p in macro_lefs() if p.stem in usados]
    gds = [override.get(p.stem, ROOT / "gds" / f"{p.stem}.gds") for p in lefs]
    opts = kdb.LoadLayoutOptions()
    cfg = opts.lefdef_config
    cfg.map_file = str(MAP)
    cfg.lef_files = [str(ROOT / "lef/techlef_patched.tlef"),
                     str(SC_REF / f"lef/{SC_LIB}.lef"),
                     str(ROOT / "lef/vias.lef"), *[str(p) for p in lefs]]
    cfg.macro_resolution_mode = 2
    cfg.macro_layout_files = [str(p.resolve()) for p in gds]
    cfg.dbu = def_dbu(def_path)
    ly = kdb.Layout()
    ly.read(str(def_path), opts)
    normalizar_origen(ly, lefs)
    for name in (p.stem for p in lefs):
        if ly.cell(name) is None:
            sys.exit(f"  macro {name} not substituted")
    return ly


#: The organizers' EXTRACT_FLATGLOB (d-m-bailey/extra_be_checks,
#: tech/gf180mcuD/lvs_config.base.json). Their extraction flattens these device
#: cells anyway; flattening them HERE is what makes it work. Measured on our
#: serpentine: magic flattens the drawn rectangles into `XRFB_serp` but leaves
#: the `ppolyf_u_high_Rs_res_LR_*` cell holding only its contact via stacks --
#: a device-less sub-circuit wired across every segment, which netgen
#: (`-blackbox`, as they run it) keeps as a black box, so the 60 segments never
#: merge in series: 1550 devices against 1442.
FLATGLOB = ("*nmos_*_*[A-Z]*", "*mim_*_*[A-Z]*", "*ppolyf_*_*[A-Z]*",
            "*pmos_*_*[A-Z]*")


def aplanar_dispositivos(ly: kdb.Layout) -> list[str]:
    """Flattens every FLATGLOB cell into its parents and deletes it."""
    hechos = []
    for c in list(ly.each_cell()):
        if not any(fnmatch.fnmatchcase(c.name, g) for g in FLATGLOB):
            continue
        idx = c.cell_index()
        for pidx in list(c.each_parent_cell()):
            parent = ly.cell(pidx)
            for inst in [i for i in parent.each_inst() if i.cell_index == idx]:
                inst.flatten()
        hechos.append(c.name)
    for name in hechos:
        cell = ly.cell(name)
        if cell is not None and cell.parent_cells() == 0:
            ly.delete_cell_rec(cell.cell_index())
    return hechos


def una_frontera(ly: kdb.Layout, top: kdb.Cell, def_path: Path) -> None:
    """PR_bndry only on the top, from DIEAREA; none in any sub-cell."""
    li = ly.layer(*PRB)
    for c in ly.each_cell():
        c.shapes(li).clear()
    top.shapes(li).insert(die_box(def_path))
    it, n = top.begin_shapes_rec(li), 0
    while not it.at_end():
        n += 1
        it.next()
    if n != 1:
        sys.exit(f"  {n} PR_bndry shapes; exactly 1 is allowed")


def region(ly: kdb.Layout, cell: kdb.Cell, layer: tuple[int, int]) -> kdb.Region:
    li = ly.find_layer(*layer)
    if li is None:
        return kdb.Region()
    r = kdb.Region(cell.begin_shapes_rec(li))
    r.merge()
    return r


def capas(*lys) -> set[tuple[int, int]]:
    out = set()
    for ly in lys:
        for li in ly.layer_indexes():
            info = ly.get_info(li)
            out.add((info.layer, info.datatype))
    return out


#: macros edited by mim_polaridad.py: name -> its GDS in layouts_v2 (the
#: original is next to it as `.pre_mim.gds`)
MIM_EDITADAS = {
    "COMP": ROOT.parent / "layouts_v2/COMP/COMP_flat_gf180.gds",
    "OPAM_LIN_flat": ROOT.parent / "layouts_v2/OPAM_LIN_flat/OPAM_LIN_flat_flat_gf180.gds",
}


def delta_macros(ly: kdb.Layout, top: kdb.Cell) -> dict[tuple[int, int], kdb.Region]:
    """Per layer: (new XOR pre_mim) of every edited macro, at all its placements."""
    out: dict[tuple[int, int], kdb.Region] = {}
    for name, gds in MIM_EDITADAS.items():
        nuevo, viejo = leer(gds), leer(gds.with_suffix(".pre_mim.gds"))
        #  Into the coordinates the macro cell has INSIDE `ly`: the DEF reader
        #  may use another dbu, and normalizar_origen() shifts each macro by its
        #  LEF ORIGIN. The shift is measured, not assumed: the macro cell in
        #  `ly` must be the new GDS, scaled and moved -- checked on Metal4.
        celda = ly.cell(name)
        mag = nuevo.dbu / ly.dbu
        m4_gds = region(nuevo, nuevo.top_cell(), (46, 0)).transformed(kdb.ICplxTrans(mag))
        m4_ly = region(ly, celda, (46, 0))
        off = m4_ly.bbox().p1 - m4_gds.bbox().p1
        a_ly = kdb.ICplxTrans(mag, 0, False, off.x, off.y)
        if not (m4_gds.transformed(kdb.ICplxTrans(1, 0, False, off.x, off.y)) ^ m4_ly).is_empty():
            sys.exit(f"  {name}: the macro in the layout is not {gds.name} (Metal4 differs)")
        d = {lay: (region(nuevo, nuevo.top_cell(), lay) ^ region(viejo, viejo.top_cell(), lay)
                   ).transformed(a_ly)
             for lay in capas(nuevo, viejo)}
        d = {k: v for k, v in d.items() if not v.is_empty()}
        it, n = top.begin_instances_rec(), 0
        while not it.at_end():
            if it.inst_cell().name == name:
                t = it.trans() * it.inst_trans()
                n += 1
                for lay, r in d.items():
                    out.setdefault(lay, kdb.Region()).insert(r.transformed(t))
            it.next()
        print(f"  MIM edit of {name}: {n} placements, layers {sorted(d)}")
    return out


def igual(ly_a, cell_a, ly_b, cell_b, que: str, ignorar=(), permitido=None) -> bool:
    """Per layer, merged polygons: A XOR B must be empty -- or, with
    `permitido`, contained in it (the known MIM edits)."""
    ok, dentro = True, 0
    for lay in sorted(capas(ly_a, ly_b)):
        if lay in ignorar:
            continue
        x = region(ly_a, cell_a, lay) ^ region(ly_b, cell_b, lay)
        if permitido is not None and not x.is_empty():
            fuera = x - permitido.get(lay, kdb.Region())
            if fuera.is_empty():
                dentro += 1
                continue
            x = fuera
        if not x.is_empty():
            print(f"  {que}: layer {lay[0]}/{lay[1]} differs, "
                  f"{x.count()} polygons, area {x.area() * ly_a.dbu ** 2:.4f} um2")
            ok = False
    extra = f" (differs only inside the MIM edits on {dentro} layers)" if dentro else ""
    print(f"  {que}: {'IDENTICAL' if ok else 'DIFFERENT'} geometry{extra}")
    return ok


def textos(ly, cell) -> set[tuple]:
    s = set()
    for li in ly.layer_indexes():
        info = ly.get_info(li)
        for sh in cell.shapes(li).each():
            if sh.is_text():
                t = sh.dtext
                s.add((info.layer, info.datatype, t.string,
                       round(t.x, 3), round(t.y, 3)))
    return s


def leer(path: Path) -> kdb.Layout:
    ly = kdb.Layout()
    ly.read(str(path))
    return ly


#  The deliverable's database unit (issue #58, d-m-bailey 2026-12-10: "change
#  the DBU ... to 0.001um"). The DEF-built layout comes out at 0.0005 um.
DBU_ENTREGA = 0.001


def a_dbu(ly: kdb.Layout, dbu: float) -> bool:
    """Rescale `ly` to database unit `dbu`, refusing if anything would snap."""
    k = round(dbu / ly.dbu)
    if abs(k * ly.dbu - dbu) > 1e-12 or k < 1:
        print(f"  dbu {ly.dbu} -> {dbu}: not an integer multiple")
        return False
    if k == 1:
        return True
    fuera = 0
    for c in ly.each_cell():
        for li in ly.layer_indexes():
            for s in c.shapes(li).each():
                if s.is_text():
                    p = s.text.trans.disp
                    fuera += bool(p.x % k or p.y % k)
                elif s.is_path():
                    pth = s.path
                    fuera += any(p.x % k or p.y % k for p in pth.each_point()) or bool(pth.width % k)
                else:
                    fuera += any(p.x % k or p.y % k for p in s.polygon.each_point_hull())
        for i in c.each_inst():
            d = i.trans.disp
            fuera += bool(d.x % k or d.y % k)
            if i.is_regular_array():
                fuera += any(v.x % k or v.y % k for v in (i.a, i.b))
    if fuera:
        print(f"  dbu {ly.dbu} -> {dbu}: {fuera} shapes/instances off the {dbu} um grid")
        return False
    antes = ly.dbu
    ly.transform(kdb.ICplxTrans(1.0 / k))
    ly.dbu = dbu
    print(f"  dbu {antes} -> {dbu} um: every coordinate on the grid, lossless")
    return True


def main() -> int:
    WORK.mkdir(parents=True, exist_ok=True)

    # --- 1. GRADIENT_NAV2_V3, hierarchical, with its decap ------------------
    v3_def = V3_OUT / f"{V3}_routed.def"
    ly = leer_def(v3_def, {})
    top = ly.cell(V3)
    una_frontera(ly, top, v3_def)

    plano = leer(V3_OUT / f"{V3}.gds")          # flat, no decap
    decap = leer(V3_OUT / f"{V3}_decap.gds")    # flat, with decap (what shipped)
    if plano.dbu != ly.dbu or decap.dbu != ly.dbu:
        sys.exit(f"  dbu mismatch {ly.dbu} {plano.dbu} {decap.dbu}")
    mim = delta_macros(ly, top)
    if not igual(ly, top, plano, plano.top_cell(), f"{V3} (no decap) vs flat",
                 permitido=mim):
        return 1

    dc = ly.create_cell(f"{V3}_DECAP")
    for lay in sorted(capas(plano, decap)):
        if lay == PRB:
            continue
        a = region(plano, plano.top_cell(), lay)
        b = region(decap, decap.top_cell(), lay)
        if not (a - b).is_empty():
            sys.exit(f"  decap removed geometry on {lay}: cannot express it as an add-on")
        d = b - a
        if not d.is_empty():
            dc.shapes(ly.layer(*lay)).insert(d)
    #  Checked with the decap in place, then taken OUT of V3: in the schematic
    #  the decap transistors are a code block of B26_A (written there by
    #  decap_fill.py), not of GRADIENT_NAV2_V3, and a hierarchical LVS pairs
    #  cell with cell. So the tiles go to the top, at V3's own placement.
    ins = top.insert(kdb.CellInstArray(dc.cell_index(), kdb.Trans()))
    if not igual(ly, top, decap, decap.top_cell(), f"{V3} (decap) vs shipped",
                 permitido=mim):
        return 1
    top.erase(ins)
    v3_gds = WORK / f"{V3}.gds"
    opt = kdb.SaveLayoutOptions()
    opt.select_cell(top.cell_index())
    ly.write(str(v3_gds), opt)

    # --- 2. B26_A over the hierarchical V3 -----------------------------------
    b_def = INT / "B26_A_routed.def"
    ly2 = leer_def(b_def, {V3: v3_gds})
    t2 = ly2.cell("B26_A")
    una_frontera(ly2, t2, b_def)
    #  The decap tiles, as a sibling of V3 at the same placement.
    core = [i for i in t2.each_inst() if ly2.cell(i.cell_index).name == V3]
    if len(core) != 1:
        sys.exit(f"  expected one {V3} instance, found {len(core)}")
    dc2 = ly2.create_cell(f"{V3}_DECAP")
    for li in ly.layer_indexes():
        if not dc.shapes(li).is_empty():
            info = ly.get_info(li)
            dc2.shapes(ly2.layer(info.layer, info.datatype)).insert(
                kdb.Region(dc.shapes(li)))
    t2.insert(kdb.CellInstArray(dc2.cell_index(), core[0].trans))
    planos = aplanar_dispositivos(ly2)
    print(f"  device cells flattened into their parents: {sorted(set(planos))}")
    ly2.cleanup()
    if len(list(ly2.each_top_cell())) != 1:
        sys.exit("  more than one top cell")

    flat = leer(INT / "B26_A.gds")
    ok = igual(ly2, t2, flat, flat.top_cell(), "B26_A hier vs flat B26_A.gds",
               permitido=delta_macros(ly2, t2))
    #  The top labels (the pins) must be exactly the ones of the flat deliverable.
    ta, tb = textos(ly2, t2), textos(flat, flat.top_cell())
    if ta != tb:
        print(f"  top labels differ: only hier {sorted(ta - tb)[:8]} "
              f"only flat {sorted(tb - ta)[:8]}")
        ok = False
    else:
        print(f"  top labels: {len(ta)} identical")
    fill = [c.name for c in ly2.each_cell() if c.name.upper().startswith("FILL_")]
    if fill:
        print(f"  density fill cells present: {fill}")
        ok = False
    if not ok:
        return 1

    if not a_dbu(ly2, DBU_ENTREGA):
        return 1
    ly2.write(str(OUT_GDS))
    n_inst = t2.child_instances()
    print(f"  {OUT_GDS.relative_to(ROOT)}: {ly2.cells()} cells, "
          f"top {n_inst} instances, no density fill")
    hijos = {}
    for i in t2.each_inst():
        n = ly2.cell(i.cell_index).name
        hijos[n] = hijos.get(n, 0) + 1
    print("  top children:", ", ".join(f"{k} x{v}" for k, v in sorted(hijos.items())))
    return 0


if __name__ == "__main__":
    sys.exit(main())
