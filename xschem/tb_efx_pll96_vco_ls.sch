v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {VCO level shifter (efx_pll96_vco_ls2) test:
single-ended input, 0 to VIN swing, T_RF edges, at FREQ} 340 -550 0 0 0.4 0.4 {}
N 60 -380 60 -330 {lab=vdd}
N 180 -380 180 -330 {lab=in}
N 660 -350 760 -350 {lab=out}
C {vsource.sym} 60 -300 0 0 {name=V_VDD value=\{VDD\} savecurrent=true}
C {gnd.sym} 60 -270 0 0 {name=l1 lab=GND}
C {lab_pin.sym} 60 -380 0 1 {name=p1 sig_type=std_logic lab=vdd}
C {vsource.sym} 180 -300 0 0 {name=V_IN value="0 PULSE(0 \{VIN\} \{TD\} \{T_RF\} \{T_RF\} \{PW\} \{PER\})" savecurrent=false}
C {gnd.sym} 180 -270 0 0 {name=l2 lab=GND}
C {lab_pin.sym} 180 -380 0 1 {name=p2 sig_type=std_logic lab=in}
C {efx_pll96_vco_ls2.sym} 510 -350 0 0 {name=x1}
C {lab_pin.sym} 360 -350 0 0 {name=p3 sig_type=std_logic lab=in}
C {lab_pin.sym} 660 -380 0 1 {name=p4 sig_type=std_logic lab=vdd}
C {lab_pin.sym} 660 -320 0 1 {name=p5 sig_type=std_logic lab=GND}
C {lab_pin.sym} 760 -350 0 1 {name=p6 sig_type=std_logic lab=out}
C {parax_cap.sym} 760 -340 0 0 {name=C1 gnd=0 value=\{CL\} m=1}
C {devices/code_shown.sym} -80 120 0 0 {name=s1 only_toplevel=false value="* vco_ls2 test
.lib ~/.ciel/sky130A/libs.tech/combined/sky130.lib.spice tt
.option temp=27
.param VDD=1.8
.param VIN=1.0
.param FREQ=96e6
.param PER=\{1/FREQ\}
.param T_RF=1n
.param PW=\{PER/2-T_RF\}
.param TD=5n
.param CL=20f
.param T_SIM=200n
.csparam t_sim = \{T_SIM\}
.csparam vin_p = \{VIN\}
"}
C {devices/code_shown.sym} 510 120 0 0 {name=s2 only_toplevel=false value="* Run transient; measure one output period starting at T_SIM/2
.control
   set num_threads=1
   save all
   tran 5p $&t_sim 0 5p
   write tb_efx_pll96_vco_ls.raw
   let vmid = vin_p/2
   let t_m = t_sim/2
   meas tran tr1 when v(out)=0.9 rise=1 td=$&t_m
   let tr1n = tr1 + 1p
   meas tran tr2 when v(out)=0.9 rise=1 td=$&tr1n
   meas tran tf1 when v(out)=0.9 fall=1 td=$&tr1
   let duty_pct = 100*(tf1-tr1)/(tr2-tr1)
   let f_out = 1/(tr2-tr1)
   meas tran tin_r when v(in)=$&vmid rise=1 td=$&t_m
   meas tran tout_r when v(out)=0.9 rise=1 td=$&tin_r
   meas tran tin_f when v(in)=$&vmid fall=1 td=$&t_m
   meas tran tout_f when v(out)=0.9 fall=1 td=$&tin_f
   let tpd_lh = tout_r - tin_r
   let tpd_hl = tout_f - tin_f
   meas tran t10r when v(out)=0.18 rise=1 td=$&t_m
   meas tran t90r when v(out)=1.62 rise=1 td=$&t10r
   meas tran t90f when v(out)=1.62 fall=1 td=$&t_m
   meas tran t10f when v(out)=0.18 fall=1 td=$&t90f
   let t_rise = t90r - t10r
   let t_fall = t10f - t90f
   meas tran idd_avg avg i(v_vdd) from=$&tr1 to=$&tr2
   meas tran out_max max v(out) from=$&tr1 to=$&tr2
   meas tran out_min min v(out) from=$&tr1 to=$&tr2
   print f_out duty_pct tpd_lh tpd_hl t_rise t_fall idd_avg out_min out_max
.endc
"}
C {title_efx.sym} 70 -120 0 0 {name=l3 author="ejfogleman"}
C {copyright.sym} 0 -110 0 0 {name=s3 place=header value="* Copyright (c) Eric Fogleman 2026
* SPDX-License-Identifier: Apache-2.0"}
C {devices/code.sym} -80 -40 0 0 {name=s4 only_toplevel=false value="tcleval(* lvdig standard cells (layout-extracted, C parasitics; symbols are primitives)
.include $::LVDIG_SPICE/sky130_efx_lvdig_c.spice)"}
