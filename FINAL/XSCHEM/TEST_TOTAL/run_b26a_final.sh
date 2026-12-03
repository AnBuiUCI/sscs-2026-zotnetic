#!/bin/bash
# The FINAL chip, both ways, on the same stimulus.
#
#   ./run_b26a_final.sh        (inside the container: xschem, ngspice, netgen)
#
#   esq  XSCHEM/B26_A_19pin.sch -- the final schematic (in the GitHub repo:
#        FINAL/XSCHEM/B26_A.sch, same file) -- netlisted by xschem
#   lay  openroad/out_integration/B26_A_hier.gds -- the deliverable -- as magic
#        extracts it with the organizers' recipe (scripts/lvs_jerarquico.py)
#
# NEITHER NETLIST IS EDITED. xschem writes the schematic with the top as a
# .subckt (top_is_subckt=1, its own option) and magic's file is copied byte for
# byte. dut_esq.spice / dut_lay.spice only instantiate them on the bench nodes.
# The two define sub-circuits with the same names (COMP, ESD_CDM, ...), so they
# cannot share one deck: the same bench runs twice.
#
# Before simulating, netgen compares the two raw files (LVS); it has to say
# "Circuits match uniquely" or nothing runs.
#
# The layout netlist is the LVS extraction: devices and connectivity, no RC.
# All three sweeps are DC, where parasitic R and C do not change the answer.
set -euo pipefail

AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
XS="$(cd "$AQUI/.." && pwd)"
OR="$(cd "$XS/../openroad" && pwd)"
SIM="$AQUI/simulation/test_B26A_final.sch"
DAT="$AQUI/datos_b26a_final"
mkdir -p "$SIM" "$DAT" "$XS/simulation/lvs"

#  The final schematic is B26_A_19pin.sch in the design tree and B26_A.sch in
#  the GitHub repo (FINAL/XSCHEM), same file. Whichever is here.
if [ -f "$XS/B26_A_19pin.sch" ]; then TOPSCH=B26_A_19pin; else TOPSCH=B26_A; fi
export ESQ_TOP="$TOPSCH"
echo "==> schematic netlist: $TOPSCH.sch (xschem, top as .subckt)"
ESQ="$XS/simulation/lvs/$TOPSCH.spice"
rm -f "$ESQ"
( cd "$XS" && xschem -n -s -q --tcl "set top_is_subckt 1" -o simulation/lvs "$TOPSCH.sch" ) >/dev/null 2>&1 || true
grep -q "^\.subckt $TOPSCH " "$ESQ" || { echo "  xschem did not write $ESQ" >&2; exit 1; }

echo "==> layout netlist (magic, hierarchical, organizers' options)"
LAY="$OR/out_integration/B26_A_hier_extracted.spice"
EXT="$OR/work_lvs_hier/B26_A_extracted.spice"
if [ ! -s "$EXT" ] || [ "$OR/out_integration/B26_A_hier.gds" -nt "$EXT" ]; then
    ( cd "$OR" && python3 scripts/lvs_jerarquico.py ) || true
fi
cp "$EXT" "$LAY"

echo "==> LVS of the two raw files (netgen)"
( cd "$OR" && python3 scripts/lvs_crudo.py )

echo "==> bench netlist"
rm -f "$SIM/test_B26A_final.spice"
( cd "$AQUI" && xschem -n -s -q -o "$SIM" test_B26A_final.sch ) >/dev/null 2>&1 || true
[ -s "$SIM/test_B26A_final.spice" ] || { echo "  xschem did not netlist the bench" >&2; exit 1; }

for d in esq lay; do
    echo "==> simulating: $d"
    sed "s/B26_A_19pin/$TOPSCH/g" "$AQUI/dut_$d.spice" > "$AQUI/dut.spice"
    rm -f "$SIM"/{test_B26A_final.raw,ancho.txt,fino.txt,plano_xy.txt}
    ( cd "$SIM" && ngspice -b test_B26A_final.spice > "ngspice_$d.log" 2>&1 ) || true
    if grep -iqE "^error|singular|no DC path|cannot find|could not find" "$SIM/ngspice_$d.log"; then
        echo "  ngspice complained ($d):" >&2
        grep -iE "^error|singular|no DC path|cannot find|could not find" "$SIM/ngspice_$d.log" | head -5 >&2
        exit 1
    fi
    [ -s "$SIM/fino.txt" ] || { echo "  no results for $d" >&2; exit 1; }
    cp "$SIM/test_B26A_final.raw" "$SIM/$d.raw"
    mkdir -p "$DAT/$d"
    cp "$SIM"/{ancho.txt,fino.txt,plano_xy.txt} "$DAT/$d/"
done
sed "s/B26_A_19pin/$TOPSCH/g" "$AQUI/dut_esq.spice" > "$AQUI/dut.spice"

python3 "$AQUI/comparar_b26a.py" "$DAT"
