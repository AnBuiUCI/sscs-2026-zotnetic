v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {devices/code_shown.sym} -200 -200 0 0 {name=RED only_toplevel=false
value="
* SECONDARY (CDM) ESD NETWORK -- one per analogue pin.
*
* The GF180MCU analogue pads carry HBM diodes ONLY. `gf180mcu_fd_io` section 4.5:
*
*   The analogue signal pads contain only HBM protection diodes. If they are
*   connected to input gates, the designer needs to include CDM protection
*   network near to these gates. [...] The perimeter of the CDM diode should be
*   larger than 25um. The CDM resistor should be larger than 50 ohm and should
*   be realized using appropriate poly resistor.
*
* So `secondary_esd: true` in info.yaml is about what WE put inside the block.
*
* WHY THESE TWO DIODE TYPES AND NOT FOUR. The first draft had a mirrored pair on
* each rail, but two of them cannot be built:
*
*   * `diode_nd2ps` has its ANODE IN THE P SUBSTRATE, and the substrate is VSS
*     everywhere on the die. An nd2ps with its anode on PAD would tie the signal
*     to the substrate.
*   * a `pd2nw` with its CATHODE on PAD leaves the n-well floating with the
*     signal, and hangs the whole well capacitance off the pin.
*
* What is left is the standard clamp, and it is doubled to keep four devices:
*
*   D1, D2  nd2ps  anode VSS (the substrate) -> cathode PAD : clamps below VSS
*   D3, D4  pd2nw  anode PAD -> cathode VDD (the n-well)    : clamps above VDD
*
* Each is 10 x 5 um, so pj = 2*(10+5) = 30 um against the 25 the PDK asks for,
* and there are two per direction: 60 um.
*
* R1..R5 are the series resistor: five 1 x 2 um bodies of high-sheet poly in
* PARALLEL, about 400 ohm. The floor the PDK sets is 50 ohm, so this is
* generous on purpose -- the pin drives a MOS gate, no DC flows, and the bridge
* outside is a 500 kohm Thevenin source, so a few hundred ohm divide nothing,
* while more series resistance is less current into the gate during a CDM event.
*
* The sheet is 1 kohm/sq and not 3 k because that is the HRES implant this
* shuttle runs (`Resistor HRES | 1k`, integration README). NOTHING IS REDRAWN
* for it: in the PDK's LVS deck the three values are a switch and not a layer
* -- `case POLY_RES when '1k'` over the same RES_MK on the same poly -- so the
* same five bodies just come out at 400 ohm instead of 1.3 k. Eight times the
* floor either way, which is why this cell needed no redesign while OPAM_LIN,
* whose gain IS its resistor, needed one.
*
* The model is a high-sheet one and not the plain `ppolyf_u` of the first draft,
* because that is what the PDK can DRAW clean: measured on the PCells alone,
* `ppolyf_u_high_Rs_res` comes out with no violation of its own, while
* `ppolyf_res(ppolyf_u)` brings SB.4, PP.2 and PRES.7 with it. It is also the
* only resistor this project has ever taped out -- sixty of them in
* GRADIENT_NAV2.
*
* Five separate lines and not one with m=5: the layout draws five bodies and
* both LVS tools extract five devices, so the reference netlist says five.
* ---------------------------------------------------------------------------
* EL CIRCUITO ES EL DE LOS ORGANIZADORES, AL PIE DE LA LETRA. De su
* io_secondary_5p0.sch:
*
*     D1 diode_pd2nw_06v0  r_w=10u r_l=10u m=4
*     D2 diode_nd2ps_06v0  r_w=10u r_l=10u m=4
*     R1 ppolyf_u          W=16e-6 L=4e-6 m=1
*
* Cambia respecto al primer borrador nuestro, que tenia 2 diodos de 10x5 por
* sentido -- 100 um2 de diodo contra sus 400, cuatro veces menos corriente de
* descarga -- y cinco resistencias de 1x2 de la hoja de 1k.
*
* `m=4` se escribe como CUATRO INSTANCIAS: KLayout no lo expande, y una
* referencia con `m=4` no empareja contra un layout con cuatro diodos.
*
* Y el BULK DE LA RESISTENCIA VA A VDD, no a VSS: es el pin `B` de su simbolo.
* Por eso el cuerpo se dibuja sobre pozo n con su toma n+, y por eso el modelo
* es el `ppolyf_u` pelado (350 ohm/sq, 0.25 cuadros, 87.5 ohm) y no el de 1k.
*
* Lo que se DIBUJA esta en openroad/scripts/esd_layout.py, y sale 1.762 um2
* contra los 6.457 de su celda, sin la MSLOT.1 que arrastran las tres variantes
* suyas.
* ---------------------------------------------------------------------------
* ORDER (fab DRC, issue sscs-chipathon-2026#210, 2026-12-16): PAD -> R1 -> diodes
* -> CORE. The resistor comes FIRST and the eight diodes sit on the CORE side.
* With the diodes on PAD the foundry deck applies its IO pad rules (guard rings,
* IO.1/IO.3) to them, and a CDM network is meant to limit the current with the
* resistor before the secondary clamp anyway.
* ---------------------------------------------------------------------------
D1 VSS CORE diode_nd2ps_06v0 AREA=100p PJ=40u
D2 VSS CORE diode_nd2ps_06v0 AREA=100p PJ=40u
D3 VSS CORE diode_nd2ps_06v0 AREA=100p PJ=40u
D4 VSS CORE diode_nd2ps_06v0 AREA=100p PJ=40u
D5 CORE VDD diode_pd2nw_06v0 AREA=100p PJ=40u
D6 CORE VDD diode_pd2nw_06v0 AREA=100p PJ=40u
D7 CORE VDD diode_pd2nw_06v0 AREA=100p PJ=40u
D8 CORE VDD diode_pd2nw_06v0 AREA=100p PJ=40u
XR1 CORE PAD VDD ppolyf_u r_width=16e-6 r_length=4e-6 m=1 s=1
"}
C {devices/ipin.sym} -400 0 0 0 {name=p1 lab=PAD}
C {devices/opin.sym} 400 0 0 0 {name=p2 lab=CORE}
C {devices/iopin.sym} 0 -300 0 0 {name=p3 lab=VDD}
C {devices/iopin.sym} 0 300 0 0 {name=p4 lab=VSS}
