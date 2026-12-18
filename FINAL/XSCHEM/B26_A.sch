v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {devices/code.sym} -1400 -700 0 0 {name=NOTA only_toplevel=false
value="
* B26_A -- the padring user area: the block plus its secondary ESD.
*
* THIS IS NOT THE BLOCK. GRADIENT_NAV2 has NO secondary protection inside
* it any more; the eleven io_secondary_5p0 cells live HERE, one per
* analogue pin, out in the 1110 x 1110 um user area next to the pad they
* protect. That is where a secondary ESD belongs -- the shorter the path
* from pad to clamp to gate, the better it works -- and out here the area
* is free: the eleven take 71,027 um2 of the 1,047,158 that were empty,
* 6.8 percent, where inside the block they would have grown it by 35.
*
* So there are two schematics and two LVS references, each against its own
* GDS:
*
*   XSCHEM_v3/GRADIENT_NAV2_V3.sch
*                            -> out_v2_GRADIENT_NAV2_V3/..._lvs.spice
*                               against GRADIENT_NAV2_V3_decap.gds, no ESD
*
* EL NUCLEO ES LA v3. Mismas celdas hoja y mismo interfaz que GRADIENT_NAV2:
* lo que cambia es que sensor entra por que puerto de cada GRADIENT2, y con
* eso el acierto pasa de 76.2 % a 90.7 % (XSCHEM_v3/README.md).
*   XSCHEM/B26_A.sch         -> out_integration/B26_A_lvs.spice
*                               against B26_A.gds, with the eleven cells
*
* WRITTEN BY HAND, from the symbols pin offsets.
*
* SEVENTY-THREE PORTS (issue sscs-chipathon-2026#58, d-m-bailey,
* 2026-12-17): the top-level netlist carries every port of the padring DEF,
* in the order of the organizers B26_A_stub.spice. Nineteen are the design.
* The other 54 belong to the six digital pads, gf180mcu_fd_io__bi_t:
*   <sig>_OUT  pad terminal A, the data our block drives
*   <sig>_IN   pad terminal Y, the receiver output -- unused, a bare port
*   8 control pins, tied: OE to VDD, CS IE PD PDRV0 PDRV1 PU SL to VSS
*              (outputs always on, receiver off, no pulls, slow slew, 4 mA;
*              the PROGRAMMING table of openroad/scripts/integrate_padframe.py)
* A tie-off is not a wire here but an rm2, a 1 um x 0.38 um piece of its
* Metal2 stub, about 0.24 ohm. That is what the organizers ask for analog
* designs: with a plain wire the 48 ports are the same net as VDD or VSS
* and no port list can say so. In the layout it is the stub marked RESDEF
* plus MET2RES (openroad/scripts/gds_jerarquico.py, resistir_ties).
"}
C {a_zonetic2026/XSCHEM_v3/GRADIENT_NAV2_V3.sym} 0 0 0 0 {name=x_core}
C {lab_pin.sym} 0 -130 1 0 {name=p_core_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} 0 90 1 0 {name=p_core_VSS sig_type=std_logic lab=VSS}
C {lab_pin.sym} 150 -100 0 0 {name=p_core_XP sig_type=std_logic lab=XP_OUT}
C {lab_pin.sym} 150 -80 0 0 {name=p_core_X sig_type=std_logic lab=X_I}
C {lab_pin.sym} 150 -60 0 0 {name=p_core_XN sig_type=std_logic lab=XN_OUT}
C {lab_pin.sym} 150 -40 0 0 {name=p_core_YP sig_type=std_logic lab=YP_OUT}
C {lab_pin.sym} 150 -20 0 0 {name=p_core_Y sig_type=std_logic lab=Y_I}
C {lab_pin.sym} 150 0 0 0 {name=p_core_YN sig_type=std_logic lab=YN_OUT}
C {lab_pin.sym} 150 20 0 0 {name=p_core_ZP sig_type=std_logic lab=ZP_OUT}
C {lab_pin.sym} 150 40 0 0 {name=p_core_Z sig_type=std_logic lab=Z_I}
C {lab_pin.sym} 150 60 0 0 {name=p_core_ZN sig_type=std_logic lab=ZN_OUT}
C {lab_pin.sym} -150 -60 0 0 {name=p_core_S2P sig_type=std_logic lab=S2P_I}
C {lab_pin.sym} -150 -40 0 0 {name=p_core_S2N sig_type=std_logic lab=S2N_I}
C {lab_pin.sym} -150 40 0 0 {name=p_core_S4P sig_type=std_logic lab=S4P_I}
C {lab_pin.sym} -150 60 0 0 {name=p_core_S4N sig_type=std_logic lab=S4N_I}
C {lab_pin.sym} -150 0 0 0 {name=p_core_S3P sig_type=std_logic lab=S3P_I}
C {lab_pin.sym} -150 20 0 0 {name=p_core_S3N sig_type=std_logic lab=S3N_I}
C {lab_pin.sym} -150 -100 0 0 {name=p_core_S1P sig_type=std_logic lab=S1P_I}
C {lab_pin.sym} -150 -80 0 0 {name=p_core_S1N sig_type=std_logic lab=S1N_I}
C {a_zonetic2026/XSCHEM_v2/ESD_CDM.sym} -900 -700 0 0 {name=x_esd_S1P}
C {lab_pin.sym} -990 -700 0 0 {name=p_esd_S1P_PAD sig_type=std_logic lab=S1P}
C {lab_pin.sym} -810 -700 0 0 {name=p_esd_S1P_CORE sig_type=std_logic lab=S1P_I}
C {lab_pin.sym} -940 -750 0 0 {name=p_esd_S1P_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} -940 -650 0 0 {name=p_esd_S1P_VSS sig_type=std_logic lab=VSS}
C {a_zonetic2026/XSCHEM_v2/ESD_CDM.sym} -900 -480 0 0 {name=x_esd_S1N}
C {lab_pin.sym} -990 -480 0 0 {name=p_esd_S1N_PAD sig_type=std_logic lab=S1N}
C {lab_pin.sym} -810 -480 0 0 {name=p_esd_S1N_CORE sig_type=std_logic lab=S1N_I}
C {lab_pin.sym} -940 -530 0 0 {name=p_esd_S1N_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} -940 -430 0 0 {name=p_esd_S1N_VSS sig_type=std_logic lab=VSS}
C {a_zonetic2026/XSCHEM_v2/ESD_CDM.sym} -900 -260 0 0 {name=x_esd_S2P}
C {lab_pin.sym} -990 -260 0 0 {name=p_esd_S2P_PAD sig_type=std_logic lab=S2P}
C {lab_pin.sym} -810 -260 0 0 {name=p_esd_S2P_CORE sig_type=std_logic lab=S2P_I}
C {lab_pin.sym} -940 -310 0 0 {name=p_esd_S2P_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} -940 -210 0 0 {name=p_esd_S2P_VSS sig_type=std_logic lab=VSS}
C {a_zonetic2026/XSCHEM_v2/ESD_CDM.sym} -900 -40 0 0 {name=x_esd_S2N}
C {lab_pin.sym} -990 -40 0 0 {name=p_esd_S2N_PAD sig_type=std_logic lab=S2N}
C {lab_pin.sym} -810 -40 0 0 {name=p_esd_S2N_CORE sig_type=std_logic lab=S2N_I}
C {lab_pin.sym} -940 -90 0 0 {name=p_esd_S2N_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} -940 10 0 0 {name=p_esd_S2N_VSS sig_type=std_logic lab=VSS}
C {a_zonetic2026/XSCHEM_v2/ESD_CDM.sym} -900 180 0 0 {name=x_esd_S3P}
C {lab_pin.sym} -990 180 0 0 {name=p_esd_S3P_PAD sig_type=std_logic lab=S3P}
C {lab_pin.sym} -810 180 0 0 {name=p_esd_S3P_CORE sig_type=std_logic lab=S3P_I}
C {lab_pin.sym} -940 130 0 0 {name=p_esd_S3P_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} -940 230 0 0 {name=p_esd_S3P_VSS sig_type=std_logic lab=VSS}
C {a_zonetic2026/XSCHEM_v2/ESD_CDM.sym} -900 400 0 0 {name=x_esd_S3N}
C {lab_pin.sym} -990 400 0 0 {name=p_esd_S3N_PAD sig_type=std_logic lab=S3N}
C {lab_pin.sym} -810 400 0 0 {name=p_esd_S3N_CORE sig_type=std_logic lab=S3N_I}
C {lab_pin.sym} -940 350 0 0 {name=p_esd_S3N_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} -940 450 0 0 {name=p_esd_S3N_VSS sig_type=std_logic lab=VSS}
C {a_zonetic2026/XSCHEM_v2/ESD_CDM.sym} -900 620 0 0 {name=x_esd_S4P}
C {lab_pin.sym} -990 620 0 0 {name=p_esd_S4P_PAD sig_type=std_logic lab=S4P}
C {lab_pin.sym} -810 620 0 0 {name=p_esd_S4P_CORE sig_type=std_logic lab=S4P_I}
C {lab_pin.sym} -940 570 0 0 {name=p_esd_S4P_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} -940 670 0 0 {name=p_esd_S4P_VSS sig_type=std_logic lab=VSS}
C {a_zonetic2026/XSCHEM_v2/ESD_CDM.sym} -900 840 0 0 {name=x_esd_S4N}
C {lab_pin.sym} -990 840 0 0 {name=p_esd_S4N_PAD sig_type=std_logic lab=S4N}
C {lab_pin.sym} -810 840 0 0 {name=p_esd_S4N_CORE sig_type=std_logic lab=S4N_I}
C {lab_pin.sym} -940 790 0 0 {name=p_esd_S4N_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} -940 890 0 0 {name=p_esd_S4N_VSS sig_type=std_logic lab=VSS}
C {a_zonetic2026/XSCHEM_v2/ESD_CDM.sym} -900 1060 0 0 {name=x_esd_X}
C {lab_pin.sym} -990 1060 0 0 {name=p_esd_X_PAD sig_type=std_logic lab=X}
C {lab_pin.sym} -810 1060 0 0 {name=p_esd_X_CORE sig_type=std_logic lab=X_I}
C {lab_pin.sym} -940 1010 0 0 {name=p_esd_X_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} -940 1110 0 0 {name=p_esd_X_VSS sig_type=std_logic lab=VSS}
C {a_zonetic2026/XSCHEM_v2/ESD_CDM.sym} -900 1280 0 0 {name=x_esd_Y}
C {lab_pin.sym} -990 1280 0 0 {name=p_esd_Y_PAD sig_type=std_logic lab=Y}
C {lab_pin.sym} -810 1280 0 0 {name=p_esd_Y_CORE sig_type=std_logic lab=Y_I}
C {lab_pin.sym} -940 1230 0 0 {name=p_esd_Y_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} -940 1330 0 0 {name=p_esd_Y_VSS sig_type=std_logic lab=VSS}
C {a_zonetic2026/XSCHEM_v2/ESD_CDM.sym} -900 1500 0 0 {name=x_esd_Z}
C {lab_pin.sym} -990 1500 0 0 {name=p_esd_Z_PAD sig_type=std_logic lab=Z}
C {lab_pin.sym} -810 1500 0 0 {name=p_esd_Z_CORE sig_type=std_logic lab=Z_I}
C {lab_pin.sym} -940 1450 0 0 {name=p_esd_Z_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} -940 1550 0 0 {name=p_esd_Z_VSS sig_type=std_logic lab=VSS}
C {devices/code.sym} 700 700 0 0 {name=DESACOPLE only_toplevel=true value="
* Decoupling capacitors: NMOS and PMOS in inversion dropped into
* the gaps between macros. WRITTEN BY scripts/decap_fill.py -- do
* not edit by hand: it must be exactly what is in the GDS.
XMdecn0 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn1 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn2 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn3 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn4 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn5 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn6 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn7 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn8 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn9 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn10 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn11 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn12 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp13 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp14 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp15 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp16 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp17 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp18 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp19 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp20 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp21 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp22 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp23 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp24 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn25 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn26 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn27 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp28 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp29 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn30 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn31 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn32 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp33 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp34 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn35 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn36 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn37 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp38 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp39 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn40 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn41 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp42 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp43 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn44 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn45 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp46 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp47 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn48 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn49 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp50 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp51 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn52 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn53 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp54 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp55 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn56 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn57 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp58 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp59 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn60 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn61 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp62 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp63 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn64 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn65 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp66 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp67 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn68 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn69 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp70 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp71 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn72 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn73 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp74 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp75 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn76 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn77 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp78 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp79 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn80 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn81 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp82 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp83 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn84 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn85 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp86 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp87 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn88 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn89 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp90 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp91 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn92 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn93 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp94 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp95 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn96 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn97 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp98 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp99 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn100 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn101 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp102 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp103 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn104 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn105 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp106 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp107 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn108 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn109 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp110 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp111 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn112 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn113 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp114 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp115 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn116 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn117 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp118 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp119 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn120 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn121 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp122 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp123 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn124 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp125 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn126 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp127 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn128 VSS VDD VSS VSS nfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecp129 VDD VSS VDD VDD pfet_06v0 L=2.0u W=18.0u nf=1 m=1
XMdecn130 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp131 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn132 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp133 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn134 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp135 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn136 VSS VDD VSS VSS nfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecp137 VDD VSS VDD VDD pfet_06v0 L=2.0u W=9.75u nf=1 m=1
XMdecn138 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn139 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp140 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp141 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn142 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn143 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp144 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp145 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn146 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn147 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp148 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp149 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn150 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp151 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn152 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp153 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecn154 VSS VDD VSS VSS nfet_06v0 L=2.0u W=1.0u nf=1 m=1
XMdecp155 VDD VSS VDD VDD pfet_06v0 L=2.0u W=1.0u nf=1 m=1
"}
C {devices/iopin.sym} -1600 -800 0 0 {name=port_S1N lab=S1N}
C {devices/iopin.sym} -1600 -780 0 0 {name=port_S1P lab=S1P}
C {devices/iopin.sym} -1600 -760 0 0 {name=port_S2N lab=S2N}
C {devices/iopin.sym} -1600 -740 0 0 {name=port_S2P lab=S2P}
C {devices/iopin.sym} -1600 -720 0 0 {name=port_S3N lab=S3N}
C {devices/iopin.sym} -1600 -700 0 0 {name=port_S3P lab=S3P}
C {devices/iopin.sym} -1600 -680 0 0 {name=port_S4N lab=S4N}
C {devices/iopin.sym} -1600 -660 0 0 {name=port_S4P lab=S4P}
C {devices/iopin.sym} -1600 -640 0 0 {name=port_VDD lab=VDD}
C {devices/iopin.sym} -1600 -620 0 0 {name=port_VSS lab=VSS}
C {devices/iopin.sym} -1600 -600 0 0 {name=port_X lab=X}
C {devices/opin.sym} -1600 -580 0 0 {name=port_XN_CS lab=XN_CS}
C {devices/opin.sym} -1600 -560 0 0 {name=port_XN_IE lab=XN_IE}
C {devices/ipin.sym} -1600 -540 0 0 {name=port_XN_IN lab=XN_IN}
C {devices/opin.sym} -1600 -520 0 0 {name=port_XN_OE lab=XN_OE}
C {devices/opin.sym} -1600 -500 0 0 {name=port_XN_OUT lab=XN_OUT}
C {devices/opin.sym} -1600 -480 0 0 {name=port_XN_PD lab=XN_PD}
C {devices/opin.sym} -1600 -460 0 0 {name=port_XN_PDRV0 lab=XN_PDRV0}
C {devices/opin.sym} -1600 -440 0 0 {name=port_XN_PDRV1 lab=XN_PDRV1}
C {devices/opin.sym} -1600 -420 0 0 {name=port_XN_PU lab=XN_PU}
C {devices/opin.sym} -1600 -400 0 0 {name=port_XN_SL lab=XN_SL}
C {devices/opin.sym} -1600 -380 0 0 {name=port_XP_CS lab=XP_CS}
C {devices/opin.sym} -1600 -360 0 0 {name=port_XP_IE lab=XP_IE}
C {devices/ipin.sym} -1600 -340 0 0 {name=port_XP_IN lab=XP_IN}
C {devices/opin.sym} -1600 -320 0 0 {name=port_XP_OE lab=XP_OE}
C {devices/opin.sym} -1600 -300 0 0 {name=port_XP_OUT lab=XP_OUT}
C {devices/opin.sym} -1600 -280 0 0 {name=port_XP_PD lab=XP_PD}
C {devices/opin.sym} -1600 -260 0 0 {name=port_XP_PDRV0 lab=XP_PDRV0}
C {devices/opin.sym} -1600 -240 0 0 {name=port_XP_PDRV1 lab=XP_PDRV1}
C {devices/opin.sym} -1600 -220 0 0 {name=port_XP_PU lab=XP_PU}
C {devices/opin.sym} -1600 -200 0 0 {name=port_XP_SL lab=XP_SL}
C {devices/iopin.sym} -1600 -180 0 0 {name=port_Y lab=Y}
C {devices/opin.sym} -1600 -160 0 0 {name=port_YN_CS lab=YN_CS}
C {devices/opin.sym} -1600 -140 0 0 {name=port_YN_IE lab=YN_IE}
C {devices/ipin.sym} -1600 -120 0 0 {name=port_YN_IN lab=YN_IN}
C {devices/opin.sym} -1600 -100 0 0 {name=port_YN_OE lab=YN_OE}
C {devices/opin.sym} -1600 -80 0 0 {name=port_YN_OUT lab=YN_OUT}
C {devices/opin.sym} -1600 -60 0 0 {name=port_YN_PD lab=YN_PD}
C {devices/opin.sym} -1600 -40 0 0 {name=port_YN_PDRV0 lab=YN_PDRV0}
C {devices/opin.sym} -1600 -20 0 0 {name=port_YN_PDRV1 lab=YN_PDRV1}
C {devices/opin.sym} -1600 0 0 0 {name=port_YN_PU lab=YN_PU}
C {devices/opin.sym} -1600 20 0 0 {name=port_YN_SL lab=YN_SL}
C {devices/opin.sym} -1600 40 0 0 {name=port_YP_CS lab=YP_CS}
C {devices/opin.sym} -1600 60 0 0 {name=port_YP_IE lab=YP_IE}
C {devices/ipin.sym} -1600 80 0 0 {name=port_YP_IN lab=YP_IN}
C {devices/opin.sym} -1600 100 0 0 {name=port_YP_OE lab=YP_OE}
C {devices/opin.sym} -1600 120 0 0 {name=port_YP_OUT lab=YP_OUT}
C {devices/opin.sym} -1600 140 0 0 {name=port_YP_PD lab=YP_PD}
C {devices/opin.sym} -1600 160 0 0 {name=port_YP_PDRV0 lab=YP_PDRV0}
C {devices/opin.sym} -1600 180 0 0 {name=port_YP_PDRV1 lab=YP_PDRV1}
C {devices/opin.sym} -1600 200 0 0 {name=port_YP_PU lab=YP_PU}
C {devices/opin.sym} -1600 220 0 0 {name=port_YP_SL lab=YP_SL}
C {devices/iopin.sym} -1600 240 0 0 {name=port_Z lab=Z}
C {devices/opin.sym} -1600 260 0 0 {name=port_ZN_CS lab=ZN_CS}
C {devices/opin.sym} -1600 280 0 0 {name=port_ZN_IE lab=ZN_IE}
C {devices/ipin.sym} -1600 300 0 0 {name=port_ZN_IN lab=ZN_IN}
C {devices/opin.sym} -1600 320 0 0 {name=port_ZN_OE lab=ZN_OE}
C {devices/opin.sym} -1600 340 0 0 {name=port_ZN_OUT lab=ZN_OUT}
C {devices/opin.sym} -1600 360 0 0 {name=port_ZN_PD lab=ZN_PD}
C {devices/opin.sym} -1600 380 0 0 {name=port_ZN_PDRV0 lab=ZN_PDRV0}
C {devices/opin.sym} -1600 400 0 0 {name=port_ZN_PDRV1 lab=ZN_PDRV1}
C {devices/opin.sym} -1600 420 0 0 {name=port_ZN_PU lab=ZN_PU}
C {devices/opin.sym} -1600 440 0 0 {name=port_ZN_SL lab=ZN_SL}
C {devices/opin.sym} -1600 460 0 0 {name=port_ZP_CS lab=ZP_CS}
C {devices/opin.sym} -1600 480 0 0 {name=port_ZP_IE lab=ZP_IE}
C {devices/ipin.sym} -1600 500 0 0 {name=port_ZP_IN lab=ZP_IN}
C {devices/opin.sym} -1600 520 0 0 {name=port_ZP_OE lab=ZP_OE}
C {devices/opin.sym} -1600 540 0 0 {name=port_ZP_OUT lab=ZP_OUT}
C {devices/opin.sym} -1600 560 0 0 {name=port_ZP_PD lab=ZP_PD}
C {devices/opin.sym} -1600 580 0 0 {name=port_ZP_PDRV0 lab=ZP_PDRV0}
C {devices/opin.sym} -1600 600 0 0 {name=port_ZP_PDRV1 lab=ZP_PDRV1}
C {devices/opin.sym} -1600 620 0 0 {name=port_ZP_PU lab=ZP_PU}
C {devices/opin.sym} -1600 640 0 0 {name=port_ZP_SL lab=ZP_SL}
C {symbols/rm2.sym} 2000 -800 0 0 {name=R_XN_CS
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2000 -830 0 0 {name=p_r_XN_CS_P sig_type=std_logic lab=XN_CS}
C {lab_pin.sym} 2000 -770 0 0 {name=p_r_XN_CS_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2120 -800 0 0 {name=R_XN_IE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2120 -830 0 0 {name=p_r_XN_IE_P sig_type=std_logic lab=XN_IE}
C {lab_pin.sym} 2120 -770 0 0 {name=p_r_XN_IE_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2240 -800 0 0 {name=R_XN_OE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2240 -830 0 0 {name=p_r_XN_OE_P sig_type=std_logic lab=XN_OE}
C {lab_pin.sym} 2240 -770 0 0 {name=p_r_XN_OE_M sig_type=std_logic lab=VDD}
C {symbols/rm2.sym} 2360 -800 0 0 {name=R_XN_PD
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2360 -830 0 0 {name=p_r_XN_PD_P sig_type=std_logic lab=XN_PD}
C {lab_pin.sym} 2360 -770 0 0 {name=p_r_XN_PD_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2480 -800 0 0 {name=R_XN_PDRV0
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2480 -830 0 0 {name=p_r_XN_PDRV0_P sig_type=std_logic lab=XN_PDRV0}
C {lab_pin.sym} 2480 -770 0 0 {name=p_r_XN_PDRV0_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2600 -800 0 0 {name=R_XN_PDRV1
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2600 -830 0 0 {name=p_r_XN_PDRV1_P sig_type=std_logic lab=XN_PDRV1}
C {lab_pin.sym} 2600 -770 0 0 {name=p_r_XN_PDRV1_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2720 -800 0 0 {name=R_XN_PU
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2720 -830 0 0 {name=p_r_XN_PU_P sig_type=std_logic lab=XN_PU}
C {lab_pin.sym} 2720 -770 0 0 {name=p_r_XN_PU_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2840 -800 0 0 {name=R_XN_SL
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2840 -830 0 0 {name=p_r_XN_SL_P sig_type=std_logic lab=XN_SL}
C {lab_pin.sym} 2840 -770 0 0 {name=p_r_XN_SL_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2000 -660 0 0 {name=R_XP_CS
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2000 -690 0 0 {name=p_r_XP_CS_P sig_type=std_logic lab=XP_CS}
C {lab_pin.sym} 2000 -630 0 0 {name=p_r_XP_CS_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2120 -660 0 0 {name=R_XP_IE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2120 -690 0 0 {name=p_r_XP_IE_P sig_type=std_logic lab=XP_IE}
C {lab_pin.sym} 2120 -630 0 0 {name=p_r_XP_IE_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2240 -660 0 0 {name=R_XP_OE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2240 -690 0 0 {name=p_r_XP_OE_P sig_type=std_logic lab=XP_OE}
C {lab_pin.sym} 2240 -630 0 0 {name=p_r_XP_OE_M sig_type=std_logic lab=VDD}
C {symbols/rm2.sym} 2360 -660 0 0 {name=R_XP_PD
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2360 -690 0 0 {name=p_r_XP_PD_P sig_type=std_logic lab=XP_PD}
C {lab_pin.sym} 2360 -630 0 0 {name=p_r_XP_PD_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2480 -660 0 0 {name=R_XP_PDRV0
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2480 -690 0 0 {name=p_r_XP_PDRV0_P sig_type=std_logic lab=XP_PDRV0}
C {lab_pin.sym} 2480 -630 0 0 {name=p_r_XP_PDRV0_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2600 -660 0 0 {name=R_XP_PDRV1
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2600 -690 0 0 {name=p_r_XP_PDRV1_P sig_type=std_logic lab=XP_PDRV1}
C {lab_pin.sym} 2600 -630 0 0 {name=p_r_XP_PDRV1_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2720 -660 0 0 {name=R_XP_PU
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2720 -690 0 0 {name=p_r_XP_PU_P sig_type=std_logic lab=XP_PU}
C {lab_pin.sym} 2720 -630 0 0 {name=p_r_XP_PU_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2840 -660 0 0 {name=R_XP_SL
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2840 -690 0 0 {name=p_r_XP_SL_P sig_type=std_logic lab=XP_SL}
C {lab_pin.sym} 2840 -630 0 0 {name=p_r_XP_SL_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2000 -520 0 0 {name=R_YN_CS
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2000 -550 0 0 {name=p_r_YN_CS_P sig_type=std_logic lab=YN_CS}
C {lab_pin.sym} 2000 -490 0 0 {name=p_r_YN_CS_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2120 -520 0 0 {name=R_YN_IE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2120 -550 0 0 {name=p_r_YN_IE_P sig_type=std_logic lab=YN_IE}
C {lab_pin.sym} 2120 -490 0 0 {name=p_r_YN_IE_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2240 -520 0 0 {name=R_YN_OE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2240 -550 0 0 {name=p_r_YN_OE_P sig_type=std_logic lab=YN_OE}
C {lab_pin.sym} 2240 -490 0 0 {name=p_r_YN_OE_M sig_type=std_logic lab=VDD}
C {symbols/rm2.sym} 2360 -520 0 0 {name=R_YN_PD
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2360 -550 0 0 {name=p_r_YN_PD_P sig_type=std_logic lab=YN_PD}
C {lab_pin.sym} 2360 -490 0 0 {name=p_r_YN_PD_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2480 -520 0 0 {name=R_YN_PDRV0
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2480 -550 0 0 {name=p_r_YN_PDRV0_P sig_type=std_logic lab=YN_PDRV0}
C {lab_pin.sym} 2480 -490 0 0 {name=p_r_YN_PDRV0_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2600 -520 0 0 {name=R_YN_PDRV1
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2600 -550 0 0 {name=p_r_YN_PDRV1_P sig_type=std_logic lab=YN_PDRV1}
C {lab_pin.sym} 2600 -490 0 0 {name=p_r_YN_PDRV1_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2720 -520 0 0 {name=R_YN_PU
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2720 -550 0 0 {name=p_r_YN_PU_P sig_type=std_logic lab=YN_PU}
C {lab_pin.sym} 2720 -490 0 0 {name=p_r_YN_PU_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2840 -520 0 0 {name=R_YN_SL
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2840 -550 0 0 {name=p_r_YN_SL_P sig_type=std_logic lab=YN_SL}
C {lab_pin.sym} 2840 -490 0 0 {name=p_r_YN_SL_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2000 -380 0 0 {name=R_YP_CS
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2000 -410 0 0 {name=p_r_YP_CS_P sig_type=std_logic lab=YP_CS}
C {lab_pin.sym} 2000 -350 0 0 {name=p_r_YP_CS_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2120 -380 0 0 {name=R_YP_IE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2120 -410 0 0 {name=p_r_YP_IE_P sig_type=std_logic lab=YP_IE}
C {lab_pin.sym} 2120 -350 0 0 {name=p_r_YP_IE_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2240 -380 0 0 {name=R_YP_OE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2240 -410 0 0 {name=p_r_YP_OE_P sig_type=std_logic lab=YP_OE}
C {lab_pin.sym} 2240 -350 0 0 {name=p_r_YP_OE_M sig_type=std_logic lab=VDD}
C {symbols/rm2.sym} 2360 -380 0 0 {name=R_YP_PD
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2360 -410 0 0 {name=p_r_YP_PD_P sig_type=std_logic lab=YP_PD}
C {lab_pin.sym} 2360 -350 0 0 {name=p_r_YP_PD_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2480 -380 0 0 {name=R_YP_PDRV0
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2480 -410 0 0 {name=p_r_YP_PDRV0_P sig_type=std_logic lab=YP_PDRV0}
C {lab_pin.sym} 2480 -350 0 0 {name=p_r_YP_PDRV0_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2600 -380 0 0 {name=R_YP_PDRV1
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2600 -410 0 0 {name=p_r_YP_PDRV1_P sig_type=std_logic lab=YP_PDRV1}
C {lab_pin.sym} 2600 -350 0 0 {name=p_r_YP_PDRV1_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2720 -380 0 0 {name=R_YP_PU
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2720 -410 0 0 {name=p_r_YP_PU_P sig_type=std_logic lab=YP_PU}
C {lab_pin.sym} 2720 -350 0 0 {name=p_r_YP_PU_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2840 -380 0 0 {name=R_YP_SL
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2840 -410 0 0 {name=p_r_YP_SL_P sig_type=std_logic lab=YP_SL}
C {lab_pin.sym} 2840 -350 0 0 {name=p_r_YP_SL_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2000 -240 0 0 {name=R_ZN_CS
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2000 -270 0 0 {name=p_r_ZN_CS_P sig_type=std_logic lab=ZN_CS}
C {lab_pin.sym} 2000 -210 0 0 {name=p_r_ZN_CS_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2120 -240 0 0 {name=R_ZN_IE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2120 -270 0 0 {name=p_r_ZN_IE_P sig_type=std_logic lab=ZN_IE}
C {lab_pin.sym} 2120 -210 0 0 {name=p_r_ZN_IE_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2240 -240 0 0 {name=R_ZN_OE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2240 -270 0 0 {name=p_r_ZN_OE_P sig_type=std_logic lab=ZN_OE}
C {lab_pin.sym} 2240 -210 0 0 {name=p_r_ZN_OE_M sig_type=std_logic lab=VDD}
C {symbols/rm2.sym} 2360 -240 0 0 {name=R_ZN_PD
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2360 -270 0 0 {name=p_r_ZN_PD_P sig_type=std_logic lab=ZN_PD}
C {lab_pin.sym} 2360 -210 0 0 {name=p_r_ZN_PD_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2480 -240 0 0 {name=R_ZN_PDRV0
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2480 -270 0 0 {name=p_r_ZN_PDRV0_P sig_type=std_logic lab=ZN_PDRV0}
C {lab_pin.sym} 2480 -210 0 0 {name=p_r_ZN_PDRV0_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2600 -240 0 0 {name=R_ZN_PDRV1
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2600 -270 0 0 {name=p_r_ZN_PDRV1_P sig_type=std_logic lab=ZN_PDRV1}
C {lab_pin.sym} 2600 -210 0 0 {name=p_r_ZN_PDRV1_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2720 -240 0 0 {name=R_ZN_PU
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2720 -270 0 0 {name=p_r_ZN_PU_P sig_type=std_logic lab=ZN_PU}
C {lab_pin.sym} 2720 -210 0 0 {name=p_r_ZN_PU_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2840 -240 0 0 {name=R_ZN_SL
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2840 -270 0 0 {name=p_r_ZN_SL_P sig_type=std_logic lab=ZN_SL}
C {lab_pin.sym} 2840 -210 0 0 {name=p_r_ZN_SL_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2000 -100 0 0 {name=R_ZP_CS
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2000 -130 0 0 {name=p_r_ZP_CS_P sig_type=std_logic lab=ZP_CS}
C {lab_pin.sym} 2000 -70 0 0 {name=p_r_ZP_CS_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2120 -100 0 0 {name=R_ZP_IE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2120 -130 0 0 {name=p_r_ZP_IE_P sig_type=std_logic lab=ZP_IE}
C {lab_pin.sym} 2120 -70 0 0 {name=p_r_ZP_IE_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2240 -100 0 0 {name=R_ZP_OE
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2240 -130 0 0 {name=p_r_ZP_OE_P sig_type=std_logic lab=ZP_OE}
C {lab_pin.sym} 2240 -70 0 0 {name=p_r_ZP_OE_M sig_type=std_logic lab=VDD}
C {symbols/rm2.sym} 2360 -100 0 0 {name=R_ZP_PD
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2360 -130 0 0 {name=p_r_ZP_PD_P sig_type=std_logic lab=ZP_PD}
C {lab_pin.sym} 2360 -70 0 0 {name=p_r_ZP_PD_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2480 -100 0 0 {name=R_ZP_PDRV0
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2480 -130 0 0 {name=p_r_ZP_PDRV0_P sig_type=std_logic lab=ZP_PDRV0}
C {lab_pin.sym} 2480 -70 0 0 {name=p_r_ZP_PDRV0_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2600 -100 0 0 {name=R_ZP_PDRV1
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2600 -130 0 0 {name=p_r_ZP_PDRV1_P sig_type=std_logic lab=ZP_PDRV1}
C {lab_pin.sym} 2600 -70 0 0 {name=p_r_ZP_PDRV1_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2720 -100 0 0 {name=R_ZP_PU
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2720 -130 0 0 {name=p_r_ZP_PU_P sig_type=std_logic lab=ZP_PU}
C {lab_pin.sym} 2720 -70 0 0 {name=p_r_ZP_PU_M sig_type=std_logic lab=VSS}
C {symbols/rm2.sym} 2840 -100 0 0 {name=R_ZP_SL
W=0.38e-6
L=1e-6
model=rm2
spiceprefix=X
m=1}
C {lab_pin.sym} 2840 -130 0 0 {name=p_r_ZP_SL_P sig_type=std_logic lab=ZP_SL}
C {lab_pin.sym} 2840 -70 0 0 {name=p_r_ZP_SL_M sig_type=std_logic lab=VSS}
