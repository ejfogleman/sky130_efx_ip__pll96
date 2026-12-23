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
N 230 -740 230 -350 {lab=vdd_vco}
N 380 -770 500 -770 {lab=rd1m[4:0]}
N 230 -770 260 -770 {lab=vdd_vco}
N 230 -790 500 -790 {lab=vdd_vco}
N 260 -710 380 -710 {lab=rd0m[4:0]}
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
N 500 -610 500 -370 {lab=vhi}
N 1470 -440 1470 -140 {lab=gnd_vco}
N 230 -790 230 -770 {lab=vdd_vco}
N 500 -710 500 -670 {lab=rd2m[4:0]}
N 230 -740 480 -740 {lab=vdd_vco}
N 230 -770 230 -740 {lab=vdd_vco}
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
C {lab_wire.sym} 500 -690 0 1 {name=p29 sig_type=std_logic lab=rd2m[4:0]}
C {lab_wire.sym} 410 -770 0 1 {name=p31 sig_type=std_logic lab=rd1m[4:0]}
C {sky130_fd_pr/res_high_po_0p69.sym} 260 -740 0 0 {name=RD0[4:0]
L=6.84
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {lab_wire.sym} 360 -710 2 1 {name=p36 sig_type=std_logic lab=rd0m[4:0]}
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
C {lab_pin.sym} 1050 -540 0 0 {name=ptap1 sig_type=std_logic lab=rtap1}
C {lab_pin.sym} 1050 -770 0 0 {name=ptap2 sig_type=std_logic lab=rtap2}
C {lab_pin.sym} 730 -760 0 0 {name=ptap3 sig_type=std_logic lab=rtap3}
C {lab_pin.sym} 1050 -680 0 0 {name=ptap4 sig_type=std_logic lab=rtap4}
C {lab_pin.sym} 1210 -740 0 0 {name=ptap5 sig_type=std_logic lab=rtap5}
C {lab_pin.sym} 1210 -540 0 0 {name=ptap6 sig_type=std_logic lab=rtap6}
C {lab_pin.sym} 1050 -600 0 0 {name=ptap7 sig_type=std_logic lab=rtap7}
T {Layout parasitic C (simulation only, ignored by LVS)} 1620 -1040 0 0 0.3 0.3 {}
C {code.sym} 1700 -1000 0 0 {name=pcap
only_toplevel=false
lvs_ignore=open
value="
* wiring C extracted from the efx_pll96_vco layout (3-resistor version)
CP1 en gnd_vco 0.321f
CP2 en vdd_vco 0.138f
CP3 en_bb gnd_vco 0.839f
CP4 en_bb rtap1 0.061f
CP5 en_bb rtap3 0.287f
CP6 en_bb tst_b[0] 0.473f
CP7 en_bb tst_bb[0] 0.086f
CP8 en_bb vc 0.078f
CP9 en_bb vdd_vco 0.823f
CP10 rtap1 gnd_vco 1.116f
CP11 rtap1 rtap6 0.292f
CP12 rtap1 tst_b[0] 0.126f
CP13 rtap1 tst_b[2] 0.421f
CP14 rtap1 vdd_vco 0.220f
CP15 rtap2 gnd_vco 0.225f
CP16 rtap2 rtap3 0.567f
CP17 rtap2 rtap5 0.276f
CP18 rtap2 tst_b[2] 0.099f
CP19 rtap2 vdd_vco 0.513f
CP20 rtap2 vhi 0.051f
CP21 rtap3 gnd_vco 0.275f
CP22 rtap3 rtap4 0.272f
CP23 rtap3 vc 0.729f
CP24 rtap3 vdd_vco 1.597f
CP25 rtap3 vhi 0.288f
CP26 rtap4 gnd_vco 0.163f
CP27 rtap4 vc 0.323f
CP28 rtap4 vdd_vco 0.121f
CP29 rtap5 gnd_vco 0.184f
CP30 rtap5 rtap6 0.222f
CP31 rtap5 vdd_vco 0.102f
CP32 rtap6 gnd_vco 0.211f
CP33 rtap6 vdd_vco 0.085f
CP34 rtap7 gnd_vco 0.237f
CP35 rtap7 vc 0.276f
CP36 rtap7 vdd_vco 0.201f
CP37 outn gnd_vco 0.443f
CP38 outn vdd 0.470f
CP39 outn x2 0.062f
CP40 outp gnd_vco 0.574f
CP41 outp vdd 0.460f
CP42 rd0m[0] gnd_vco 0.389f
CP43 rd0m[0] rd2m[0] 0.323f
CP44 rd0m[0] vdd_vco 0.291f
CP45 rd0m[1] gnd_vco 0.387f
CP46 rd0m[1] rd2m[1] 0.323f
CP47 rd0m[1] vdd_vco 0.296f
CP48 rd0m[2] gnd_vco 0.387f
CP49 rd0m[2] rd2m[2] 0.323f
CP50 rd0m[2] vdd_vco 0.296f
CP51 rd0m[3] gnd_vco 0.387f
CP52 rd0m[3] rd2m[3] 0.323f
CP53 rd0m[3] vdd_vco 0.296f
CP54 rd0m[4] gnd_vco 0.387f
CP55 rd0m[4] rd2m[4] 0.323f
CP56 rd0m[4] vdd_vco 0.296f
CP57 rd1m[0] gnd_vco 0.262f
CP58 rd1m[0] rd2m[0] 0.112f
CP59 rd1m[0] vc 0.141f
CP60 rd1m[0] vdd_vco 0.541f
CP61 rd1m[1] gnd_vco 0.262f
CP62 rd1m[1] rd2m[1] 0.112f
CP63 rd1m[1] vc 0.141f
CP64 rd1m[1] vdd_vco 0.541f
CP65 rd1m[2] gnd_vco 0.262f
CP66 rd1m[2] rd2m[2] 0.112f
CP67 rd1m[2] vc 0.141f
CP68 rd1m[2] vdd_vco 0.541f
CP69 rd1m[3] gnd_vco 0.262f
CP70 rd1m[3] rd2m[3] 0.112f
CP71 rd1m[3] vc 0.141f
CP72 rd1m[3] vdd_vco 0.541f
CP73 rd1m[4] gnd_vco 0.263f
CP74 rd1m[4] rd2m[4] 0.112f
CP75 rd1m[4] vc 0.141f
CP76 rd1m[4] vdd_vco 0.541f
CP77 rd2m[0] gnd_vco 0.600f
CP78 rd2m[0] vc 6.464f
CP79 rd2m[0] vdd_vco 6.581f
CP80 rd2m[0] vhi 2.283f
CP81 rd2m[1] gnd_vco 0.548f
CP82 rd2m[1] vc 6.469f
CP83 rd2m[1] vdd_vco 6.583f
CP84 rd2m[1] vhi 2.333f
CP85 rd2m[2] gnd_vco 0.541f
CP86 rd2m[2] vc 6.464f
CP87 rd2m[2] vdd_vco 6.575f
CP88 rd2m[2] vhi 2.393f
CP89 rd2m[3] gnd_vco 0.540f
CP90 rd2m[3] vc 6.464f
CP91 rd2m[3] vdd_vco 6.569f
CP92 rd2m[3] vhi 2.400f
CP93 rd2m[4] gnd_vco 0.567f
CP94 rd2m[4] vc 6.464f
CP95 rd2m[4] vdd_vco 6.579f
CP96 rd2m[4] vhi 2.371f
CP97 tst[0] gnd_vco 0.278f
CP98 tst[0] tst_b[0] 0.143f
CP99 tst[0] tst_bb[0] 0.093f
CP100 tst[0] vdd_vco 0.147f
CP101 tst[1] gnd_vco 0.202f
CP102 tst[1] tst_b[1] 0.063f
CP103 tst[1] vdd_vco 0.130f
CP104 tst[2] gnd_vco 0.203f
CP105 tst[2] tst_b[2] 0.075f
CP106 tst[2] vdd_vco 0.135f
CP107 tst_b[0] gnd_vco 0.724f
CP108 tst_b[0] tst_b[2] 0.104f
CP109 tst_b[0] tst_bb[0] 0.419f
CP110 tst_b[0] tst_bb[1] 0.057f
CP111 tst_b[0] vdd_vco 0.903f
CP112 tst_b[1] gnd_vco 0.400f
CP113 tst_b[1] tst_bb[1] 0.122f
CP114 tst_b[1] vdd_vco 0.341f
CP115 tst_b[2] gnd_vco 0.855f
CP116 tst_b[2] tst_bb[1] 0.084f
CP117 tst_b[2] tst_bb[2] 0.062f
CP118 tst_b[2] vdd_vco 1.657f
CP119 tst_bb[0] gnd_vco 1.093f
CP120 tst_bb[0] tst_bb[1] 0.239f
CP121 tst_bb[0] vdd_vco 0.592f
CP122 tst_bb[1] gnd_vco 0.628f
CP123 tst_bb[1] vdd_vco 1.089f
CP124 tst_bb[2] gnd_vco 0.181f
CP125 tst_bb[2] vdd_vco 0.236f
CP126 vc gnd_vco 3.786f
CP127 vc vdd_vco 27.869f
CP128 vc vhi 36.608f
CP129 vdd gnd_vco 41.145f
CP130 vdd vdd_vco 0.067f
CP131 vdd x1 0.286f
CP132 vdd x2 0.747f
CP133 vdd x3 0.250f
CP134 vdd x4 0.292f
CP135 vdd_vco gnd_vco 202.980f
CP136 vdd_vco vhi 13.654f
CP137 vdd_vco x0 1.436f
CP138 vdd_vco x1 1.420f
CP139 vdd_vco x2 1.471f
CP140 vdd_vco x3 1.507f
CP141 vdd_vco x4 1.528f
CP142 vhi gnd_vco 3.702f
CP143 vhi x0 3.451f
CP144 vhi x1 3.475f
CP145 vhi x2 3.619f
CP146 vhi x3 3.780f
CP147 vhi x4 3.628f
CP148 x0 gnd_vco 5.225f
CP149 x0 x1 3.122f
CP150 x0 x2 0.093f
CP151 x0 x3 1.176f
CP152 x0 x4 3.687f
CP153 x1 gnd_vco 7.919f
CP154 x1 x2 3.993f
CP155 x1 x3 0.794f
CP156 x2 gnd_vco 10.342f
CP157 x2 x3 3.251f
CP158 x2 x4 0.124f
CP159 x3 gnd_vco 6.972f
CP160 x3 x4 3.374f
CP161 x4 gnd_vco 7.619f
"}
