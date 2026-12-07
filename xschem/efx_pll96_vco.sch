v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {100 uA} 460 -880 0 0 0.4 0.4 {}
T {Level shift to CMOS swing} 1140 -340 0 0 0.4 0.4 {}
T {34 uA (test only)} 960 -880 0 0 0.4 0.4 {hcenter=true}
T {34 uA (test only)} 970 -440 0 0 0.4 0.4 {hcenter=true}
T {Test mode to drive vco vc to fixed
levels with charge pump disabled
tst[2],tst[1],tst[0]
1,0,0 ==> 1.8 V
1,0,1 ==> 0.9 V (3/6)
0,0,1 ==> 0.771 V (3/7)
1,1,X ==> 0.72 V (2/5)
0,1,1 ==> 0.6 V (2/6) 
0,1,0 ==> 0 V
0,0,0 ==> NORMAL MODE} 1450 -820 0 0 0.4 0.4 {}
N 190 -280 240 -280 {lab=x4}
N 500 -850 500 -790 {lab=vdd_vco}
N 500 -690 500 -670 {
lab=rd3m[4:0]}
N 1430 -380 1430 -280 {
lab=vdd}
N 1050 -540 1050 -520 {
lab=#net1}
N 1050 -770 1050 -740 {
lab=#net2}
N 250 -970 270 -970 {
lab=tst[2:0]}
N 510 -1000 550 -1000 {
lab=vdd_vco}
N 510 -980 550 -980 {
lab=tst_bb[2:0]}
N 510 -960 550 -960 {
lab=tst_b[2:0]}
N 510 -940 550 -940 {
lab=gnd_vco}
N 1050 -850 1050 -820 {
lab=vdd_vco}
N 890 -850 890 -830 {
lab=vdd_vco}
N 890 -470 890 -440 {
lab=gnd_vco}
N 1050 -460 1050 -440 {
lab=gnd_vco}
N 1430 -140 1470 -140 {
lab=gnd_vco}
N 1410 -280 1430 -280 {lab=vdd}
N 1410 -220 1430 -220 {
lab=gnd_vco}
N 830 -800 850 -800 {
lab=tst_b[0]}
N 830 -490 850 -490 {
lab=tst_bb[1]}
N 990 -490 1010 -490 {
lab=tst_bb[0]}
N 990 -800 1010 -800 {
lab=tst_b[2]}
N 1050 -850 1390 -850 {
lab=vdd_vco}
N 1370 -640 1370 -600 {
lab=vc}
N 250 -1050 250 -970 {
lab=tst[2:0]}
N 230 -1060 240 -1060 {
lab=tst[2]}
N 230 -1040 240 -1040 {
lab=tst[1]}
N 230 -1020 240 -1020 {
lab=tst[0]}
N 730 -960 770 -960 {
lab=tst_b[1]}
N 730 -980 770 -980 {
lab=tst_bb[2]}
N 890 -440 1050 -440 {
lab=gnd_vco}
N 730 -850 730 -830 {
lab=vdd_vco}
N 670 -800 690 -800 {
lab=en_bb}
N 500 -850 730 -850 {lab=vdd_vco}
N 890 -850 1050 -850 {lab=vdd_vco}
N 730 -850 890 -850 {
lab=vdd_vco}
N 730 -760 890 -760 {lab=#net3}
N 230 -1080 290 -1080 {lab=en}
N 370 -1080 550 -1080 {lab=en_bb}
N 1370 -680 1370 -640 {
lab=vc}
N 1390 -710 1390 -570 {lab=vdd_vco}
N 910 -710 1390 -710 {lab=vdd_vco}
N 1390 -850 1390 -710 {lab=vdd_vco}
N 1070 -570 1390 -570 {lab=vdd_vco}
N 230 -790 230 -740 {lab=vdd_vco}
N 380 -710 500 -710 {lab=rd1m[4:0]}
N 500 -770 620 -770 {lab=rd2m[4:0]}
N 500 -690 620 -690 {lab=rd3m[4:0]}
N 620 -710 620 -690 {lab=rd3m[4:0]}
N 230 -740 230 -710 {lab=vdd_vco}
N 230 -710 260 -710 {lab=vdd_vco}
N 230 -740 600 -740 {lab=vdd_vco}
N 230 -790 500 -790 {lab=vdd_vco}
N 260 -770 380 -770 {lab=rd0m[4:0]}
N 170 -850 500 -850 {lab=vdd_vco}
N 170 -640 1370 -640 {lab=vc}
N 730 -770 730 -760 {lab=#net3}
N 890 -770 890 -760 {
lab=#net3}
N 730 -680 890 -680 {lab=#net3}
N 730 -760 730 -680 {lab=#net3}
N 890 -740 1050 -740 {lab=#net2}
N 1050 -680 1210 -680 {lab=#net4}
N 1210 -740 1370 -740 {lab=#net5}
N 1210 -540 1370 -540 {lab=#net6}
N 1050 -600 1210 -600 {lab=#net7}
N 890 -540 1050 -540 {lab=#net1}
N 890 -540 890 -520 {lab=#net1}
N 1050 -440 1470 -440 {
lab=gnd_vco}
N 1410 -260 1520 -260 {lab=outp}
N 440 -180 440 -140 {lab=gnd_vco}
N 440 -140 600 -140 {
lab=gnd_vco}
N 760 -180 760 -140 {lab=gnd_vco}
N 600 -140 760 -140 {
lab=gnd_vco}
N 760 -140 920 -140 {
lab=gnd_vco}
N 750 -350 930 -350 {lab=vdd_vco}
N 770 -370 910 -370 {lab=vhi}
N 450 -370 500 -370 {lab=vhi}
N 280 -140 440 -140 {lab=gnd_vco}
N 170 -140 280 -140 {lab=gnd_vco}
N 1410 -240 1520 -240 {lab=outn}
N 360 -220 400 -220 {lab=x4}
N 190 -280 190 -220 {lab=x4}
N 960 -280 1010 -280 {lab=x2}
N 800 -220 1010 -220 {lab=x2}
N 600 -240 600 -140 {lab=gnd_vco}
N 280 -240 280 -140 {lab=gnd_vco}
N 920 -240 920 -140 {lab=gnd_vco}
N 270 -370 270 -320 {lab=vhi}
N 590 -370 590 -320 {lab=vhi}
N 500 -370 590 -370 {lab=vhi}
N 910 -370 910 -320 {lab=vhi}
N 290 -350 290 -320 {lab=vdd_vco}
N 230 -350 290 -350 {lab=vdd_vco}
N 610 -350 610 -320 {lab=vdd_vco}
N 430 -350 610 -350 {lab=vdd_vco}
N 930 -350 930 -320 {lab=vdd_vco}
N 450 -370 450 -260 {lab=vhi}
N 270 -370 450 -370 {lab=vhi}
N 430 -350 430 -260 {lab=vdd_vco}
N 290 -350 430 -350 {lab=vdd_vco}
N 770 -370 770 -260 {lab=vhi}
N 590 -370 770 -370 {lab=vhi}
N 750 -350 750 -260 {lab=vdd_vco}
N 610 -350 750 -350 {lab=vdd_vco}
N 320 -280 560 -280 {lab=x0}
N 690 -220 720 -220 {lab=x3}
N 1010 -260 1010 -220 {lab=x2}
N 690 -280 880 -280 {lab=x1}
N 1430 -220 1430 -140 {lab=gnd_vco}
N 920 -140 1430 -140 {lab=gnd_vco}
N 690 -390 690 -280 {lab=x1}
N 640 -280 690 -280 {lab=x1}
N 690 -390 1060 -390 {lab=x1}
N 1060 -390 1060 -280 {lab=x1}
N 1060 -280 1110 -280 {lab=x1}
N 1010 -260 1110 -260 {lab=x2}
N 1010 -280 1010 -260 {lab=x2}
N 690 -220 690 -120 {lab=x3}
N 480 -220 690 -220 {lab=x3}
N 690 -120 1060 -120 {lab=x3}
N 1060 -240 1060 -120 {lab=x3}
N 1060 -240 1110 -240 {lab=x3}
N 360 -220 360 -100 {lab=x4}
N 190 -220 360 -220 {lab=x4}
N 360 -100 1080 -100 {lab=x4}
N 1080 -220 1080 -100 {lab=x4}
N 1080 -220 1110 -220 {lab=x4}
N 230 -710 230 -350 {lab=vdd_vco}
N 500 -610 500 -370 {lab=vhi}
N 1470 -440 1470 -140 {lab=gnd_vco}
C {title_efx.sym} 210 -40 0 0 {name=l1 author="ejfogleman"}
C {lab_wire.sym} 520 -370 0 1 {name=p2 sig_type=std_logic lab=vhi}
C {efx_pll96_vco_ls4.sym} 1260 -250 0 0 {name=xls}
C {sky130_fd_pr/pfet3_01v8_lvt.sym} 480 -640 0 0 {name=MP1[4:0]
W=23.76
L=2.38
body=vdd_vco
nf=4
mult=2
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8_lvt
spiceprefix=X
}
C {ipin.sym} 170 -640 0 0 {name=p11 lab=vc}
C {iopin.sym} 170 -850 0 1 {name=p12 lab=vdd_vco}
C {opin.sym} 1520 -260 0 0 {name=p13 lab=outp
}
C {iopin.sym} 170 -140 0 1 {name=p18 lab=gnd_vco}
C {iopin.sym} 1430 -380 0 1 {name=p19 lab=vdd}
C {sky130_fd_pr/nfet3_01v8.sym} 870 -490 0 0 {name=M2
W=1.08
L=0.15
body=gnd_vco
nf=1
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet3_01v8_hvt.sym} 870 -800 0 0 {name=M3
W=1.98
L=0.15
body=vdd_vco
nf=1
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8_hvt
spiceprefix=X
}
C {sky130_fd_pr/pfet3_01v8_hvt.sym} 1030 -800 0 0 {name=M4
W=1.98
L=0.15
body=vdd_vco
nf=1
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8_hvt
spiceprefix=X
}
C {sky130_fd_pr/nfet3_01v8.sym} 1030 -490 0 0 {name=M5
W=1.08
L=0.15
body=gnd_vco
nf=1
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {efx_pll96_dbuf.sym} 390 -970 0 0 {name=xbuf[2:0]}
C {ipin.sym} 230 -1060 0 0 {name=p1 lab=tst[2]}
C {lab_pin.sym} 550 -1000 0 1 {name=p15 sig_type=std_logic lab=vdd_vco}
C {lab_pin.sym} 550 -980 0 1 {name=p20 sig_type=std_logic lab=tst_bb[2:0]}
C {lab_pin.sym} 550 -960 0 1 {name=p21 sig_type=std_logic lab=tst_b[2:0]}
C {lab_pin.sym} 550 -940 0 1 {name=p22 sig_type=std_logic lab=gnd_vco}
C {lab_wire.sym} 830 -490 0 0 {name=p32 sig_type=std_logic lab=tst_bb[1]}
C {lab_wire.sym} 830 -800 0 0 {name=p33 sig_type=std_logic lab=tst_b[0]}
C {lab_wire.sym} 1000 -800 0 0 {name=p34 sig_type=std_logic lab=tst_b[2]}
C {lab_wire.sym} 990 -490 0 0 {name=p35 sig_type=std_logic lab=tst_bb[0]}
C {sky130_fd_pr/res_high_po_0p35.sym} 1210 -570 0 1 {name=R4
L=9
model=res_high_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p35.sym} 1050 -570 0 1 {name=R3
L=9
model=res_high_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p35.sym} 1370 -570 0 1 {name=R5
L=9
model=res_high_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p35.sym} 1370 -710 0 1 {name=R6
L=9
model=res_high_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p35.sym} 1210 -710 0 1 {name=R7
L=9
model=res_high_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p35.sym} 1050 -710 0 1 {name=R8
L=9
model=res_high_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p35.sym} 890 -710 0 1 {name=R9
L=9
model=res_high_po_0p35
spiceprefix=X
mult=1}
C {bus_connect_nolab.sym} 250 -1050 0 1 {name=r10}
C {bus_connect_nolab.sym} 250 -1030 0 1 {name=r11}
C {bus_connect_nolab.sym} 250 -1010 0 1 {name=r12}
C {ipin.sym} 230 -1040 0 0 {name=p9 lab=tst[1]}
C {ipin.sym} 230 -1020 0 0 {name=p14 lab=tst[0]}
C {lab_wire.sym} 250 -970 0 0 {name=p23 sig_type=std_logic lab=tst[2:0]}
C {copyright.sym} 0 10 0 0 {name=s1 place=header value="* Copyright (c) Eric Fogleman 2025 
* SPDX-License-Identifier: Apache-2.0"}
C {lab_pin.sym} 730 -960 0 0 {name=p24 sig_type=std_logic lab=tst_b[1]}
C {lab_pin.sym} 730 -980 0 0 {name=p25 sig_type=std_logic lab=tst_bb[2]}
C {noconn.sym} 770 -980 0 1 {name=l2}
C {noconn.sym} 770 -960 0 1 {name=l3}
C {sky130_efx_lvdig__buf_1.sym} 330 -1080 0 0 {name=xbuf VGND=gnd_vco VNB=gnd_vco VPB=vdd_vco VPWR=vdd_vco }
C {ipin.sym} 230 -1080 0 0 {name=p26 lab=en}
C {sky130_fd_pr/pfet3_01v8_hvt.sym} 710 -800 0 0 {name=M6
W=1.98
L=0.15
body=vdd_vco
nf=1
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8_hvt
spiceprefix=X
}
C {lab_wire.sym} 670 -800 0 0 {name=p27 sig_type=std_logic lab=en_bb}
C {lab_pin.sym} 550 -1080 0 1 {name=p28 sig_type=std_logic lab=en_bb
}
C {sky130_fd_pr/res_high_po_0p69.sym} 380 -740 0 0 {name=RD1[4:0]
L=6.84
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p69.sym} 500 -740 2 1 {name=RD2[4:0]
L=6.84
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_high_po_0p69.sym} 620 -740 0 0 {name=RD3[4:0]
L=6.84
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {lab_wire.sym} 590 -770 0 0 {name=p29 sig_type=std_logic lab=rd2m[4:0]}
C {lab_wire.sym} 590 -690 0 0 {name=p30 sig_type=std_logic lab=rd3m[4:0]}
C {lab_wire.sym} 410 -710 2 0 {name=p31 sig_type=std_logic lab=rd1m[4:0]}
C {sky130_fd_pr/res_high_po_0p69.sym} 260 -740 0 0 {name=RD0[4:0]
L=6.84
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {lab_wire.sym} 350 -770 0 0 {name=p36 sig_type=std_logic lab=rd0m[4:0]}
C {sky130_efx_lvdig__decap20.sym} 390 -900 0 0 {name=x5[1:0] VGND=gnd_vco VNB=gnd_vco VPB=vdd_vco VPWR=vdd_vco }
C {efx_pll96_vco_inv8.sym} 280 -280 0 0 {name=x0}
C {lab_wire.sym} 340 -280 0 1 {name=p3 sig_type=std_logic lab=x0}
C {lab_wire.sym} 660 -280 0 1 {name=p4 sig_type=std_logic lab=x1}
C {lab_wire.sym} 980 -280 0 1 {name=p5 sig_type=std_logic lab=x2}
C {lab_wire.sym} 690 -220 0 1 {name=p6 sig_type=std_logic lab=x3}
C {lab_wire.sym} 360 -220 0 1 {name=p7 sig_type=std_logic lab=x4}
C {opin.sym} 1520 -240 0 0 {name=p8 lab=outn
}
C {efx_pll96_vco_inv8.sym} 600 -280 0 0 {name=x1}
C {efx_pll96_vco_inv8.sym} 920 -280 0 0 {name=x2}
C {efx_pll96_vco_inv8.sym} 760 -220 0 1 {name=x3}
C {efx_pll96_vco_inv8.sym} 440 -220 0 1 {name=x4}
