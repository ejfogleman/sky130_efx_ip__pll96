v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {* Inputs to be connected to phases of 5-element s-e ring osc in sequence indicated
* posedge a4 --> negedge y1 --> posedge y (40% duty cycle)
* posedge a3 --> negedge y2 --> posedge y_b (60% duty cycle)} 90 -780 0 0 0.4 0.4 {}
N 320 -460 340 -460 {lab=a4}
N 320 -320 340 -320 {lab=a4}
N 380 -290 380 -240 {lab=#net1}
N 420 -600 470 -600 {lab=y2}
N 380 -650 380 -630 {lab=vdd}
N 650 -460 670 -460 {lab=a3}
N 650 -320 670 -320 {lab=a3}
N 610 -290 610 -240 {lab=#net2}
N 610 -650 610 -630 {lab=vdd}
N 610 -530 610 -490 {lab=z2}
N 380 -650 610 -650 {lab=vdd}
N 380 -530 380 -490 {lab=z1}
N 380 -410 470 -410 {lab=y1}
N 380 -430 380 -410 {lab=y1}
N 520 -600 570 -600 {lab=y1}
N 520 -410 610 -410 {lab=y2}
N 610 -430 610 -410 {lab=y2}
N 470 -600 520 -410 {lab=y2}
N 470 -410 520 -600 {lab=y1}
N 380 -370 380 -350 {lab=y1}
N 610 -390 610 -350 {lab=y2}
N 380 -180 380 -130 {lab=gnd}
N 610 -180 610 -130 {lab=gnd}
N 380 -130 610 -130 {lab=gnd}
N 830 -460 850 -460 {lab=a1}
N 790 -430 790 -390 {lab=y2}
N 610 -530 790 -530 {lab=z2}
N 610 -570 610 -530 {lab=z2}
N 790 -530 790 -490 {lab=z2}
N 610 -390 790 -390 {lab=y2}
N 610 -410 610 -390 {lab=y2}
N 200 -530 380 -530 {lab=z1}
N 380 -570 380 -530 {lab=z1}
N 140 -460 160 -460 {lab=a2}
N 200 -430 200 -390 {lab=y1}
N 200 -530 200 -490 {lab=z1}
N 200 -390 380 -390 {lab=y1}
N 380 -410 380 -390 {lab=y1}
N 320 -460 320 -320 {lab=a4}
N 670 -460 670 -320 {lab=a3}
N 140 -460 140 -210 {lab=a2}
N 140 -210 340 -210 {lab=a2}
N 650 -210 850 -210 {lab=a1}
N 850 -460 850 -210 {lab=a1}
N 110 -210 140 -210 {lab=a2}
N 290 -320 320 -320 {lab=a4}
N 670 -320 700 -320 {lab=a3}
N 850 -210 880 -210 {lab=a1}
N 380 -390 380 -370 {lab=y1}
N 110 -650 380 -650 {lab=vdd}
N 110 -130 380 -130 {lab=gnd}
N 930 -320 950 -320 {lab=y2}
N 990 -370 990 -350 {lab=y1}
N 1230 -320 1250 -320 {lab=y1}
N 790 -390 930 -390 {lab=y2}
N 930 -390 930 -320 {lab=y2}
N 380 -370 990 -370 {lab=y1}
N 1190 -390 1190 -350 {lab=y2}
N 930 -390 1190 -390 {lab=y2}
N 1250 -370 1250 -320 {lab=y1}
N 990 -370 1250 -370 {lab=y1}
N 990 -290 990 -130 {lab=gnd}
N 610 -130 990 -130 {lab=gnd}
N 1190 -290 1190 -130 {lab=gnd}
N 990 -130 1190 -130 {lab=gnd}
N 1250 -370 1290 -370 {lab=y1}
N 1370 -370 1430 -370 {lab=y}
N 1370 -460 1430 -460 {lab=y_b}
N 1190 -460 1290 -460 {lab=y2}
N 1190 -460 1190 -390 {lab=y2}
C {ipin.sym} 290 -320 0 0 {name=p7 lab=a4}
C {iopin.sym} 110 -650 0 1 {name=p11 lab=vdd}
C {iopin.sym} 110 -130 0 1 {name=p12 lab=gnd}
C {title_efx.sym} 210 -40 0 0 {name=l1 author="ejfogleman"}
C {copyright.sym} 0 10 0 0 {name=s1 place=header value="* Copyright (c) Eric Fogleman 2025 
* SPDX-License-Identifier: Apache-2.0"}
C {opin.sym} 1430 -370 0 0 {name=p1 lab=y}
C {sky130_fd_pr/pfet3_01v8.sym} 590 -600 0 0 {name=M5
W=1.08
L=0.15
body=vdd
nf=1
mult=2
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet3_01v8.sym} 360 -320 0 0 {name=M1
W=0.54
L=0.15
body=gnd
nf=1
mult=8
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet3_01v8.sym} 630 -320 0 1 {name=M2
W=0.54
L=0.15
body=gnd
nf=1
mult=8
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet3_01v8.sym} 400 -600 0 1 {name=M3
W=1.08
L=0.15
body=vdd
nf=1
mult=2
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet3_01v8.sym} 360 -460 0 0 {name=M4
W=1.08
L=0.15
body=vdd
nf=1
mult=2
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet3_01v8.sym} 630 -460 0 1 {name=M6
W=1.08
L=0.15
body=vdd
nf=1
mult=2
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {lab_wire.sym} 550 -370 0 0 {name=p2 sig_type=std_logic lab=y1}
C {lab_wire.sym} 550 -410 0 0 {name=p3 sig_type=std_logic lab=y2}
C {lab_wire.sym} 370 -530 0 0 {name=p4 sig_type=std_logic lab=z1}
C {sky130_fd_pr/nfet3_01v8.sym} 360 -210 0 0 {name=M7
W=0.54
L=0.15
body=gnd
nf=1
mult=8
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet3_01v8.sym} 630 -210 0 1 {name=M8
W=0.54
L=0.15
body=gnd
nf=1
mult=8
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet3_01v8.sym} 810 -460 0 1 {name=M13
W=1.08
L=0.15
body=vdd
nf=1
mult=2
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet3_01v8.sym} 180 -460 0 0 {name=M11
W=1.08
L=0.15
body=vdd
nf=1
mult=2
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {ipin.sym} 110 -210 0 0 {name=p5 lab=a2}
C {ipin.sym} 880 -210 0 1 {name=p6 lab=a1}
C {ipin.sym} 700 -320 0 1 {name=p8 lab=a3}
C {opin.sym} 1430 -460 0 0 {name=p9 lab=y_b}
C {lab_wire.sym} 650 -530 0 0 {name=p10 sig_type=std_logic lab=z2}
C {sky130_fd_pr/nfet3_01v8.sym} 970 -320 0 0 {name=M15
W=0.54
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
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet3_01v8.sym} 1210 -320 0 1 {name=M17
W=0.54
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
model=nfet_01v8
spiceprefix=X
}
C {sky130_efx_lvdig__clkinv_2.sym} 1330 -370 0 0 {name=x1 VGND=gnd VNB=gnd VPB=vdd VPWR=vdd }
C {sky130_efx_lvdig__clkinv_2.sym} 1330 -460 0 0 {name=x2 VGND=gnd VNB=gnd VPB=vdd VPWR=vdd }
C {sky130_efx_lvdig__decap20.sym} 1000 -700 0 0 {name=x3[8:0] VGND=gnd VNB=gnd VPB=vdd VPWR=vdd }
