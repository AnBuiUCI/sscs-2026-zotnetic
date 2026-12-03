#!/usr/bin/env python3
"""Schematic vs extracted layout of the final chip, from run_b26a_final.sh.

    python3 comparar_b26a.py datos_b26a_final

Reads <dat>/esq/*.txt and <dat>/lay/*.txt (ngspice wrdata, one x/y pair per
vector, in the order of the `save` line of test_B26A_final.sch) and writes
<dat>/resumen.txt and <dat>/comparacion.png.

What is compared, per sweep:
  * the six digital outputs XP XN YP YN ZP ZN as logic levels (2.5 V): on what
    percentage of the angles schematic and layout say the same thing;
  * the analog test points X Y Z: largest difference in volts;
  * the chip supply current.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

NOMBRES = ["X", "Y", "Z", "XP", "XN", "YP", "YN", "ZP", "ZN",
           "S1P", "S1N", "S2P", "S2N", "S3P", "S3N", "S4P", "S4N", "I_VD"]
DIG = ["XP", "XN", "YP", "YN", "ZP", "ZN"]
BARRIDOS = {"ancho": "2 % dR/R, X-Z plane", "fino": "50 ppm dR/R, X-Z plane",
            "plano_xy": "2 % dR/R, X-Y plane"}


def leer(f: Path) -> dict[str, np.ndarray]:
    d = np.loadtxt(f)
    out = {"ang": d[:, 0]}
    for k, n in enumerate(NOMBRES):
        out[n] = d[:, 2 * k + 1]
    return out


def main() -> int:
    dat = Path(sys.argv[1])
    lineas, res = [], {}
    for b, txt in BARRIDOS.items():
        e, l = leer(dat / "esq" / f"{b}.txt"), leer(dat / "lay" / f"{b}.txt")
        assert np.allclose(e["ang"], l["ang"]), "different sweep points"
        res[b] = (e, l)
        lineas.append(f"{b}  ({txt}, {len(e['ang'])} points)")
        todas = np.ones(len(e["ang"]), bool)
        for n in DIG:
            same = (e[n] > 2.5) == (l[n] > 2.5)
            todas &= same
            lineas.append(f"  {n:3s} same logic level {100 * same.mean():6.2f} %")
        lineas.append(f"  all six at once      {100 * todas.mean():6.2f} %"
                      + ("" if todas.all() else
                         f"   (differ at {', '.join(f'{a:g}' for a in e['ang'][~todas][:12])} deg)"))
        for n in ("X", "Y", "Z"):
            lineas.append(f"  {n}  max |esq - lay| = {np.abs(e[n] - l[n]).max() * 1e3:8.3f} mV")
        ie, il = -e["I_VD"], -l["I_VD"]
        lineas.append(f"  supply current  esq {ie.mean() * 1e3:.4f} mA   lay {il.mean() * 1e3:.4f} mA"
                      f"   (max diff {np.abs(ie - il).max() * 1e6:.2f} uA)")
        lineas.append("")
    texto = "\n".join(lineas)
    (dat / "resumen.txt").write_text(texto + "\n")
    print(texto)

    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    fig, ax = plt.subplots(3, 3, figsize=(16, 11), sharex=True)
    for j, (b, (e, l)) in enumerate(res.items()):
        for n, c in zip(("X", "Y", "Z"), ("C0", "C1", "C2")):
            ax[0, j].plot(e["ang"], e[n], c, lw=2, label=f"{n} esq")
            ax[0, j].plot(l["ang"], l[n], "k--", lw=0.8)
        ax[0, j].set_title(BARRIDOS[b] + "\nanalog X Y Z (solid = schematic, dashed = layout)")
        for i, n in enumerate(("XP", "YP", "ZP")):
            ax[1, j].plot(e["ang"], e[n] + 6 * i, "C%d" % i, lw=2)
            ax[1, j].plot(l["ang"], l[n] + 6 * i, "k--", lw=0.8)
        ax[1, j].set_title("XP, YP+6, ZP+6 V")
        for i, n in enumerate(("XN", "YN", "ZN")):
            ax[2, j].plot(e["ang"], e[n] + 6 * i, "C%d" % i, lw=2)
            ax[2, j].plot(l["ang"], l[n] + 6 * i, "k--", lw=0.8)
        ax[2, j].set_title("XN, YN+6, ZN+6 V")
        ax[2, j].set_xlabel("field angle (deg)")
        ax[0, j].legend(fontsize=8)
    fig.suptitle("B26_A final: schematic (xschem) vs extracted layout (magic), same stimulus")
    fig.tight_layout()
    fig.savefig(dat / "comparacion.png", dpi=110)
    return 0


if __name__ == "__main__":
    sys.exit(main())
