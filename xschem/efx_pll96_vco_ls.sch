v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N 320 -330 340 -330 {lab=in}
N 320 -190 340 -190 {lab=in}
N 380 -160 380 -110 {lab=gnd}
N 420 -470 470 -470 {lab=y2}
N 380 -520 380 -500 {lab=vdd}
N 650 -330 670 -330 {lab=in_b}
N 650 -190 670 -190 {lab=in_b}
N 610 -160 610 -110 {lab=gnd}
N 610 -520 610 -500 {lab=vdd}
N 610 -440 610 -360 {lab=#net1}
N 380 -520 610 -520 {lab=vdd}
N 380 -440 380 -360 {lab=#net2}
N 820 -260 900 -260 {lab=out}
N 380 -260 380 -220 {lab=y1}
N 380 -280 470 -280 {lab=y1}
N 380 -300 380 -280 {lab=y1}
N 670 -330 670 -190 {lab=in_b}
N 520 -470 570 -470 {lab=y1}
N 520 -280 610 -280 {lab=y2}
N 610 -300 610 -280 {lab=y2}
N 470 -470 520 -280 {lab=y2}
N 470 -280 520 -470 {lab=y1}
N 760 -330 780 -330 {lab=y1}
N 760 -190 780 -190 {lab=y1}
N 820 -160 820 -110 {lab=gnd}
N 760 -260 760 -190 {lab=y1}
N 820 -260 820 -220 {lab=out}
N 820 -520 820 -360 {
lab=vdd}
N 380 -110 610 -110 {lab=gnd}
N 260 -140 670 -140 {lab=in_b}
N 670 -190 670 -140 {
lab=in_b}
N 380 -280 380 -260 {lab=y1}
N 760 -330 760 -260 {lab=y1}
N 820 -300 820 -260 {lab=out}
N 610 -280 610 -220 {lab=y2}
N 30 -330 50 -330 {lab=in}
N 30 -190 50 -190 {lab=in}
N 90 -240 90 -220 {lab=in_b}
N 90 -110 380 -110 {lab=gnd}
N 90 -160 90 -110 {lab=gnd}
N -30 -110 90 -110 {lab=gnd}
N 30 -250 30 -190 {lab=in}
N 320 -260 320 -190 {lab=in}
N 90 -240 260 -240 {lab=in_b}
N 90 -300 90 -240 {lab=in_b}
N 260 -240 260 -140 {lab=in_b}
N 20 -260 320 -260 {lab=in}
N 320 -330 320 -260 {lab=in}
N 20 -260 20 -250 {lab=in}
N -20 -260 20 -260 {lab=in}
N 20 -250 30 -250 {lab=in}
N 30 -330 30 -250 {lab=in}
N 610 -110 820 -110 {lab=gnd}
N 380 -260 760 -260 {lab=y1}
N 610 -520 820 -520 {lab=vdd}
N 90 -520 380 -520 {lab=vdd}
N 90 -520 90 -360 {lab=vdd}
N -20 -520 90 -520 {lab=vdd}
C {ipin.sym} -20 -260 0 0 {name=p7 lab=in}
C {opin.sym} 900 -260 0 0 {name=p10 lab=out}
C {iopin.sym} -20 -520 0 1 {name=p11 lab=vdd}
C {iopin.sym} -20 -110 0 1 {name=p12 lab=gnd}
C {title_efx.sym} 200 -40 0 0 {name=l1 author="ejfogleman"}
C {sky130_fd_pr/pfet3_01v8.sym} 590 -470 0 0 {name=M5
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
C {sky130_fd_pr/nfet3_01v8.sym} 360 -190 0 0 {name=M1
W=0.54
L=0.15
body=gnd
nf=1
mult=4
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet3_01v8.sym} 630 -190 0 1 {name=M2
W=0.54
L=0.15
body=gnd
nf=1
mult=4
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet3_01v8.sym} 400 -470 0 1 {name=M3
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
C {sky130_fd_pr/pfet3_01v8.sym} 360 -330 0 0 {name=M4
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
C {sky130_fd_pr/pfet3_01v8.sym} 630 -330 0 1 {name=M6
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
C {sky130_fd_pr/nfet3_01v8.sym} 800 -190 0 0 {name=M9
W=0.54
L=0.15
body=gnd
nf=1
mult=4
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet3_01v8.sym} 800 -330 0 0 {name=M10
W=1.08
L=0.15
body=vdd
nf=1
mult=4
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {lab_wire.sym} 460 -280 0 0 {name=p1 sig_type=std_logic lab=y1}
C {lab_wire.sym} 550 -280 0 0 {name=p2 sig_type=std_logic lab=y2}
C {copyright.sym} 0 10 0 0 {name=s1 place=header value="* Copyright (c) Eric Fogleman 2026
* SPDX-License-Identifier: Apache-2.0"}
C {sky130_fd_pr/nfet3_01v8.sym} 70 -190 0 0 {name=M11
W=0.54
L=0.15
body=gnd
nf=1
mult=4
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/pfet3_01v8_hvt.sym} 70 -330 0 0 {name=M12
W=0.54
L=0.15
body=vdd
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
C {lab_wire.sym} 300 -140 0 0 {name=p4 sig_type=std_logic lab=in_b}
