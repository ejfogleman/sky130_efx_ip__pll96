v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {efx_pll96 bias chain: output current noise
sky130_cw_ip__bandgap_nobias (1.8 V, trim[8]=1) is biased by a 250 nA sink from
bias_generator_ben250nm (sink_ena=01). Its vbg servos the bias_generator_fe
source bias (ref_sel_vbg=1); bias_generator_be0p_v2 (source_ena=01000: 8 x 250 nA,
or 00010 with ref_sel_coarse=1: 2 x 1 uA) sources 2 uA into the efx_pll96_chp_bias
NMOS diode (ibpn_2u, b=000, en=1), as in the top level. ref_in = avdd (top of
the FE self-bias resistor, which sets the sink bias). Supplies are noiseless.
V_SENSE / V_NP (0 V) sense the bias current and the ibnp tap (4 uA); the CCVSs
H_N / H_NP in s1 (1 ohm) turn them into v(inoise) / v(inoise_np), so .noise
reports A/sqrt(Hz) and integrated A rms. Rank contributors: sim/noise_rank.py <out> noise6 noise8} 0 -1100 0 0 0.4 0.4 {}
C {title_efx.sym} 190 0 0 0 {name=l1 author="ejfogleman"}
C {copyright.sym} 0 40 0 0 {name=s3 place=header value="* Copyright (c) Eric Fogleman 2026
* SPDX-License-Identifier: Apache-2.0"}
C {vsource.sym} 0 -330 0 0 {name=V_AVDD value="\{AVDD\} ac 1"}
C {lab_pin.sym} 0 -360 0 0 {name=p1 sig_type=std_logic lab=avdd}
C {gnd.sym} 0 -300 0 0 {name=l2 lab=GND}
C {vsource.sym} 100 -330 0 0 {name=V_DVDD value=\{DVDD\}}
C {lab_pin.sym} 100 -360 0 0 {name=p2 sig_type=std_logic lab=dvdd}
C {gnd.sym} 100 -300 0 0 {name=l3 lab=GND}
C {vsource.sym} 200 -330 0 0 {name=V_VDD18 value=\{VDD18\}}
C {lab_pin.sym} 200 -360 0 0 {name=p3 sig_type=std_logic lab=vdd18}
C {gnd.sym} 200 -300 0 0 {name=l4 lab=GND}
C {vsource.sym} 300 -330 0 0 {name=V_SELV value=\{VSELV\}}
C {lab_pin.sym} 300 -360 0 0 {name=p4 sig_type=std_logic lab=sel_vbg}
C {gnd.sym} 300 -300 0 0 {name=l5 lab=GND}
C {vsource.sym} 400 -330 0 0 {name=V_SELC value=\{VSELC\}}
C {lab_pin.sym} 400 -360 0 0 {name=p5 sig_type=std_logic lab=sel_coarse}
C {gnd.sym} 400 -300 0 0 {name=l6 lab=GND}
C {vsource.sym} 500 -330 0 0 {name=V_SELF value=\{VSELF\}}
C {lab_pin.sym} 500 -360 0 0 {name=p6 sig_type=std_logic lab=sel_fine}
C {gnd.sym} 500 -300 0 0 {name=l7 lab=GND}
C {vsource.sym} 600 -330 0 0 {name=V_SE4 value=\{VSE4\}}
C {lab_pin.sym} 600 -360 0 0 {name=p7 sig_type=std_logic lab=se[4]}
C {gnd.sym} 600 -300 0 0 {name=l8 lab=GND}
C {vsource.sym} 700 -330 0 0 {name=V_SE3 value=\{VSE3\}}
C {lab_pin.sym} 700 -360 0 0 {name=p8 sig_type=std_logic lab=se[3]}
C {gnd.sym} 700 -300 0 0 {name=l9 lab=GND}
C {vsource.sym} 800 -330 0 0 {name=V_SE2 value=\{VSE2\}}
C {lab_pin.sym} 800 -360 0 0 {name=p9 sig_type=std_logic lab=se[2]}
C {gnd.sym} 800 -300 0 0 {name=l10 lab=GND}
C {vsource.sym} 900 -330 0 0 {name=V_SE1 value=\{VSE1\}}
C {lab_pin.sym} 900 -360 0 0 {name=p10 sig_type=std_logic lab=se[1]}
C {gnd.sym} 900 -300 0 0 {name=l11 lab=GND}
C {vsource.sym} 1000 -330 0 0 {name=V_SE0 value=\{VSE0\}}
C {lab_pin.sym} 1000 -360 0 0 {name=p11 sig_type=std_logic lab=se[0]}
C {gnd.sym} 1000 -300 0 0 {name=l12 lab=GND}
C {vsource.sym} 1100 -330 0 0 {name=V_SK1 value=\{VSK1\}}
C {lab_pin.sym} 1100 -360 0 0 {name=p12 sig_type=std_logic lab=sk[1]}
C {gnd.sym} 1100 -300 0 0 {name=l13 lab=GND}
C {vsource.sym} 1200 -330 0 0 {name=V_SK0 value=\{VSK0\}}
C {lab_pin.sym} 1200 -360 0 0 {name=p13 sig_type=std_logic lab=sk[0]}
C {gnd.sym} 1200 -300 0 0 {name=l14 lab=GND}
C {vsource.sym} 1300 -330 0 0 {name=V_TRIM value=\{VTRIM\}}
C {lab_pin.sym} 1300 -360 0 0 {name=p14 sig_type=std_logic lab=trim_hi}
C {gnd.sym} 1300 -300 0 0 {name=l15 lab=GND}
C {vsource.sym} 1400 -330 0 0 {name=V_TRIML value=0}
C {lab_pin.sym} 1400 -360 0 0 {name=p15 sig_type=std_logic lab=trim_lo}
C {gnd.sym} 1400 -300 0 0 {name=l16 lab=GND}
C {sky130_cw_ip__bandgap_nobias.sym} 1700 -500 0 0 {name=x_bg}
C {lab_pin.sym} 1680 -600 0 0 {name=p20 sig_type=std_logic lab=vdd18}
C {lab_pin.sym} 1680 -570 0 0 {name=p21 sig_type=std_logic lab=7*(trim_lo),trim_hi,8*(trim_lo)}
C {lab_pin.sym} 1680 -550 0 0 {name=p22 sig_type=std_logic lab=bgbias}
C {lab_pin.sym} 1680 -510 0 0 {name=p23 sig_type=std_logic lab=GND}
C {lab_pin.sym} 1680 -490 0 0 {name=p24 sig_type=std_logic lab=GND}
C {lab_pin.sym} 1830 -580 0 1 {name=p25 sig_type=std_logic lab=vbg}
C {bias_generator_fe.sym} 2200 -500 0 0 {name=x_fe}
C {lab_pin.sym} 2050 -600 0 0 {name=p30 sig_type=std_logic lab=vbg}
C {lab_pin.sym} 2050 -580 0 0 {name=p31 sig_type=std_logic lab=dvdd}
C {lab_pin.sym} 2050 -560 0 0 {name=p32 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2050 -540 0 0 {name=p33 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2050 -520 0 0 {name=p34 sig_type=std_logic lab=sel_coarse}
C {lab_pin.sym} 2050 -500 0 0 {name=p35 sig_type=std_logic lab=sel_fine}
C {lab_pin.sym} 2050 -480 0 0 {name=p36 sig_type=std_logic lab=avdd}
C {lab_pin.sym} 2050 -460 0 0 {name=p37 sig_type=std_logic lab=sel_vbg}
C {lab_pin.sym} 2350 -600 0 1 {name=p38 sig_type=std_logic lab=dvdd}
C {lab_pin.sym} 2350 -580 0 1 {name=p39 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2350 -560 0 1 {name=p40 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2350 -540 0 1 {name=p41 sig_type=std_logic lab=avdd}
C {lab_pin.sym} 2350 -520 0 1 {name=p42 sig_type=std_logic lab=pcasc}
C {lab_pin.sym} 2350 -500 0 1 {name=p43 sig_type=std_logic lab=pbias}
C {noconn.sym} 2350 -480 0 1 {name=l40}
C {noconn.sym} 2350 -460 0 1 {name=l41}
C {lab_pin.sym} 2350 -440 0 1 {name=p44 sig_type=std_logic lab=nbias}
C {lab_pin.sym} 2350 -420 0 1 {name=p45 sig_type=std_logic lab=ncasc}
C {lab_pin.sym} 2350 -400 0 1 {name=p46 sig_type=std_logic lab=GND}
C {bias_generator_ben250nm.sym} 2800 -300 0 0 {name=x_snk}
C {lab_pin.sym} 2640 -560 0 0 {name=p50 sig_type=std_logic lab=nbias}
C {lab_pin.sym} 2640 -540 0 0 {name=p51 sig_type=std_logic lab=ncasc}
C {lab_pin.sym} 2640 -480 0 0 {name=p52 sig_type=std_logic lab=sk[1:0]}
C {lab_pin.sym} 2950 -600 0 1 {name=p53 sig_type=std_logic lab=avdd}
C {lab_pin.sym} 2950 -580 0 1 {name=p54 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2950 -560 0 1 {name=p55 sig_type=std_logic lab=dvdd}
C {lab_pin.sym} 2950 -540 0 1 {name=p56 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2950 -520 0 1 {name=p57 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2950 -500 0 1 {name=p58 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2950 -480 0 1 {name=p59 sig_type=std_logic lab=bgbias}
C {bias_generator_be0p_v2.sym} 2800 0 0 0 {name=x_src}
C {lab_pin.sym} 2640 -300 0 0 {name=p60 sig_type=std_logic lab=pbias}
C {lab_pin.sym} 2640 -280 0 0 {name=p61 sig_type=std_logic lab=pcasc}
C {lab_pin.sym} 2640 -180 0 0 {name=p62 sig_type=std_logic lab=se[4:0]}
C {lab_pin.sym} 2950 -300 0 1 {name=p63 sig_type=std_logic lab=avdd}
C {lab_pin.sym} 2950 -280 0 1 {name=p64 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2950 -260 0 1 {name=p65 sig_type=std_logic lab=dvdd}
C {lab_pin.sym} 2950 -240 0 1 {name=p66 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2950 -220 0 1 {name=p67 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2950 -200 0 1 {name=p68 sig_type=std_logic lab=GND}
C {lab_pin.sym} 2950 -180 0 1 {name=p69 sig_type=std_logic lab=ibias}
C {vsource.sym} 3200 -100 0 0 {name=V_SENSE value=0}
C {lab_pin.sym} 3200 -130 0 0 {name=p70 sig_type=std_logic lab=ibias}
C {lab_pin.sym} 3200 -70 0 0 {name=p71 sig_type=std_logic lab=ibpn_2u}
C {efx_pll96_chp_bias.sym} 3600 -100 0 0 {name=x_cpb}
C {lab_pin.sym} 3400 -170 0 0 {name=p80 sig_type=std_logic lab=vdd18}
C {lab_pin.sym} 3400 -150 0 0 {name=p81 sig_type=std_logic lab=GND}
C {lab_pin.sym} 3400 -130 0 0 {name=p82 sig_type=std_logic lab=vdd18}
C {lab_pin.sym} 3400 -110 0 0 {name=p83 sig_type=std_logic lab=GND}
C {lab_pin.sym} 3400 -90 0 0 {name=p84 sig_type=std_logic lab=vdd18}
C {lab_pin.sym} 3400 -70 0 0 {name=p85 sig_type=std_logic lab=GND}
C {lab_pin.sym} 3400 -50 0 0 {name=p86 sig_type=std_logic lab=vdd18}
C {lab_pin.sym} 3400 -30 0 0 {name=p87 sig_type=std_logic lab=GND}
C {lab_pin.sym} 3470 -200 3 0 {name=p88 sig_type=std_logic lab=ibpn_2u}
C {lab_pin.sym} 3510 -200 3 0 {name=p89 sig_type=std_logic lab=vdd18}
C {lab_pin.sym} 3690 -200 3 0 {name=p90 sig_type=std_logic lab=ibnp}
C {lab_pin.sym} 3690 0 0 0 {name=p91 sig_type=std_logic lab=GND}
C {vsource.sym} 3900 -100 0 0 {name=V_NP value=0}
C {lab_pin.sym} 3900 -130 0 0 {name=p92 sig_type=std_logic lab=vdd18}
C {lab_pin.sym} 3900 -70 0 0 {name=p93 sig_type=std_logic lab=ibnp}
C {devices/code_shown.sym} 0 120 0 0 {name=s1 only_toplevel=false value="* efx_pll96 bias chain noise (bandgap + biasgen + chp_bias)
.lib ~/.ciel/sky130A/libs.tech/combined/sky130.lib.spice tt
* biasgen level shifters / enables use sky130_fd_sc_hd cells
.include ~/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice
.option temp=27
.param AVDD=3.3 DVDD=1.8 VDD18=1.8
* ref_sel_vbg / ref_sel_coarse / ref_sel_fine (FE source unit: std 250n, coarse 1u, fine 50n)
.param VSELV=1.8 VSELC=0 VSELF=0
* be0p_v2 source_ena[4:0] (binary weighted 16/8/4/2/1 units): 01000 = 2 uA at std
.param VSE4=0 VSE3=1.8 VSE2=0 VSE1=0 VSE0=0
* ben250nm sink_ena[1:0] (1 unit each, 250 nA): bandgap bias
.param VSK1=0 VSK0=1.8
* bandgap trim[8] (cw_ip tb default)
.param VTRIM=1.8
* current sense: 1 V per A
H_N inoise 0 V_SENSE 1
H_NP inoise_np 0 V_NP 1
"}
C {devices/code_shown.sym} 840 120 0 0 {name=s2 only_toplevel=false value=".options reltol=1e-4 vntol=1e-7 abstol=1e-13
.control
  set numdgt=4
  shell rm -f tb_efx_pll96_biasgen_noise.raw
  set appendwrite
  * the biasgen ammeters add .save lines, which would limit what is kept
  save all
  op
  let ib = i(v_sense)
  let inp = i(v_np)
  let iavdd = -i(v_avdd)
  let ivdd18 = -i(v_vdd18)
  let idvdd = -i(v_dvdd)
  let vbg = v(vbg)
  let vin = v(ibpn_2u)
  let vout = v(ibias)
  let pb = v(pbias)
  let pc = v(pcasc)
  let nb = v(nbias)
  let nc = v(ncasc)
  let bgb = v(bgbias)
  echo BIASN op: vbg=$&vbg ibias=$&ib ibnp=$&inp v(ibpn_2u)=$&vin v(ibias)=$&vout
  echo BIASN op: pbias=$&pb pcasc=$&pc nbias=$&nb ncasc=$&nc bgbias=$&bgb
  echo BIASN op: i(avdd)=$&iavdd i(vdd18)=$&ivdd18 i(dvdd)=$&idvdd
  write tb_efx_pll96_biasgen_noise.raw all
  * 1-2: current-noise spectra, 10 Hz - 1 GHz at 40/decade (noise1/noise3), totals in noise2/noise4
  * 3-4: 1 kHz - 1 MHz with per-device contributions (noise6/noise8, for noise_rank.py)
  * 5:   bandgap output voltage noise v(vbg), same grid (noise9), total in noise10
  noise v(inoise) v_avdd dec 40 10 1g
  noise v(inoise_np) v_avdd dec 40 10 1g
  noise v(inoise) v_avdd dec 10 1k 1meg 1
  noise v(inoise_np) v_avdd dec 10 1k 1meg 1
  noise v(vbg) v_avdd dec 40 10 1g
  * one plot with one frequency axis for the raw file:
  *   ibias_noise (A/rtHz, 2 uA into ibpn_2u), ibnp_noise (A/rtHz, 4 uA ibnp tap), vbg_noise (V/rtHz)
  setplot new
  let frequency = noise1.frequency
  setscale frequency
  settype frequency frequency
  let ibias_noise = noise1.onoise_spectrum
  let ibnp_noise = noise3.onoise_spectrum
  let vbg_noise = noise9.onoise_spectrum
  settype current-density ibias_noise ibnp_noise
  settype voltage-density vbg_noise
  write tb_efx_pll96_biasgen_noise.raw frequency ibias_noise ibnp_noise vbg_noise
  * densities at decades (index 40 per decade from 10 Hz)
  foreach v ibias_noise ibnp_noise vbg_noise
    let nv = $v
    let n0 = nv[40]
    let n1 = nv[80]
    let n2 = nv[120]
    let n3 = nv[160]
    let n4 = nv[200]
    let n5 = nv[240]
    echo BIASN $v density /rtHz: 100=$&n0 1k=$&n1 10k=$&n2 100k=$&n3 1M=$&n4 10M=$&n5
  end
  * bandgap loop resonance (~9 MHz): search above 5 MHz, past the ~1 uV/rtHz plateau
  let hf = vbg_noise * (frequency gt 5e6)
  let pk = vecmax(hf)
  let fpk = vecmax(frequency * (hf ge pk))
  echo BIASN vbg resonance (above 5 MHz) $&pk V/rtHz at $&fpk Hz
  let t0 = noise2.onoise_total
  let t1 = noise4.onoise_total
  let t2 = noise6.onoise_total
  let t3 = noise8.onoise_total
  let t4 = noise10.onoise_total
  echo BIASN ibias (2 uA)  A rms: 10-1G=$&t0 1k-1M=$&t2
  echo BIASN ibnp (4 uA)   A rms: 10-1G=$&t1 1k-1M=$&t3
  echo BIASN vbg           V rms: 10-1G=$&t4
  foreach sp noise6 noise8
    setplot $sp
    echo BIASN $sp contributions begin
    print all
    echo BIASN $sp contributions end
  end
.endc
.end"}
