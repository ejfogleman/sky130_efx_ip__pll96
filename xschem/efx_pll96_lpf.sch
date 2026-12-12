v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {C1, C2 Cap scaling
csc:
1 ==> 4.0 pF, 40 pF
0 ==> 2.0 pF, 20 pF } -59.77696300896434 -760 0 0 0.4 0.4 {}
T {Resistor scaling
rsc[1],rsc[0]:
00 ==> R = 47.5 kOhm
01 ==> R = 31.7 kOhm
11 ==> R = 23.7 kOhm} -70 -610 0 0 0.4 0.4 {}
T {vc2: sense-
only node} 250.2230369910357 -620 0 0 0.4 0.4 {}
N 220 -430 330 -430 {
lab=#net1}
N 220 -360 220 -340 {
lab=#net2}
N 180 -390 200 -390 {
lab=vdd}
N 350 -310 370 -310 {
lab=vdd}
N 350 -390 350 -310 {
lab=vdd}
N 350 -390 370 -390 {
lab=vdd}
N 180 -460 180 -390 {
lab=vdd}
N 350 -310 350 -230 {
lab=vdd}
N 350 -230 370 -230 {
lab=vdd}
N 330 -190 390 -190 {
lab=#net1}
N 390 -270 390 -260 {
lab=#net3}
N 220 -280 220 -260 {
lab=#net4}
N 220 -200 220 -160 {
lab=vc}
N 90 -160 220 -160 {
lab=vc}
N 180 -230 200 -230 {
lab=vdd}
N 100 -1170 130 -1170 {
lab=csc}
N 370 -1200 400 -1200 {
lab=vdd}
N 370 -1180 400 -1180 {
lab=csc_bb}
N 370 -1140 400 -1140 {
lab=gnd}
N 390 -430 390 -420 {
lab=vc2}
N 390 -360 390 -340 {
lab=#net5}
N 390 -430 720 -430 {
lab=vc2}
N 390 -200 390 -190 {
lab=#net1}
N 220 -430 220 -420 {
lab=#net1}
N 330 -430 330 -190 {
lab=#net1}
N 180 -460 350 -460 {
lab=vdd}
N 350 -460 350 -390 {
lab=vdd}
N 580 -1170 610 -1170 {
lab=rsc[1:0]}
N 850 -1200 880 -1200 {
lab=vdd}
N 850 -1180 880 -1180 {
lab=rsc_bb[1:0]}
N 850 -1140 880 -1140 {
lab=gnd}
N 390 -190 810 -190 {
lab=#net1}
N 850 -220 870 -220 {
lab=rsc_bb[1]}
N 580 -1240 580 -1170 {
lab=rsc[1:0]}
N 550 -1250 570 -1250 {
lab=rsc[1]}
N 550 -1230 570 -1230 {
lab=rsc[0]}
N 390 -520 390 -430 {
lab=vc2}
N 700 -590 720 -590 {lab=csc_bb}
N 320 -540 390 -540 {lab=vc2}
N 420 -590 440 -590 {lab=csc_b}
N 1100 -590 1120 -590 {lab=csc_bb}
N 820 -590 840 -590 {lab=csc_b}
N 720 -640 720 -590 {lab=csc_bb}
N 1120 -640 1140 -640 {lab=csc_bb}
N 1120 -640 1120 -590 {lab=csc_bb}
N 720 -640 1120 -640 {lab=csc_bb}
N 820 -590 820 -540 {lab=csc_b}
N 420 -590 420 -540 {lab=csc_b}
N 820 -540 1140 -540 {lab=csc_b}
N 420 -540 820 -540 {lab=csc_b}
N 220 -160 970 -160 {
lab=vc}
N 390 -280 390 -270 {
lab=#net3}
N 720 -390 810 -390 {lab=vc2}
N 720 -330 810 -330 {lab=#net3}
N 740 -250 810 -250 {lab=vc2}
N 720 -330 720 -270 {lab=#net3}
N 630 -330 720 -330 {lab=#net3}
N 390 -270 720 -270 {lab=#net3}
N 720 -430 720 -390 {lab=vc2}
N 630 -390 720 -390 {lab=vc2}
N 720 -430 740 -430 {lab=vc2}
N 740 -430 740 -250 {lab=vc2}
N 630 -250 740 -250 {lab=vc2}
N 850 -360 870 -360 {lab=rsc_bb[0]}
N 570 -360 590 -360 {lab=rsc_b[0]}
N 570 -220 590 -220 {lab=rsc_b[1]}
N 330 -950 330 -930 {lab=vc2}
N 330 -850 330 -820 {lab=vdd}
N 330 -760 330 -730 {lab=vdd}
N 270 -730 330 -730 {lab=vdd}
N 330 -870 330 -850 {lab=vdd}
N 330 -1050 330 -1030 {lab=vdd}
N 270 -850 270 -730 {lab=vdd}
N 270 -1050 270 -850 {lab=vdd}
N 330 -970 330 -950 {lab=vc2}
N 270 -850 330 -850 {lab=vdd}
N 270 -1050 330 -1050 {lab=vdd}
N 390 -950 390 -790 {lab=vc2}
N 330 -950 390 -950 {lab=vc2}
N 370 -790 390 -790 {lab=vc2}
N 510 -950 510 -930 {lab=#net6}
N 510 -850 510 -820 {lab=vdd}
N 510 -760 510 -730 {lab=vdd}
N 450 -730 510 -730 {lab=vdd}
N 510 -870 510 -850 {lab=vdd}
N 450 -850 450 -730 {lab=vdd}
N 510 -970 510 -950 {lab=#net6}
N 450 -850 510 -850 {lab=vdd}
N 510 -950 570 -950 {lab=#net6}
N 550 -790 570 -790 {lab=#net6}
N 730 -950 730 -930 {lab=vc}
N 730 -850 730 -820 {lab=vdd}
N 730 -760 730 -730 {lab=vdd}
N 670 -730 730 -730 {lab=vdd}
N 730 -870 730 -850 {lab=vdd}
N 730 -1050 730 -1030 {lab=vdd}
N 670 -850 670 -730 {lab=vdd}
N 670 -1050 670 -850 {lab=vdd}
N 730 -970 730 -950 {lab=vc}
N 670 -850 730 -850 {lab=vdd}
N 670 -1050 730 -1050 {lab=vdd}
N 790 -950 790 -790 {lab=vc}
N 730 -950 790 -950 {lab=vc}
N 770 -790 790 -790 {lab=vc}
N 910 -950 910 -930 {lab=#net7}
N 910 -850 910 -820 {lab=vdd}
N 910 -760 910 -730 {lab=vdd}
N 850 -730 910 -730 {lab=vdd}
N 910 -870 910 -850 {lab=vdd}
N 850 -850 850 -730 {lab=vdd}
N 910 -970 910 -950 {lab=#net7}
N 850 -850 910 -850 {lab=vdd}
N 970 -950 970 -790 {lab=#net7}
N 910 -950 970 -950 {lab=#net7}
N 950 -790 970 -790 {lab=#net7}
N 180 -1050 270 -1050 {
lab=vdd}
N 180 -1050 180 -460 {lab=vdd}
N 90 -1050 180 -1050 {
lab=vdd}
N 390 -790 390 -540 {lab=vc2}
N 570 -620 660 -620 {lab=#net6}
N 570 -560 660 -560 {lab=vc2}
N 970 -620 1060 -620 {lab=#net7}
N 790 -790 790 -520 {lab=vc}
N 970 -560 1060 -560 {lab=vc}
N 510 -1050 670 -1050 {
lab=vdd}
N 450 -1050 450 -850 {lab=vdd}
N 330 -1050 450 -1050 {
lab=vdd}
N 510 -1050 510 -1030 {lab=vdd}
N 450 -1050 510 -1050 {
lab=vdd}
N 850 -1050 850 -850 {lab=vdd}
N 730 -1050 850 -1050 {
lab=vdd}
N 910 -1050 910 -1030 {lab=vdd}
N 850 -1050 910 -1050 {
lab=vdd}
N 570 -790 570 -620 {lab=#net6}
N 480 -620 570 -620 {lab=#net6}
N 570 -950 570 -790 {lab=#net6}
N 390 -520 570 -520 {lab=vc2}
N 390 -540 390 -520 {
lab=vc2}
N 570 -560 570 -520 {lab=vc2}
N 480 -560 570 -560 {lab=vc2}
N 970 -790 970 -620 {lab=#net7}
N 880 -620 970 -620 {lab=#net7}
N 970 -520 970 -160 {lab=vc}
N 880 -560 970 -560 {lab=vc}
N 790 -520 970 -520 {lab=vc}
N 970 -560 970 -520 {lab=vc}
N 850 -1160 880 -1160 {lab=rsc_b[1:0]}
N 370 -1160 400 -1160 {lab=csc_b}
N 180 -310 180 -230 {lab=vdd}
N 180 -310 200 -310 {lab=vdd}
N 180 -390 180 -310 {lab=vdd}
C {title_efx.sym} 200 -40 0 0 {name=l1 author="ejfogleman"}
C {iopin.sym} 90 -160 0 1 {name=p1 lab=vc}
C {iopin.sym} 100 -1050 0 1 {name=p2 lab=vdd}
C {iopin.sym} 90 -120 0 1 {name=p7 lab=gnd}
C {ipin.sym} 100 -1170 0 0 {name=p5 lab=csc}
C {efx_pll96_dbuf.sym} 250 -1170 0 0 {name=x2}
C {lab_pin.sym} 400 -1200 0 1 {name=p10 sig_type=std_logic lab=vdd}
C {lab_pin.sym} 400 -1140 0 1 {name=p57 sig_type=std_logic lab=gnd}
C {lab_pin.sym} 400 -1180 0 1 {name=p58 sig_type=std_logic lab=csc_bb}
C {lab_pin.sym} 400 -1160 0 1 {name=p59 sig_type=std_logic lab=csc_b}
C {sky130_fd_pr/nfet3_01v8_lvt.sym} 680 -590 0 1 {name=M1
W=0.63
L=0.15
body=gnd
nf=1
mult=9
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8_lvt
spiceprefix=X
}
C {ipin.sym} 550 -1230 0 0 {name=p8 lab=rsc[0]}
C {efx_pll96_dbuf.sym} 730 -1170 0 0 {name=x1[1:0]}
C {lab_pin.sym} 880 -1200 0 1 {name=p9 sig_type=std_logic lab=vdd}
C {lab_pin.sym} 880 -1140 0 1 {name=p11 sig_type=std_logic lab=gnd}
C {lab_pin.sym} 880 -1180 0 1 {name=p12 sig_type=std_logic lab=rsc_bb[1:0]}
C {lab_pin.sym} 880 -1160 0 1 {name=p13 sig_type=std_logic lab=rsc_b[1:0]}
C {lab_pin.sym} 870 -360 0 1 {name=p14 sig_type=std_logic lab=rsc_bb[0]}
C {lab_pin.sym} 870 -220 0 1 {name=p15 sig_type=std_logic lab=rsc_bb[1]}
C {ipin.sym} 550 -1250 0 0 {name=p16 lab=rsc[1]}
C {lab_pin.sym} 580 -1170 0 0 {name=p17 sig_type=std_logic lab=rsc[1:0]}
C {bus_connect_nolab.sym} 580 -1240 0 1 {name=r7}
C {bus_connect_nolab.sym} 580 -1220 0 1 {name=r8}
C {copyright.sym} 0 10 0 0 {name=s1 place=header value="* Copyright (c) Eric Fogleman 2025 
* SPDX-License-Identifier: Apache-2.0"}
C {opin.sym} 320 -540 0 1 {name=p18 lab=vc2}
C {sky130_fd_pr/pfet3_01v8_hvt.sym} 460 -590 0 0 {name=M3
W=1.08
L=0.15
body=vdd
nf=1
mult=18
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8_hvt
spiceprefix=X
}
C {sky130_fd_pr/nfet3_01v8_lvt.sym} 1080 -590 0 1 {name=M6
W=0.63
L=0.15
body=gnd
nf=1
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8_lvt
spiceprefix=X
}
C {lab_pin.sym} 1140 -640 0 1 {name=p3 sig_type=std_logic lab=csc_bb}
C {sky130_fd_pr/pfet3_01v8_hvt.sym} 860 -590 0 0 {name=M7
W=1.08
L=0.15
body=vdd
nf=1
mult=2
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8_hvt
spiceprefix=X
}
C {lab_pin.sym} 1140 -540 0 1 {name=p4 sig_type=std_logic lab=csc_b}
C {sky130_fd_pr/nfet3_01v8_lvt.sym} 830 -220 0 1 {name=M2
W=0.63
L=0.15
body=gnd
nf=1
mult=9
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8_lvt
spiceprefix=X
}
C {sky130_fd_pr/nfet3_01v8_lvt.sym} 830 -360 0 1 {name=M4
W=0.63
L=0.15
body=gnd
nf=1
mult=9
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8_lvt
spiceprefix=X
}
C {lab_pin.sym} 570 -360 0 0 {name=p6 sig_type=std_logic lab=rsc_b[0]}
C {lab_pin.sym} 570 -220 0 0 {name=p19 sig_type=std_logic lab=rsc_b[1]}
C {sky130_fd_pr/cap_mim_m3_1.sym} 330 -900 0 1 {name=C32A[8:0] model=cap_mim_m3_1 W=13.32 L=15.48 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_2.sym} 330 -1000 2 0 {name=C42A[8:0] model=cap_mim_m3_2 W=13.32 L=15.48 MF=1 spiceprefix=X}
C {sky130_fd_pr/pfet3_01v8_lvt.sym} 350 -790 0 1 {name=MPC2A[8:0]
W=28.8
L=5.58
body=vdd
nf=2
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8_lvt
spiceprefix=X
}
C {sky130_fd_pr/cap_mim_m3_1.sym} 510 -900 0 1 {name=C32B[8:0] model=cap_mim_m3_1 W=13.32 L=15.48 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_2.sym} 510 -1000 2 0 {name=C42B[8:0] model=cap_mim_m3_2 W=13.32 L=15.48 MF=1 spiceprefix=X}
C {sky130_fd_pr/pfet3_01v8_lvt.sym} 530 -790 0 1 {name=MPC2B[8:0]
W=28.8
L=5.58
body=vdd
nf=2
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8_lvt
spiceprefix=X
}
C {sky130_fd_pr/cap_mim_m3_1.sym} 730 -900 0 1 {name=C31A model=cap_mim_m3_1 W=13.32 L=15.48 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_2.sym} 730 -1000 2 0 {name=C41A model=cap_mim_m3_2 W=13.32 L=15.48 MF=1 spiceprefix=X}
C {sky130_fd_pr/pfet3_01v8_lvt.sym} 750 -790 0 1 {name=MPC1A
W=28.8
L=5.58
body=vdd
nf=2
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8_lvt
spiceprefix=X
}
C {sky130_fd_pr/cap_mim_m3_1.sym} 910 -900 0 1 {name=C31B model=cap_mim_m3_1 W=13.32 L=15.48 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_2.sym} 910 -1000 2 0 {name=C41B model=cap_mim_m3_2 W=13.32 L=15.48 MF=1 spiceprefix=X}
C {sky130_fd_pr/pfet3_01v8_lvt.sym} 930 -790 0 1 {name=MPC1B
W=28.8
L=5.58
body=vdd
nf=2
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8_lvt
spiceprefix=X
}
C {sky130_fd_pr/res_high_po_0p69.sym} 220 -230 0 0 {name=R1
L=15.3
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p69.sym} 220 -310 0 0 {name=R2
L=15.3
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p69.sym} 220 -390 0 0 {name=R3
L=15.3
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p69.sym} 390 -230 0 0 {name=R4
L=15.3
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p69.sym} 390 -310 0 0 {name=R5
L=15.3
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p69.sym} 390 -390 0 0 {name=R6
L=15.3
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/pfet3_01v8_hvt.sym} 610 -360 0 0 {name=M5
W=1.08
L=0.15
body=vdd
nf=1
mult=18
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8_hvt
spiceprefix=X
}
C {sky130_fd_pr/pfet3_01v8_hvt.sym} 610 -220 0 0 {name=M8
W=1.08
L=0.15
body=vdd
nf=1
mult=18
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8_hvt
spiceprefix=X
}
