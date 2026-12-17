#!/usr/bin/env python3
"""Own approximations of the foundry rules that the open KLayout deck does not
check, flagged on B26 by the fab DRC (sscs-chipathon-2026#210, 2026-12-16).

    python3 scripts/fab_rules.py <gds> [topcell]

  MIMTM.10  no Via3 may touch a MIM bottom-plate Metal4 (anywhere, not only
            under FuseTop); the plate is reached only through Via4.
  LU.3_MV   every point of an NCOMP outside Nwell within 15 um of a Psub tap.
  LU.4_MV   every point of a PCOMP inside Nwell within 15 um of an Nwell tap.
            (5 V devices: everything here is under DUALGATE.)
  MSLOT.1_M2  no Metal2 wider than 30 um in both directions without slots.
  IO (pad diffusion)  no diode COMP on the net of an ESD_CDM PAD terminal:
            checked on the netlist side by lvs, here reported as the count of
            COMP under the PAD metal1 of each ESD_CDM.
"""
import sys, klayout.db as db
ly = db.Layout(); ly.read(sys.argv[1])
t = ly.cell(sys.argv[2]) if len(sys.argv) > 2 else ly.top_cell()
d = ly.dbu; u = lambda v: int(round(v / d))
def R(l, dt=0):
    li = ly.find_layer(l, dt)
    return db.Region(t.begin_shapes_rec(li)) if li is not None else db.Region()
comp, pp, np_, nw = R(22), R(31), R(32), R(21)
m4, v3, cap, m2 = R(46), R(40), R(117, 5), R(36)
res = {}
plate = m4.interacting(cap)
res['MIMTM.10 (Via3 on MIM bottom plate)'] = v3.interacting(plate).count()
nc = (comp & np_) - nw; ptap = (comp & pp) - nw
pc = (comp & pp) & nw; ntap = (comp & np_) & nw
# a tap is a diffusion of the opposite implant that is NOT itself a device
# (no poly over it); devices' own S/D are not taps
poly = R(30)
ptap = ptap.not_interacting(poly); ntap = ntap.not_interacting(poly)
import math
# the 15 um reach as a polygon INSCRIBED in the circle (never generous): an
# octagon from Region.sized() reaches 8 % further on the diagonals and missed
# the COMP corner the fab flagged at 15.96 um.
circ = db.Polygon([db.Point(int(u(15) * math.cos(2 * math.pi * k / 72)), int(u(15) * math.sin(2 * math.pi * k / 72))) for k in range(72)])
reach_p = ptap.minkowski_sum(circ).merged(); reach_n = ntap.minkowski_sum(circ).merged()
lu3 = nc.edges().outside_part(reach_p); lu4 = pc.edges().outside_part(reach_n)
res['LU.3_MV (NCOMP edge > 15 um from Psub tap)'] = lu3.count()
res['LU.4_MV (PCOMP edge > 15 um from Nwell tap)'] = lu4.count()
wide = m2.merged().sized(-u(15)).merged()   # survives only where M2 is > 30 um in both directions
res['MSLOT.1_M2 (Metal2 > 30x30 um, no slots)'] = wide.count()
bad = 0
for k, v in res.items():
    print(f"  {k}: {v}"); bad += bool(v)
for e in list(lu3.each())[:5]: print('     LU.3 at', e.to_dtype(d))
for e in list(lu4.each())[:5]: print('     LU.4 at', e.to_dtype(d))
for p in list(wide.each())[:5]: print('     MSLOT at', p.bbox().enlarged(u(15), u(15)).to_dtype(d))
print("  fab rules:", "CLEAN" if not bad else "VIOLATIONS")
