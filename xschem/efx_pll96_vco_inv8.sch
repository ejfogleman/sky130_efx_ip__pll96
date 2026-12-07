v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N 470 -220 490 -220 {lab=gnd}
N 410 -360 430 -360 {lab=a}
N 410 -220 430 -220 {lab=a}
N 470 -410 470 -390 {lab=vhi}
N 470 -360 490 -360 {lab=vdd}
N 490 -220 490 -160 {lab=gnd}
N 410 -290 410 -220 {lab=a}
N 470 -160 490 -160 {lab=gnd}
N 470 -190 470 -160 {lab=gnd}
N 370 -290 410 -290 {lab=a}
N 470 -290 470 -250 {lab=y}
N 410 -360 410 -290 {lab=a}
N 470 -290 500 -290 {lab=y}
N 470 -330 470 -290 {lab=y}
N 370 -160 470 -160 {lab=gnd}
N 490 -440 490 -360 {lab=vdd}
N 370 -440 490 -440 {lab=vdd}
N 370 -410 470 -410 {lab=vhi}
C {sky130_fd_pr/nfet_01v8.sym} 450 -220 0 0 {name=MN1
W=10.08
L=0.44
nf=8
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
C {sky130_fd_pr/pfet_01v8.sym} 450 -360 0 0 {name=MP1
W=38.88
L=0.44
nf=8
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {ipin.sym} 370 -290 0 0 {name=p7 lab=a}
C {opin.sym} 500 -290 0 0 {name=p8 lab=y}
C {iopin.sym} 370 -410 0 1 {name=p11 lab=vhi}
C {iopin.sym} 370 -160 0 1 {name=p12 lab=gnd}
C {title_efx.sym} 200 -40 0 0 {name=l1 author="ejfogleman"}
C {copyright.sym} 0 10 0 0 {name=s1 place=header value="* Copyright (c) Eric Fogleman 2025 
* SPDX-License-Identifier: Apache-2.0"}
C {iopin.sym} 370 -440 0 1 {name=p1 lab=vdd}
