# efx_pll96_pfd layout: lvdig cells and two efx_pll96_diff_buf in four
# abutted rows, mirrored about the middle VGND rail (A side above, B side
# below), routed over the cells: met2 vertical, met3 horizontal, in-row met1
# for short links (a, b, qa0, qb0, net1).
# Run from mag/:
#   cd mag && magic -dnull -noconsole ../scripts/mag_build_pfd.tcl
# Deletes and rebuilds mag/efx_pll96_pfd.mag.
#
# Floorplan (y up), 25.56 x 13.68 um over the rails' outer edges:
#   row 3 (flipped): tap | dfrtp_2 x1 (CLK = a)      | tap | diff_buf x6 (upper half: qa)
#   row 2          : tap | dlygate x10 | decap20 decap10 | nor2_2 x3 | diff_buf x6 (lower half: qa_b)
#   row 1 (flipped): tap | dlygate x5 | clkinv x4 | decap20 | nor2_2 x8 | diff_buf x7, mirrored (qb_b)
#   (x8 is mirrored left-right, so x3.A/x8.B and x3.B/x8.A share columns)
#   row 0          : tap | dfrtp_2 x2 (CLK = b)      | tap | diff_buf x7, mirrored (qb)
# Rails (met1): VGND -0.54..0.18, VPWR 2.70..3.42, VGND 5.94..6.66 (shared by
# rows 1 and 2, the mirror axis), VPWR 9.18..9.90, VGND 12.42..13.14.
# Pins: a, b at the left edge (the flops' CLK); qa, qa_b, qb, qb_b at
# the right edge (the diff_bufs' y / y_b); the nor2s sit next to the
# diff_bufs' a_b, and the delay chain y_par -> x10 -> x5 -> x4 -> rst_b ends
# near the flops' RESET_B.

set cellname efx_pll96_pfd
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

# rows: origin y, flipped, cells {cell [instance]}; lvdig cell names without
# the sky130_efx_lvdig__ prefix, other cells with a leading "="
set ROWS {
    {12.60 1 {tapvpwrvgnd_1 {dfrtp_2 x1} tapvpwrvgnd_1}}
    {6.48  0 {tapvpwrvgnd_1 {dlygate4sd3_1 x10} decap20 decap10 filler4 {nor2_2 x3}}}
    {6.12  1 {tapvpwrvgnd_1 {dlygate4sd3_1 x5} {clkinv_1 x4} decap20 filler4 {nor2_2 x8 180}}}
    {0.00  0 {tapvpwrvgnd_1 {dfrtp_2 x2} tapvpwrvgnd_1}}
}
# the diff_bufs: x, origin y, flipped (x7 mirrors x6 about the middle rail)
set DBUF {{x6 15.48 6.48 0} {x7 15.48 6.12 1}}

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
foreach d $DBUF {
    lassign $d iname x y flip
    place efx_pll96_diff_buf $iname $x $y [expr {$flip ? "v" : "0"}]
}
set W [expr {15.48 + [width efx_pll96_diff_buf]}]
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

# li pin label boxes, cell-local internal units (from the lvdig .mag files);
# diff_buf's met1 / met2 pins
array set PIN {
    dfrtp_2.CLK {36 216 108 288}  dfrtp_2.D {540 252 612 324}
    dfrtp_2.RESET_B {1296 324 1368 396}  dfrtp_2.Q {2592 216 2664 288}
    nor2_2.A {36 216 108 288}  nor2_2.B {468 216 540 288}  nor2_2.Y {360 216 432 288}
    dlygate4sd3_1.A {36 216 108 288}  dlygate4sd3_1.X {1044 216 1116 288}
    clkinv_1.A {36 216 108 288}  clkinv_1.Y {144 216 216 288}
    diff_buf.a {0 216 72 288}  diff_buf.y_b {1944 216 2016 288}  diff_buf.y {1944 936 2016 1008}
}
array set TYPE {x1 dfrtp_2 x2 dfrtp_2 x3 nor2_2 x8 nor2_2 x10 dlygate4sd3_1
                x5 dlygate4sd3_1 x4 clkinv_1 x6 diff_buf x7 diff_buf}
proc pin {inst p} { global PIN TYPE; G $inst {*}$PIN($TYPE($inst).$p) }
# standard pad (mcon + met1 on the li label), plus via1 if met2 continues
proc pad {inst p {v1 0}} {
    set b [pin $inst $p]; mcon $b
    if {$v1} { via1 $b }
    return $b
}

# ------------------------------------------------------------------ routes
# a, b: met1 from the left edge to the flops' CLK
foreach {inst} {x1 x2} {
    set b [pad $inst CLK]
    m1h [y0 $b] 0 [x1 $b]
    set CLKPIN($inst) [sq 0 [y0 $b]]
}
# flop D to vdd: met2 from D's pad to a via1 on the VPWR rail
foreach {inst ry} {x1 9.36 x2 2.88} {
    set b [pad $inst D 1]
    via1 [sq [x0 $b] $ry]
    m2v [x0 $b] [y0 $b] [expr {$ry + 2*$L}]
}
# qa0 / qb0: Q's pad, met1 right into the diff_buf, met2 down / up to a via1
# on the diff_buf's a pad (over its mcon, 0.36 clear of its gnd strap)
foreach {fl db} {x1 x6 x2 x7} {
    set q [pad $fl Q]
    set a [pin $db a]
    set cx [expr {[x0 $a] + 0.90}]
    via1 [sq $cx [y0 $q]]
    via1 [sq $cx [y0 $a]]
    m1h [y0 $q] [x0 $q] [expr {$cx + 2*$L}]
    m2v $cx [y0 $q] [expr {[y0 $a] + 2*$L}]
}
# rst_b: x4.Y and both flops' RESET_B share one met2 column
set r1 [pad x1 RESET_B 1]; set r2 [pad x2 RESET_B 1]; pad x4 Y 1
m2v [x0 $r1] [y0 $r2] [expr {[y0 $r1] + 2*$L}]
# net1: x5.X -> x4.A on in-row met1
set b1 [pad x5 X]; set b2 [pad x4 A]
m1h [y0 $b1] [x0 $b1] [x1 $b2]
# net2: x10.X -> x5.A over met3 track 5.04
set T 5.04
set b1 [pad x10 X 1]; set b2 [pad x5 A 1]
via2 [sq [x0 $b1] $T]; m2v [x0 $b1] [expr {[y0 $b1] + 2*$L}] [expr {$T - $L}]
via2 [sq [x0 $b2] $T]; m2v [x0 $b2] [y0 $b2] [expr {$T + 3*$L}]
m3h $T [x0 $b2] [x1 $b1]
# y_par: x3.Y, x8.Y -> x10.A over met3 track 6.12 (on the mirror axis)
set T 6.12
set xs {}
foreach {inst p} {x10 A x3 Y x8 Y} {
    set b [pad $inst $p 1]
    via2 [sq [x0 $b] $T]
    m2v [x0 $b] [expr {[y0 $b] + $L}] [expr {[y0 $b] > $T ? $T - $L : $T + 3*$L}]
    lappend xs [x0 $b]
}
m3h $T [tcl::mathfunc::min {*}$xs] [expr {[tcl::mathfunc::max {*}$xs] + 2*$L}]
# a_b: x3.A and x8.B (mirrored, same column) to x6's a_b column over met3
# 8.28; b_b: x3.B and x8.A to x7's a_b column over met3 3.96
foreach {n pa pb T} {a_b {x3 A} {x8 B} 8.28 b_b {x3 B} {x8 A} 3.96} {
    set b1 [pad {*}$pa 1]; set b2 [pad {*}$pb 1]
    set cx [x0 $b1]
    set lo [expr {min([y0 $b2], $T - $L)}]; set hi [expr {max([y0 $b1] + 2*$L, $T + 3*$L)}]
    m2v $cx $lo $hi
    via2 [sq $cx $T]
    via2 [sq 18.54 $T]
    m3h $T $cx 18.90
}

# ----------------------------------------------------------------- power
# VPWR rails tied by a met2 strap at x 11.16, VGND rails at x 10.08 (the
# diff_bufs' straps also tie the VGND rails)
m2v 11.16 2.88 9.72
foreach y {2.88 9.36} { via1 [sq 11.16 $y] }
m2v 10.08 -0.36 12.96
foreach y {-0.36 6.12 12.60} { via1 [sq 10.08 $y] }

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
# in schematic port order: qa a qb b vdd gnd qa_b qb_b
mkpin qa m1 [pin x6 y]
mkpin a m1 $CLKPIN(x1)
mkpin qb m1 [pin x7 y]
mkpin b m1 $CLKPIN(x2)
rail_pins vdd {2.88 9.36} power
rail_pins gnd {-0.36 6.12 12.60} ground
mkpin qa_b m1 [pin x6 y_b]
mkpin qb_b m1 [pin x7 y_b]

# outline: the rails' outer edges
box values 0um -0.54um ${W}um 13.14um
property FIXED_BBOX [box values]

save $cellname
select top cell; drc check; drc catchup
puts "R $cellname: DRC [expr {[llength [drc listall why]] / 2}] rule(s): [drc listall why]"
quit -noprompt
