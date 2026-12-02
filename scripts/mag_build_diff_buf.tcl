# efx_pll96_diff_buf layout: two abutted rows in the lvdig row frame (rails,
# wells, taps, device geometry), sharing the VPWR rail. Devices are painted
# flat (no subcells), so the flipped row is a plain mirror. Routing on li and
# met1 inside the rows, met2 only for a_b (between the rows) and the gnd strap.
# Run from mag/:
#   cd mag && magic -dnull -noconsole ../scripts/mag_build_diff_buf.tcl
# Deletes and rebuilds mag/efx_pll96_diff_buf.mag.
#
# Floorplan (y up), 10.08 x 7.20 um over the rails' outer edges:
#   row 1 (flipped): tap | R1/R0 (as lvdig conb_1) | TG pmos MP20 | TG nmos MN20 | INV21 | tap
#   row 0          : tap | INV1 (MN1/MP1) | INV10 | INV11 | tap
# Inverters: nmos 1 finger W 0.72, pmos 4 fingers W 0.63 (2.52), on the lvdig
# 0.54 strip pitch; gates joined by a poly bar with a polycont in the gap
# between the device rows (local y 1.08..1.44), outputs joined by an li bar in
# the same gap. INV11 and INV21 sit at the same x, mirrored, for y / y_b.
# Nets:
#   a    : met1 from the left edge to INV1's polycont (row 0 gap)
#   a_b  : INV1's output bar runs on li to INV10's polycont; a met2 column at
#          x 3.06 rises from it to row 1, where the TG pmos's a_b strips (met1
#          over the pmos) and the TG nmos's a_b strip (met1 over the nmos row)
#          land on it
#   net2 : TG pmos/nmos net2 strips on the row-1 gap li bar, to INV21's polycont
#   vlo  : R0's upper head, li in the row-1 gap to the TG pmos polycont
#   vhi  : R1's lower head, met1 to the TG nmos's polycont (above its gate)
#   y_b, y: output bars, met1 to the right edge
# Pins: a (met1, left edge), y_b / y (met1, right edge), a_b (met2, x 3.06),
# vdd / gnd (met1 on the rails at both edges). A met2 strap at each end ties
# the two VGND rails.

set cellname efx_pll96_diff_buf
if {[file exists $cellname.mag]} { file delete $cellname.mag }
load $cellname

set L 0.18
set W 10.08            ;# row width (28 rail-contact slots of 0.36)
set Y1 6.12            ;# row 1 mirror line: global y = Y1 - local y

# ------------------------------------------------------------ row transform
# local box (row frame: VGND at the bottom, as an unflipped lvdig cell) to a
# global box
proc G {row x0 y0 x1 y1} {
    if {$row == 0} { return [list $x0 $y0 $x1 $y1] }
    return [list $x0 [expr {$::Y1 - $y1}] $x1 [expr {$::Y1 - $y0}]]
}
proc P {row layer x0 y0 x1 y1} { efx::rect $layer {*}[G $row $x0 $y0 $x1 $y1] }
proc cut {row ctype x0 y0 x1 y1} {
    tech unlock *
    efx::rect $ctype {*}[G $row $x0 $y0 $x1 $y1]
    tech revert
}
proc boxg {b} {
    lassign $b x0 y0 x1 y1
    box values [format %.3fum $x0] [format %.3fum $y0] [format %.3fum $x1] [format %.3fum $y1]
}
# 2L x 2L contacts at a local box (lower-left x, y)
proc polycont {row x y} {
    boxg [G $row $x $y [expr {$x + 2*$::L}] [expr {$y + 2*$::L}]]; efx::polycont_draw
}
proc mcon {row x y} {
    set x1 [expr {$x + 2*$::L}]; set y1 [expr {$y + 2*$::L}]
    P $row li $x $y $x1 $y1; P $row m1 $x $y $x1 $y1
    cut $row viali [expr {$x + $::L/2}] [expr {$y + $::L/2}] [expr {$x1 - $::L/2}] [expr {$y1 - $::L/2}]
}
proc via1 {row x y} {
    set x1 [expr {$x + 2*$::L}]; set y1 [expr {$y + 2*$::L}]
    P $row m1 $x $y $x1 $y1; P $row m2 $x $y $x1 $y1
    cut $row via1 [expr {$x + 0.03}] [expr {$y + 0.03}] [expr {$x1 - 0.03}] [expr {$y1 - 0.03}]
}

# ----------------------------------------------- rails, wells, taps (lvdig)
proc rails {row} {
    P $row m1 0 -0.54 $::W 0.18
    P $row m1 0 2.70 $::W 3.42
    P $row li 0 -0.36 $::W 0
    P $row li 0 2.88 $::W 3.24
    P $row nwell 0 1.44 $::W 3.42
    P $row pwell 0 0 $::W 1.08
    for {set k 0} {$k < round($::W / 0.36)} {incr k} {
        set x [expr {0.36 * $k}]
        cut $row viali [expr {$x + 0.095}] -0.265 [expr {$x + 0.265}] -0.095
        cut $row viali [expr {$x + 0.095}] 2.975 [expr {$x + 0.265}] 3.145
    }
}
# tapvpwrvgnd_1 at x (0.72 wide): p-tap to VGND, n-tap to VPWR
proc tap {row x} {
    set a [expr {$x + 0.18}]; set b [expr {$x + 0.54}]
    P $row psd $a 0 $b 0.90;    P $row li $a 0 $b 0.90
    cut $row psc [expr {$x + 0.275}] 0.12 [expr {$x + 0.445}] 0.78
    P $row nsd $a 1.62 $b 2.88; P $row li $a 1.62 $b 2.88
    cut $row nsc [expr {$x + 0.275}] 1.74 [expr {$x + 0.445}] 2.76
    P $row nwell [expr {$x - 0.18}] 1.44 [expr {$x + 0.90}] 3.42
}

# ------------------------------------------------------------------ devices
# Geometry of lvdig's nmos_n4_f1_l150_ff (W 0.72, origin y 0.18) and
# pmos_n3f5_f1_l150_hvt_ff (W 0.63, origin y 2.07), fingers on a 0.54 pitch,
# strip k at x0 + 0.54k; gate k at x0 + 0.54k + 0.195..0.345.
proc nmos {row x0 nf {ptop 1.08}} {
    set x1 [expr {$x0 + 0.54 * $nf}]
    P $row ndiff [expr {$x0 - 0.18}] 0.18 [expr {$x1 + 0.18}] 0.90
    for {set k 0} {$k < $nf} {incr k} {
        set g [expr {$x0 + 0.54 * $k + 0.195}]
        P $row poly $g 0 [expr {$g + 0.15}] $ptop
        P $row nmos $g 0.18 [expr {$g + 0.15}] 0.90
    }
    for {set k 0} {$k <= $nf} {incr k} {
        set s [expr {$x0 + 0.54 * $k}]
        cut $row ndc [expr {$s - 0.085}] 0.36 [expr {$s + 0.085}] 0.72
        P $row li [expr {$s - 0.18}] 0.18 [expr {$s + 0.18}] 0.90
    }
}
proc pmos {row x0 nf} {
    set x1 [expr {$x0 + 0.54 * $nf}]
    P $row pdiff [expr {$x0 - 0.18}] 2.07 [expr {$x1 + 0.18}] 2.70
    for {set k 0} {$k < $nf} {incr k} {
        set g [expr {$x0 + 0.54 * $k + 0.195}]
        P $row poly $g 1.44 [expr {$g + 0.15}] 2.88
        P $row pmoshvt $g 2.07 [expr {$g + 0.15}] 2.70
    }
    for {set k 0} {$k <= $nf} {incr k} {
        set s [expr {$x0 + 0.54 * $k}]
        cut $row pdc [expr {$s - 0.085}] 2.25 [expr {$s + 0.085}] 2.61
        P $row li [expr {$s - 0.18}] 2.07 [expr {$s + 0.18}] 2.70
    }
}
# li column on strip x, local y0..y1
proc strip {row x y0 y1} { P $row li [expr {$x - 0.18}] $y0 [expr {$x + 0.18}] $y1 }

# Inverter, strip 0 at x0: nmos on strips 0-1, pmos on strips 0-4 (rails on
# the even strips, output on 1 and 3). Gate bar in the gap with its polycont
# over strip 0; output bar in the gap over strips 1..3. Returns the output
# bar's right edge.
proc inv {row x0} {
    nmos $row $x0 1
    pmos $row $x0 4
    P $row poly [expr {$x0 - 0.18}] 1.08 [expr {$x0 + 0.54 * 3 + 0.36}] 1.44
    polycont $row [expr {$x0 - 0.18}] 1.08
    strip $row $x0 0 0.36
    foreach k {0 2 4} { strip $row [expr {$x0 + 0.54 * $k}] 2.52 2.88 }
    strip $row [expr {$x0 + 0.54}] 0.54 2.16
    strip $row [expr {$x0 + 1.62}] 1.08 2.16
    P $row li [expr {$x0 + 0.36}] 1.08 [expr {$x0 + 1.80}] 1.44
    return [expr {$x0 + 1.80}]
}

# poly resistor head / body as lvdig conb_1, column centred at x c
proc rhead {row c y0} {
    P $row poly [expr {$c - 0.225}] $y0 [expr {$c + 0.225}] [expr {$y0 + 0.36}]
    P $row li [expr {$c - 0.18}] $y0 [expr {$c + 0.18}] [expr {$y0 + 0.36}]
    set m [expr {$y0 + 0.18}]
    cut $row pc [expr {$c - 0.085}] [expr {$m - 0.085}] [expr {$c + 0.085}] [expr {$m + 0.085}]
}
proc rbody {row c y0} { P $row rmp [expr {$c - 0.225}] $y0 [expr {$c + 0.225}] [expr {$y0 + 0.54}] }

# ==================================================================== row 0
rails 0
tap 0 0
tap 0 9.36
set X1 1.08; set X10 3.96; set X11 6.84
inv 0 $X1
inv 0 $X10
set yb [inv 0 $X11]
# a_b: INV1's output bar on to INV10's polycont
P 0 li [expr {$X1 + 0.36}] 1.08 [expr {$X10 + 0.18}] 1.44
# net1: INV10's output bar on to INV11's polycont
P 0 li [expr {$X10 + 0.36}] 1.08 [expr {$X11 + 0.18}] 1.44
# a: met1 from the left edge onto INV1's polycont
mcon 0 [expr {$X1 - 0.18}] 1.08
P 0 m1 0 1.08 [expr {$X1 + 0.18}] 1.44
# y_b: met1 from INV11's output bar to the right edge
mcon 0 [expr {$yb - 0.36}] 1.08
P 0 m1 [expr {$yb - 0.36}] 1.08 $W 1.44

# ==================================================================== row 1
rails 1
tap 1 0
tap 1 9.36
# R0 (vlo, gnd) below, R1 (vhi, vdd) above, centred at x 1.26
set RC 1.26
rhead 1 $RC 0.00; rbody 1 $RC 0.36; rhead 1 $RC 0.90
rhead 1 $RC 1.62; rbody 1 $RC 1.98; rhead 1 $RC 2.52
# TG pmos MP20: strips 2.16 .. 4.32, a_b on the even strips, net2 on the odd
set TP 2.16
pmos 1 $TP 4
P 1 poly [expr {$TP - 0.18}] 1.08 [expr {$TP + 0.54 * 3 + 0.36}] 1.44
polycont 1 [expr {$TP - 0.18}] 1.08
# vlo: R0's upper head up into the gap, li over to the TG pmos polycont
P 1 li [expr {$RC - 0.18}] 0.90 [expr {$RC + 0.18}] 1.44
P 1 li [expr {$RC - 0.18}] 1.08 [expr {$TP + 0.18}] 1.44
# TG nmos MN20: a_b strip at 5.04, net2 strip at 5.58; its gate (vhi) runs up
# past the gap to a polycont at local y 1.62..1.98, right of the pmos
set TN 5.04
nmos 1 $TN 1 1.98
polycont 1 [expr {$TN + 0.18}] 1.62
# INV21 at the same x as INV11
set y [inv 1 $X11]
# net2: TG pmos odd strips and TG nmos net2 strip into the gap; li bar to
# INV21's polycont
foreach k {1 3} { strip 1 [expr {$TP + 0.54 * $k}] 1.08 2.16 }
strip 1 [expr {$TN + 0.54}] 0.54 1.44
P 1 li [expr {$TP + 0.36}] 1.08 [expr {$X11 + 0.18}] 1.44
# vhi: R1's lower head, met1 to the TG nmos polycont
mcon 1 [expr {$RC - 0.18}] 1.62
mcon 1 [expr {$TN + 0.18}] 1.62
P 1 m1 [expr {$RC - 0.18}] 1.62 [expr {$TN + 0.54}] 1.98
# a_b in row 1: met1 over the TG pmos's even strips (local 2.16..2.52), and
# from the TG nmos's a_b strip (local 0.36..0.72) to the a_b column
set AX 3.06
foreach k {0 2 4} { mcon 1 [expr {$TP + 0.54 * $k - 0.18}] 2.16 }
P 1 m1 [expr {$TP - 0.18}] 2.16 [expr {$TP + 0.54 * 4 + 0.18}] 2.52
mcon 1 [expr {$TN - 0.18}] 0.36
P 1 m1 $AX 0.36 [expr {$TN + 0.18}] 0.72
# y: met1 from INV21's output bar to the right edge
mcon 1 [expr {$y - 0.36}] 1.08
P 1 m1 [expr {$y - 0.36}] 1.08 $W 1.44

# ===================================================================== a_b
# met2 column at AX: row 0 output bar (pad + via1), row 1 pmos track, row 1
# nmos track
mcon 0 $AX 1.08
via1 0 $AX 1.08
via1 1 $AX 2.16
via1 1 $AX 0.36
efx::rect m2 $AX 1.08 [expr {$AX + 2*$L}] [expr {$Y1 - 0.36}]

# ============================================================ power, pins
# the two VGND rails meet through a met2 strap at each end
foreach sx [list 0.18 [expr {$W - 0.54}]] {
    efx::rect m2 $sx -0.36 [expr {$sx + 2*$L}] [expr {$Y1 + 0.36}]
    via1 0 $sx -0.36
    via1 1 $sx -0.36
}

proc mkpin {name layer b {use default}} {
    boxg $b
    efx::pin_place $name $layer 1 FreeSans 0.18 center {} default $use
}
# in schematic port order: vdd a y_b y gnd a_b
foreach x [list 0 [expr {$W - 2*$L}]] {
    mkpin vdd m1 [list $x 2.88 [expr {$x + 2*$L}] 3.24] power
}
mkpin a m1 {0 1.08 0.36 1.44}
mkpin y_b m1 [list [expr {$W - 2*$L}] 1.08 $W 1.44]
mkpin y m1 [list [expr {$W - 2*$L}] [expr {$Y1 - 1.44}] $W [expr {$Y1 - 1.08}]]
foreach x [list 0 [expr {$W - 2*$L}]] {
    mkpin gnd m1 [list $x -0.36 [expr {$x + 2*$L}] 0] ground
    mkpin gnd m1 [list $x [expr {$Y1 + 0.00}] [expr {$x + 2*$L}] [expr {$Y1 + 0.36}]] ground
}
mkpin a_b m2 [list $AX [expr {$Y1 - 1.62}] [expr {$AX + 2*$L}] [expr {$Y1 - 1.26}]]

# outline: the rails' outer edges
box values 0um -0.54um ${W}um [expr {$Y1 + 0.54}]um
property FIXED_BBOX [box values]

save $cellname
select top cell; drc check; drc catchup
puts "R $cellname: DRC [drc list count total]"
quit -noprompt
