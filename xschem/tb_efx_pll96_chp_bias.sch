v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
N 550 -320 580 -320 {lab=b[2:0]}
N 820 -330 850 -330 {lab=b_bb[2:0]}
N 820 -310 850 -310 {lab=b_b[2:0]}
T {efx_pll96_chp_bias: output current vs. tap voltage, all modes
I_REF (2 uA, sourced from vdd like the top-level PMOS mirror) into ibpn_2u.
Both taps (ibnp, ibnpc) are swept together from 1.8 V down to 0.45 V by V_TAP;
V_NP / V_NPC (0 V) measure the current each tap sinks.
en and b[2:0] are set by V_EN / V_B*; the dbuf decoders (as in efx_pll96_chp)
make the true (x_bb) and complement (x_b) controls.
Expected: ibnp = IREF*(2+b1)/(1+b0+b2), ibnpc = ibnp/2 when en=1, 0 when en=0.} 0 -900 0 0 0.4 0.4 {}
C {title_efx.sym} 190 0 0 0 {name=l1 author="ejfogleman"}
C {copyright.sym} 0 40 0 0 {name=s3 place=header value="* Copyright (c) Eric Fogleman 2026
* SPDX-License-Identifier: Apache-2.0"}
C {vsource.sym} 0 -330 0 0 {name=V_VDD value=\{VDD\}}
C {lab_pin.sym} 0 -360 0 0 {name=p1 sig_type=std_logic lab=vdd}
C {gnd.sym} 0 -300 0 0 {name=l2 lab=GND}
C {vsource.sym} 100 -330 0 0 {name=V_EN value=\{VEN\}}
C {lab_pin.sym} 100 -360 0 0 {name=p2 sig_type=std_logic lab=en}
C {gnd.sym} 100 -300 0 0 {name=l3 lab=GND}
C {vsource.sym} 200 -330 0 0 {name=V_B2 value=\{VB2\}}
C {lab_pin.sym} 200 -360 0 0 {name=p3 sig_type=std_logic lab=b[2]}
C {gnd.sym} 200 -300 0 0 {name=l4 lab=GND}
C {vsource.sym} 300 -330 0 0 {name=V_B1 value=\{VB1\}}
C {lab_pin.sym} 300 -360 0 0 {name=p4 sig_type=std_logic lab=b[1]}
C {gnd.sym} 300 -300 0 0 {name=l5 lab=GND}
C {vsource.sym} 400 -330 0 0 {name=V_B0 value=\{VB0\}}
C {lab_pin.sym} 400 -360 0 0 {name=p5 sig_type=std_logic lab=b[0]}
C {gnd.sym} 400 -300 0 0 {name=l6 lab=GND}
C {efx_pll96_dbuf.sym} 700 -500 0 0 {name=x_en}
C {lab_pin.sym} 580 -500 0 0 {name=p6 sig_type=std_logic lab=en}
C {lab_pin.sym} 820 -530 0 1 {name=p7 sig_type=std_logic lab=vdd}
C {lab_pin.sym} 820 -510 0 1 {name=p8 sig_type=std_logic lab=en_bb}
C {lab_pin.sym} 820 -490 0 1 {name=p9 sig_type=std_logic lab=en_b}
C {gnd.sym} 820 -470 0 0 {name=l7 lab=GND}
C {efx_pll96_dbuf.sym} 700 -320 0 0 {name=x_b[2:0]}
C {lab_pin.sym} 550 -320 0 0 {name=p10 sig_type=std_logic lab=b[2:0]}
C {lab_pin.sym} 820 -350 0 1 {name=p11 sig_type=std_logic lab=vdd}
C {lab_pin.sym} 850 -330 0 1 {name=p12 sig_type=std_logic lab=b_bb[2:0]}
C {lab_pin.sym} 850 -310 0 1 {name=p13 sig_type=std_logic lab=b_b[2:0]}
C {gnd.sym} 820 -290 0 0 {name=l8 lab=GND}
C {efx_pll96_chp_bias.sym} 1200 -300 0 0 {name=xbias}
C {lab_pin.sym} 1000 -370 0 0 {name=p14 sig_type=std_logic lab=b_b[2]}
C {lab_pin.sym} 1000 -350 0 0 {name=p15 sig_type=std_logic lab=b_bb[2]}
C {lab_pin.sym} 1000 -330 0 0 {name=p16 sig_type=std_logic lab=b_b[1]}
C {lab_pin.sym} 1000 -310 0 0 {name=p17 sig_type=std_logic lab=b_bb[1]}
C {lab_pin.sym} 1000 -290 0 0 {name=p18 sig_type=std_logic lab=b_b[0]}
C {lab_pin.sym} 1000 -270 0 0 {name=p19 sig_type=std_logic lab=b_bb[0]}
C {lab_pin.sym} 1000 -250 0 0 {name=p20 sig_type=std_logic lab=en_bb}
C {lab_pin.sym} 1000 -230 0 0 {name=p21 sig_type=std_logic lab=en_b}
C {lab_pin.sym} 1070 -400 3 0 {name=p22 sig_type=std_logic lab=ibpn_2u}
C {lab_pin.sym} 1110 -400 3 0 {name=p23 sig_type=std_logic lab=ibnpc}
C {lab_pin.sym} 1290 -400 3 0 {name=p24 sig_type=std_logic lab=ibnp}
C {gnd.sym} 1290 -200 0 0 {name=l9 lab=GND}
C {isource.sym} 1070 -600 0 0 {name=I_REF value=\{IREF\}}
C {lab_pin.sym} 1070 -630 3 0 {name=p25 sig_type=std_logic lab=vdd}
C {lab_pin.sym} 1070 -570 1 0 {name=p26 sig_type=std_logic lab=ibpn_2u}
C {vsource.sym} 1500 -300 0 0 {name=V_TAP value=\{VTAP\}}
C {lab_pin.sym} 1500 -330 0 0 {name=p27 sig_type=std_logic lab=vtap}
C {gnd.sym} 1500 -270 0 0 {name=l10 lab=GND}
C {vsource.sym} 1600 -500 0 0 {name=V_NP value=0}
C {lab_pin.sym} 1600 -530 0 0 {name=p28 sig_type=std_logic lab=vtap}
C {lab_pin.sym} 1600 -470 0 0 {name=p29 sig_type=std_logic lab=ibnp}
C {vsource.sym} 1700 -500 0 0 {name=V_NPC value=0}
C {lab_pin.sym} 1700 -530 0 0 {name=p30 sig_type=std_logic lab=vtap}
C {lab_pin.sym} 1700 -470 0 0 {name=p31 sig_type=std_logic lab=ibnpc}
C {devices/code_shown.sym} 0 120 0 0 {name=s1 only_toplevel=false value="* efx_pll96_chp_bias test
.lib ~/.ciel/sky130A/libs.tech/combined/sky130.lib.spice tt
.option temp=27
.param VDD=1.8
.param IREF=2u
.param VTAP=1.8
.param VEN=1.8
.param VB2=0
.param VB1=0
.param VB0=0
"}
C {devices/code.sym} 0 440 0 0 {name=s4 only_toplevel=false value="tcleval(* lvdig standard cells (layout-extracted, C parasitics; symbols are primitives)
.include $::LVDIG_SPICE/sky130_efx_lvdig_c.spice)"}
C {devices/code_shown.sym} 840 120 0 0 {name=s2 only_toplevel=false value="* default reltol=1e-3 vntol=1e-6 abstol=1e-12
.options reltol=1e-4 vntol=1e-7 abstol=1e-13
.control
  set numdgt=4
  shell rm -f tb_efx_pll96_chp_bias.raw
  set appendwrite
  echo CHPB columns: en b2b1b0 iexp (ibnp, ibnpc = iexp/2), i(ibnp) and i(ibnpc) at vtap=1.8/0.9/0.45 V, max err over sweep (en=1) or max abs I (en=0), v(ibpn_2u) at 1.8 V
  foreach en 1 0
    let vset = $en * 1.8
    alter v_en dc = $&vset
    foreach b2 0 1
      let vset = $b2 * 1.8
      alter v_b2 dc = $&vset
      foreach b1 0 1
        let vset = $b1 * 1.8
        alter v_b1 dc = $&vset
        foreach b0 0 1
          let vset = $b0 * 1.8
          alter v_b0 dc = $&vset
          dc v_tap 1.8 0.45 -0.01
          let inp = i(v_np)
          let inpc = i(v_npc)
          let nl = length(inp) - 1
          let inp_hi = inp[0]
          let inp_mid = inp[90]
          let inp_lo = inp[nl]
          let inpc_hi = inpc[0]
          let inpc_mid = inpc[90]
          let inpc_lo = inpc[nl]
          let vin = v(ibpn_2u)[0]
          if $en = 1
            let iexp = 2u * (2 + $b1) / (1 + $b0 + $b2)
            let enp = vecmax(abs(inp / iexp - 1))
            let enpc = vecmax(abs(inpc / (iexp / 2) - 1))
            echo CHPB en=1 b=$b2$b1$b0 iexp=$&iexp ibnp=$&inp_hi/$&inp_mid/$&inp_lo ibnpc=$&inpc_hi/$&inpc_mid/$&inpc_lo maxerr=$&enp/$&enpc vin=$&vin
          else
            let anp = vecmax(abs(inp))
            let anpc = vecmax(abs(inpc))
            let aoff = vecmax(abs(inp) + abs(inpc))
            if aoff < 1n
              echo CHPB en=0 b=$b2$b1$b0 ibnp=$&inp_hi/$&inp_mid/$&inp_lo ibnpc=$&inpc_hi/$&inpc_mid/$&inpc_lo maxabs=$&anp/$&anpc vin=$&vin OFF pass
            else
              echo CHPB en=0 b=$b2$b1$b0 ibnp=$&inp_hi/$&inp_mid/$&inp_lo ibnpc=$&inpc_hi/$&inpc_mid/$&inpc_lo maxabs=$&anp/$&anpc vin=$&vin OFF fail
            end
          end
          write tb_efx_pll96_chp_bias.raw all
        end
      end
    end
  end
.endc
.end"}
