v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {devices/code.sym} -1500 -700 0 0 {name=MODELS1 only_toplevel=true
format="tcleval( @value )"
value="
.include $::180MCU_MODELS/design.ngspice
.lib $::180MCU_MODELS/sm141064.ngspice typical
.lib $::180MCU_MODELS/sm141064.ngspice cap_mim
.lib $::180MCU_MODELS/sm141064.ngspice res_typical
.lib $::180MCU_MODELS/sm141064.ngspice moscap_typical
.lib $::180MCU_MODELS/sm141064.ngspice mimcap_typical
.lib $::180MCU_MODELS/sm141064.ngspice diode_typical
"}
C {devices/code.sym} -700 -700 0 0 {name=ESTIMULO only_toplevel=true
value="
* THE FOUR SENSORS IN SPACE, AND THE GRADIENT THEY MEASURE.
*
* They are not four axes in a plane: they are four POSITIONS. They sit at the
* un tetraedro regular inscrito en un cubo -- dos en esquinas opuestas del plano
* lower z plane and the other two on the opposite corners of the upper one:
*
*                S1 .--------. .              z ^   y
*                  /|       /| .                |  /
*             S2 .  |    . '  |                 | /
*                |  |  '      |                 +----> x
*                |  '---------|--. S4
*                | /          | /
*             S3 '------------'
*
*   sensor   cubo [0,1]      centrado en +-1     plano z
*     S1     (0, 1, 1)        (-1, +1, +1)        superior
*     S2     (1, 0, 1)        (+1, -1, +1)        superior
*     S3     (0, 0, 0)        (-1, -1, -1)        inferior
*     S4     (1, 1, 0)        (+1, +1, -1)        inferior
*
* All six edges are the same length (2*sqrt(2) in half cube sides), so it is a
* REGULAR tetrahedron and the centroid falls on the origin. That is what makes
* the arrangement useful: the four position vectors are mutually ORTHOGONAL
* componente a componente -- suma(u_a * u_b) sale diagonal, 4 en la traza y 0
* out -- so from the four readings the three components of the
* gradiente sin resolver ningun sistema:
*
*     gx = (-b1 +b2 -b3 +b4)/4
*     gy = (+b1 -b2 -b3 +b4)/4
*     gz = (+b1 +b2 -b3 -b4)/4
*
* THE STIMULUS. A field with a uniform gradient: what each sensor reads is the
* projection of ITS POSITION onto the gradient direction. Sweeping `ang` from
* 0 a 360 esa direccion da una vuelta entera dentro de un plano, y `tilt` elige
* cual:
*
*     tilt = 0   -> the gradient turns in the X-Z plane   (what we want to measure)
*     tilt = 90  -> gira en el plano X-Y
*
* The sqrt(2) normalisation is so that, turning within a plane
* coordenado, el maximo de b sea exactamente v(amp): asi `amp` sigue siendo dR/R
* end to end, as in the other benches, and the figures are comparable.
Vamp amp 0 0.02
Vang ang 0 0
Vtilt tilt 0 0

Bgx gx 0 v='cos(v(ang)*3.14159265358979/180)'
Bgy gy 0 v='sin(v(ang)*3.14159265358979/180)*sin(v(tilt)*3.14159265358979/180)'
Bgz gz 0 v='sin(v(ang)*3.14159265358979/180)*cos(v(tilt)*3.14159265358979/180)'

Bb1 b1 0 v='v(amp)*(-v(gx) +v(gy) +v(gz))/1.41421356237'
Bb2 b2 0 v='v(amp)*( v(gx) -v(gy) +v(gz))/1.41421356237'
Bb3 b3 0 v='v(amp)*(-v(gx) -v(gy) -v(gz))/1.41421356237'
Bb4 b4 0 v='v(amp)*( v(gx) +v(gy) -v(gz))/1.41421356237'

* THE FOUR BRIDGES, 1 Mohm per arm and all four arms moving at once:
*
*     VEXC --R(1-b)-- SkP --R(1+b)-- GND      V(SkP) = VEXC*(1+b)/2
*     VEXC --R(1+b)-- SkN --R(1-b)-- GND      V(SkN) = VEXC*(1-b)/2
*
* from which Vdiff = VEXC*b and **Vcm = VEXC/2 exactly, independent of b**. The
* second matters: if the common mode moved with the signal it would mix with
* these cells' common-mode sensitivity and there would be no way to separate the
* dos cosas al leer la curva.
*
* They go as behavioural resistors in a code block, not as swept symbols:
* `dc` takes two nested sources at most and here there are
* SIXTEEN resistors that must all move at once and consistently.
R1a VEXC S1P r='1meg*(1-v(b1))'
R1b S1P  GND r='1meg*(1+v(b1))'
R1c VEXC S1N r='1meg*(1+v(b1))'
R1d S1N  GND r='1meg*(1-v(b1))'
R2a VEXC S2P r='1meg*(1-v(b2))'
R2b S2P  GND r='1meg*(1+v(b2))'
R2c VEXC S2N r='1meg*(1+v(b2))'
R2d S2N  GND r='1meg*(1-v(b2))'
R3a VEXC S3P r='1meg*(1-v(b3))'
R3b S3P  GND r='1meg*(1+v(b3))'
R3c VEXC S3N r='1meg*(1+v(b3))'
R3d S3N  GND r='1meg*(1-v(b3))'
R4a VEXC S4P r='1meg*(1-v(b4))'
R4b S4P  GND r='1meg*(1+v(b4))'
R4c VEXC S4N r='1meg*(1+v(b4))'
R4d S4N  GND r='1meg*(1-v(b4))'
"}
C {devices/code.sym} 300 -700 0 0 {name=FUENTES only_toplevel=false
value="
* Sensor excitation and chip supply, both 5 V. VD measures the chip current.
V1 VEXC 0 5
VD VDDD 0 5
"}
C {devices/code.sym} 450 -700 0 0 {name=DUT only_toplevel=false
value="
* The device under test is whatever dut.spice holds -- run_b26a_final.sh copies
* dut_esq.spice or dut_lay.spice there. Same node names in both: sensors S1P..S4N,
* outputs X Y Z XP XN YP YN ZP ZN, supply VDDD.
.include ../../dut.spice
"}
C {devices/code.sym} 600 -700 0 0 {name=SIM only_toplevel=false
value="
* The same three sweeps run twice by run_b26a_final.sh: once with dut.spice =
* dut_esq.spice -- the final schematic -- and once with dut_lay.spice -- the
* extracted layout. Each run writes test_B26A_final.raw and the script keeps it
* as esq.raw or lay.raw, which are what the graphs on this sheet load.
* Not one brace in this text: xschem would cut the attribute in half.
.control
save v(X) v(Y) v(Z) v(XP) v(XN) v(YP) v(YN) v(ZP) v(ZN) v(S1P) v(S1N) v(S2P) v(S2N) v(S3P) v(S3N) v(S4P) v(S4N) i(VD)
* Full scale of a typical AMR: dR/R = 2 percent, 100 mV differential. X-Z plane.
alter Vamp = 0.02
alter Vtilt = 0
dc Vang 0 360 1
write test_B26A_final.raw
wrdata ancho.txt v(X) v(Y) v(Z) v(XP) v(XN) v(YP) v(YN) v(ZP) v(ZN) v(S1P) v(S1N) v(S2P) v(S2N) v(S3P) v(S3N) v(S4P) v(S4N) i(VD)
* Fine window: dR/R = 50 ppm, 250 uV differential.
alter Vamp = 50u
dc Vang 0 360 1
wrdata fino.txt v(X) v(Y) v(Z) v(XP) v(XN) v(YP) v(YN) v(ZP) v(ZN) v(S1P) v(S1N) v(S2P) v(S2N) v(S3P) v(S3N) v(S4P) v(S4N) i(VD)
* The other plane: X-Y, at full scale.
alter Vamp = 0.02
alter Vtilt = 90
dc Vang 0 360 1
wrdata plano_xy.txt v(X) v(Y) v(Z) v(XP) v(XN) v(YP) v(YN) v(ZP) v(ZN) v(S1P) v(S1N) v(S2P) v(S2N) v(S3P) v(S3N) v(S4P) v(S4N) i(VD)
if $?batchmode = 0
  setplot dc1
  plot v(X) v(Y) v(Z)
  plot v(XP) v(YP)+6 v(ZP)+12
end
.endc
"}
T {B26_A final: the schematic and the extracted layout on the same stimulus} -700 -800 0 0 0.6 0.6 {}
B 2 -700 100 0 400 {flags=graph
y1=0
y2=5
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=0
x2=360
divx=6
subdivx=1
node="X
Y
Z"
color="4 6 8"
dataset=-1
unitx=1
logx=0
logy=0
rawfile=$netlist_dir/esq.raw
sim_type=dc
autoload=1
}
T {SCHEMATIC  B26_A_19pin.sch -- analog test points X Y Z (V) vs field angle (deg)} -700 70 0 0 0.35 0.35 {}
B 2 -700 460 0 760 {flags=graph
y1=0
y2=5
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=0
x2=360
divx=6
subdivx=1
node="XP
YP
ZP"
color="4 6 8"
dataset=-1
unitx=1
logx=0
logy=0
rawfile=$netlist_dir/esq.raw
sim_type=dc
autoload=1
}
T {SCHEMATIC  B26_A_19pin.sch -- XP YP ZP (V), 2 percent, X-Z plane} -700 430 0 0 0.35 0.35 {}
B 2 -700 820 0 1120 {flags=graph
y1=0
y2=5
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=0
x2=360
divx=6
subdivx=1
node="XN
YN
ZN"
color="4 6 8"
dataset=-1
unitx=1
logx=0
logy=0
rawfile=$netlist_dir/esq.raw
sim_type=dc
autoload=1
}
T {SCHEMATIC  B26_A_19pin.sch -- XN YN ZN (V)} -700 790 0 0 0.35 0.35 {}
B 2 60 100 760 400 {flags=graph
y1=0
y2=5
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=0
x2=360
divx=6
subdivx=1
node="X
Y
Z"
color="4 6 8"
dataset=-1
unitx=1
logx=0
logy=0
rawfile=$netlist_dir/lay.raw
sim_type=dc
autoload=1
}
T {LAYOUT  B26_A_hier.gds, extracted -- analog test points X Y Z (V) vs field angle (deg)} 60 70 0 0 0.35 0.35 {}
B 2 60 460 760 760 {flags=graph
y1=0
y2=5
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=0
x2=360
divx=6
subdivx=1
node="XP
YP
ZP"
color="4 6 8"
dataset=-1
unitx=1
logx=0
logy=0
rawfile=$netlist_dir/lay.raw
sim_type=dc
autoload=1
}
T {LAYOUT  B26_A_hier.gds, extracted -- XP YP ZP (V), 2 percent, X-Z plane} 60 430 0 0 0.35 0.35 {}
B 2 60 820 760 1120 {flags=graph
y1=0
y2=5
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=0
x2=360
divx=6
subdivx=1
node="XN
YN
ZN"
color="4 6 8"
dataset=-1
unitx=1
logx=0
logy=0
rawfile=$netlist_dir/lay.raw
sim_type=dc
autoload=1
}
T {LAYOUT  B26_A_hier.gds, extracted -- XN YN ZN (V)} 60 790 0 0 0.35 0.35 {}
