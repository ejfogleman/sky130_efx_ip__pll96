v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N 490 -190 510 -190 {lab=gnd}
N 430 -330 450 -330 {lab=a}
N 430 -190 450 -190 {lab=a}
N 490 -380 490 -360 {lab=vhi}
N 490 -330 510 -330 {lab=vdd}
N 510 -190 510 -130 {lab=gnd}
N 430 -260 430 -190 {lab=a}
N 490 -130 510 -130 {lab=gnd}
N 490 -160 490 -130 {lab=gnd}
N 390 -260 430 -260 {lab=a}
N 490 -260 490 -220 {lab=y}
N 430 -330 430 -260 {lab=a}
N 490 -260 520 -260 {lab=y}
N 490 -300 490 -260 {lab=y}
N 390 -380 490 -380 {lab=vhi}
N 390 -130 490 -130 {lab=gnd}
N 510 -410 510 -330 {lab=vdd}
N 390 -410 510 -410 {lab=vdd}
C {sky130_fd_pr/nfet_01v8.sym} 470 -190 0 0 {name=MN1
W=1.26
L=0.44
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
C {sky130_fd_pr/pfet_01v8.sym} 470 -330 0 0 {name=MP1
W=4.86
L=0.44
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
C {ipin.sym} 390 -260 0 0 {name=p7 lab=a}
C {opin.sym} 520 -260 0 0 {name=p8 lab=y}
C {iopin.sym} 390 -380 0 1 {name=p11 lab=vhi}
C {iopin.sym} 390 -130 0 1 {name=p12 lab=gnd}
C {title_efx.sym} 200 -40 0 0 {name=l1 author="ejfogleman"}
C {copyright.sym} 0 10 0 0 {name=s1 place=header value="* Copyright (c) Eric Fogleman 2025 
* SPDX-License-Identifier: Apache-2.0"}
C {iopin.sym} 390 -410 0 1 {name=p1 lab=vdd}
