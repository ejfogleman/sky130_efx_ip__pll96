# efx_pll96_outbuf layout: lvdig cells in two abutted rows sharing the VPWR
# rail, routed over the cells (met2 vertical, met3 horizontal) and with
# in-row met1 where the cells leave the pin band free.
# Run from mag/:
#   cd mag && magic -dnull -noconsole ../scripts/mag_build_outbuf.tcl
# Deletes and rebuilds mag/efx_pll96_outbuf.mag.
#
# Floorplan (y up), 23.40 x 7.20 um over the rails' outer edges:
#   row 1 (flipped): tap | clkinv_2 x1 | decap20 x3 (xdcap[2:0]) filler8 | clkinv_8 x3 | tap
#   row 0          : tap | dfxbp_2 x2 (/2, Q_N -> D)                       | clkbuf_8 x4 | tap
# Rails (met1): VGND -0.54..0.18, VPWR 2.70..3.42, VGND 5.94..6.66.
# Nets:
#   in    : met1 from the left edge to x2.CLK; met2 column up to x1.A
#   net2  : x1.Y -> x3.A on row 1's pin band (met1)
#   net1  : x2.Q_N -> x2.D over met3 2.16 (the flop's met1 blocks the band)
#   net3  : x2.Q -> x4.A over met3 0.36
#   out_vco, out_vco_div2: met1 from x3.Y / x4.X to the right edge
# Pins: in (met1, left edge), out_vco / out_vco_div2 (met1, right edge),
# vdd / gnd (met1 on the rails at both edges). A met2 strap at each end ties
# the two VGND rails.

set cellname efx_pll96_outbuf
if {[file exists $cellname.mag]} { file delete $cellname.mag }

proc width {cell} {
    foreach d [list . {*}[path search]] {
        set f [file join $d $cell.mag]
        if {[file exists $f]} break
    }
    set h [open $f]; set t [read $h]; close $h
    regexp {magscale 1 (\d)} $t -> ms
    regexp {string FIXED_BBOX (-?\d+) -?\d+ (-?\d+) -?\d+} $t -> x0 x1
    return [expr {($x1 - $x0) * 0.01 / $ms}]
}


# rows: origin y, flipped, cells {cell [instance]} (sky130_efx_lvdig__ names)
set ROWS {
    {6.12 1 {tapvpwrvgnd_1 {clkinv_2 x1} decap20 decap20 decap20 filler8 {clkinv_8 x3} tapvpwrvgnd_1}}
    {0.00 0 {tapvpwrvgnd_1 {dfxbp_2 x2} {clkbuf_8 x4} tapvpwrvgnd_1}}
}

load $cellname
set n 0
set U 0.005            ;# .mag internal unit (magscale 1 2), um
array set INST {}
# orient 0: as drawn; v: flipped (row 1, 3); 180: flipped and mirrored left-
# right (placed at its right edge)
proc place {cell iname x y orient} {
    set xs [format %.3f $x]; set ys [format %.3f $y]
    box values ${xs}um ${ys}um ${xs}um ${ys}um
    if {$orient eq "0"} {
        getcell $cell child 0 0 parent ${xs}um ${ys}um
    } else {
        getcell $cell $orient child 0 0 parent ${xs}um ${ys}um
    }
    identify $iname
    set ::INST($iname) [list $x $y $orient]
}
foreach row $ROWS {
    lassign $row y flip cells
    set x 0.0
    foreach c $cells {
        lassign $c cname iname orient
        set cell sky130_efx_lvdig__$cname
        if {$iname eq {}} { set iname ${cname}_[incr n] }
        set w [width $cell]
        if {$orient eq "180"} {
            place $cell $iname [expr {$x + $w}] $y 180
        } else {
            place $cell $iname $x $y [expr {$flip ? "v" : "0"}]
        }
        set x [expr {$x + $w}]
    }
    puts "row y=$y width [format %.2f $x] um"
}
set W $x
puts "width [format %.2f $W] um"

# ------------------------------------------------------------ geometry utils
set L 0.18
# global box (um) of an instance-local box (internal units)
proc G {inst lx0 ly0 lx1 ly1} {
    global INST U
    lassign $INST($inst) x y o
    set ax0 [expr {$lx0 * $U}]; set ax1 [expr {$lx1 * $U}]
    set ay0 [expr {$ly0 * $U}]; set ay1 [expr {$ly1 * $U}]
    switch $o {
        0   { return [list [expr {$x + $ax0}] [expr {$y + $ay0}] [expr {$x + $ax1}] [expr {$y + $ay1}]] }
        v   { return [list [expr {$x + $ax0}] [expr {$y - $ay1}] [expr {$x + $ax1}] [expr {$y - $ay0}]] }
        180 { return [list [expr {$x - $ax1}] [expr {$y - $ay1}] [expr {$x - $ax0}] [expr {$y - $ay0}]] }
    }
}
proc R {layer b} { efx::rect $layer {*}$b }
proc cut {ctype b in} {
    lassign $b x0 y0 x1 y1
    tech unlock *
    efx::rect $ctype [expr {$x0 + $in}] [expr {$y0 + $in}] [expr {$x1 - $in}] [expr {$y1 - $in}]
    tech revert
}
proc sq {x y} { list $x $y [expr {$x + 2*$::L}] [expr {$y + 2*$::L}] }
proc mcon {b} { R li $b; R m1 $b; cut viali $b [expr {$::L / 2}] }
proc via1 {b} { R m1 $b; R m2 $b; cut via1 $b 0.03 }
# via2 on a 2L x 2L box: met2 runs L past it vertically
proc via2 {b} {
    lassign $b x0 y0 x1 y1
    R m2 [list $x0 [expr {$y0 - $::L}] $x1 [expr {$y1 + $::L}]]
    R m3 $b
    cut via2 $b 0.04
}
proc m2v {x y0 y1} { R m2 [list $x [expr {min($y0,$y1)}] [expr {$x + 2*$::L}] [expr {max($y0,$y1)}]] }
proc m1h {y x0 x1} { R m1 [list [expr {min($x0,$x1)}] $y [expr {max($x0,$x1)}] [expr {$y + 2*$::L}]] }
proc m3h {y x0 x1} { R m3 [list [expr {min($x0,$x1)}] $y [expr {max($x0,$x1)}] [expr {$y + 2*$::L}]] }
proc x0 {b} { lindex $b 0 }
proc y0 {b} { lindex $b 1 }
proc x1 {b} { lindex $b 2 }


# li pin label boxes, cell-local internal units (from the lvdig .mag files)
array set PIN {
    clkinv_2.A {36 216 108 288}  clkinv_2.Y {144 216 216 288}
    clkinv_8.A {36 216 108 288}  clkinv_8.Y {144 216 216 288}
    clkbuf_8.A {36 216 108 288}  clkbuf_8.X {504 216 576 288}
    dfxbp_2.CLK {36 216 108 288}  dfxbp_2.D {540 252 612 324}
    dfxbp_2.Q {2160 216 2232 288}  dfxbp_2.Q_N {2772 216 2844 288}
}
array set TYPE {x1 clkinv_2 x2 dfxbp_2 x3 clkinv_8 x4 clkbuf_8}
proc pin {inst p} { global PIN TYPE; G $inst {*}$PIN($TYPE($inst).$p) }
proc pad {inst p {v1 0}} {
    set b [pin $inst $p]; mcon $b
    if {$v1} { via1 $b }
    return $b
}
proc m3net {T b1 b2} {
    foreach b [list $b1 $b2] {
        via2 [sq [x0 $b] $T]
        m2v [x0 $b] [expr {[y0 $b] + $::L}] [expr {[y0 $b] > $T ? $T - $::L : $T + 3*$::L}]
    }
    m3h $T [expr {min([x0 $b1], [x0 $b2])}] [expr {max([x0 $b1], [x0 $b2]) + 2*$::L}]
}

# ------------------------------------------------------------------ routes
# in: left edge -> x2.CLK (met1), met2 column up to x1.A
set c [pad x2 CLK 1]; set a [pad x1 A 1]
m1h [y0 $c] 0 [x1 $c]
m2v [x0 $c] [y0 $c] [expr {[y0 $a] + 2*$L}]
set INPIN [sq 0 [y0 $c]]
# net2: x1.Y -> x3.A on row 1's pin band
set b1 [pad x1 Y]; set b2 [pad x3 A]
m1h [y0 $b1] [x0 $b1] [x1 $b2]
# out_vco: x3.Y -> right edge
set b [pad x3 Y]
m1h [y0 $b] [x0 $b] $W
set OVPIN [list [expr {$W - 2*$L}] [y0 $b] $W [expr {[y0 $b] + 2*$L}]]
# net1: Q_N -> D over met3 2.16; net3: Q -> x4.A over met3 0.36
m3net 2.16 [pad x2 Q_N 1] [pad x2 D 1]
m3net 0.36 [pad x2 Q 1] [pad x4 A 1]
# out_vco_div2: x4.X -> right edge
set b [pad x4 X]
m1h [y0 $b] [x0 $b] $W
set OV2PIN [list [expr {$W - 2*$L}] [y0 $b] $W [expr {[y0 $b] + 2*$L}]]

# ----------------------------------------------------------------- power
# the VGND rails meet through a met2 strap at each end
foreach sx [list 0.18 [expr {$W - 0.54}]] {
    m2v $sx -0.36 6.48
    via1 [sq $sx -0.36]; via1 [sq $sx 6.12]
}

# ------------------------------------------------------------------ pins
proc mkpin {name layer b {use default}} {
    R $layer $b
    lassign $b x0 y0 x1 y1
    box values ${x0}um ${y0}um ${x1}um ${y1}um
    efx::pin_place $name $layer 1 FreeSans 0.18 center {} default $use
}
proc rail_pins {name ys use} {
    foreach y $ys {
        foreach x [list 0 [expr {$::W - 2*$::L}]] { mkpin $name m1 [sq $x $y] $use }
    }
}
# in schematic port order: in out_vco out_vco_div2 vdd gnd
mkpin in m1 $INPIN
mkpin out_vco m1 $OVPIN
mkpin out_vco_div2 m1 $OV2PIN
rail_pins vdd {2.88} power
rail_pins gnd {-0.36 6.12} ground

# outline: the rails' outer edges
box values 0um -0.54um ${W}um 6.66um
property FIXED_BBOX [box values]

save $cellname
select top cell; drc check; drc catchup
puts "R $cellname: DRC [expr {[llength [drc listall why]] / 2}] rule(s): [drc listall why]"
quit -noprompt
