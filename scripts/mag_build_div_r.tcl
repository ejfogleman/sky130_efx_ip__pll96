# efx_pll96_div_r layout: lvdig cells in two abutted rows sharing the VPWR
# rail, routed over the cells on met2 (vertical) and met3 (horizontal).
# Run from mag/:
#   cd mag && magic -dnull -noconsole ../scripts/mag_build_div_r.tcl
# Deletes and rebuilds mag/efx_pll96_div_r.mag.
#
# Floorplan (y up):
#   top row    (flipped)  : tap | and2_2 x3 | mux2_2 x1 | dfrbp_2 xdff0 | tap
#   bottom row (unflipped): tap | mux2_2 x2 | dfrbp_2 xdff1 | tap | fillers
# Rails (met1, from the cells): VGND -0.54..0.18, shared VPWR 2.70..3.42,
# VGND 5.94..6.66.
# Pins: clk, en, r[1], r[0] on met2 at the top edge (clk leftmost);
# clk_r on met1 at the left edge; vdd / gnd on the met1 rails at both edges.
#
# Pin access: mcon + 2L x 2L met1 pad on the cell's li pin label, via1 on top
# where met2 continues. The cells use li and met1 (rails, the muxes' strap,
# the flops' clock/reset lines), so met2 and met3 run freely over them.
# Short in-row connections stay on met1 where the cells leave a free band:
#   - and2 / mux / the flop's first 0.54 um: local y 0.36..0.62 is taken by
#     the mux's strap, so the band used is local y 1.98..2.34;
#   - the flops' free track, local y 0.36..0.62, carries Q_N -> D (D's
#     pad, via1, met2 down, via1 onto the track).

set cellname efx_pll96_div_r
if {[file exists $cellname.mag]} { file delete $cellname.mag }

set L 0.18
set U 0.005            ;# lvdig .mag internal unit (magscale 1 2), um

# ---------------------------------------------------------------- placement
set Ybot 0.0           ;# bottom row origin (bbox -0.18 .. 3.06)
set Ytop 6.12          ;# top row origin, flipped (bbox 3.06 .. 6.30)
set Yedge 6.66         ;# top edge (top VGND rail's outer edge)

proc width {cell} {
    foreach d [list . {*}[path search]] {
        set f [file join $d $cell.mag]
        if {[file exists $f]} break
    }
    set h [open $f]; set t [read $h]; close $h
    regexp {string FIXED_BBOX (-?\d+) -?\d+ (-?\d+) -?\d+} $t -> x0 x1
    return [expr {($x1 - $x0) * 0.005}]
}

set ROWS [list \
    [list $Ytop 1 {tapvpwrvgnd_1 {and2_2 x3} {mux2_2 x1} {dfrbp_2 xdff0} tapvpwrvgnd_1}] \
    [list $Ybot 0 {tapvpwrvgnd_1 {mux2_2 x2} {dfrbp_2 xdff1} tapvpwrvgnd_1 filler8 filler8 filler4}]]

load $cellname
array set INST {}
set ntap 0
foreach row $ROWS {
    lassign $row y flip cells
    set x 0.0
    foreach c $cells {
        lassign $c cname iname
        set cell sky130_efx_lvdig__$cname
        if {$iname eq {}} { set iname ${cname}_[incr ntap] }
        set xs [format %.3f $x]; set ys [format %.3f $y]
        box values ${xs}um ${ys}um ${xs}um ${ys}um
        if {$flip} {
            getcell $cell v child 0 0 parent ${xs}um ${ys}um
        } else {
            getcell $cell child 0 0 parent ${xs}um ${ys}um
        }
        identify $iname
        set INST($iname) [list $x $y $flip]
        set x [expr {$x + [width $cell]}]
    }
    puts "row y=$y width [format %.2f $x] um"
}
set W 29.88

# ------------------------------------------------------------ geometry utils
# global box of a cell-local box (lvdig internal units)
proc G {inst lx0 ly0 lx1 ly1} {
    global INST U
    lassign $INST($inst) x y flip
    set gx0 [expr {$x + $lx0 * $U}]; set gx1 [expr {$x + $lx1 * $U}]
    if {$flip} {
        set gy0 [expr {$y - $ly1 * $U}]; set gy1 [expr {$y - $ly0 * $U}]
    } else {
        set gy0 [expr {$y + $ly0 * $U}]; set gy1 [expr {$y + $ly1 * $U}]
    }
    return [list $gx0 $gy0 $gx1 $gy1]
}
proc R {layer b} { efx::rect $layer {*}$b }
proc cut {ctype b in} {
    lassign $b x0 y0 x1 y1
    tech unlock *
    efx::rect $ctype [expr {$x0 + $in}] [expr {$y0 + $in}] [expr {$x1 - $in}] [expr {$y1 - $in}]
    tech revert
}
proc sq {x y} { list $x $y [expr {$x + 2*$::L}] [expr {$y + 2*$::L}] }
# mcon on a 2L x 2L box (li + met1 + viali, as efx mcon)
proc mcon {b} { R li $b; R m1 $b; cut viali $b [expr {$::L / 2}] }
# via1 on a 2L x 2L box (met1 + met2 + via1, as efx via1)
proc via1 {b} { R m1 $b; R m2 $b; cut via1 $b 0.03 }
# via2 on a 2L x 2L box: Magic's via2 area is the 0.20 cut + 0.04; met2 runs
# L past it vertically for the 0.085 one-direction enclosure
proc via2 {b} {
    lassign $b x0 y0 x1 y1
    R m2 [list $x0 [expr {$y0 - $::L}] $x1 [expr {$y1 + $::L}]]
    R m3 $b
    cut via2 $b 0.04
}
proc m2v {x0 y0 y1} {
    R m2 [list $x0 [expr {min($y0,$y1)}] [expr {$x0 + 2*$::L}] [expr {max($y0,$y1)}]]
}
proc m1h {y0 x0 x1} {
    R m1 [list [expr {min($x0,$x1)}] $y0 [expr {max($x0,$x1)}] [expr {$y0 + 2*$::L}]]
}
proc m1v {x0 y0 y1} {
    R m1 [list $x0 [expr {min($y0,$y1)}] [expr {$x0 + 2*$::L}] [expr {max($y0,$y1)}]]
}
proc m3h {y0 x0 x1} {
    R m3 [list [expr {min($x0,$x1)}] $y0 [expr {max($x0,$x1)}] [expr {$y0 + 2*$::L}]]
}
proc x0 {b} { lindex $b 0 }
proc y0 {b} { lindex $b 1 }
proc ym {b} { expr {([lindex $b 1] + [lindex $b 3]) / 2} }

# ---------------------------------------------------------- pins of cells
# li pin label boxes, cell-local units (from the lvdig .mag files)
array set PIN {
    and2_2.A   {252 216 324 288}  and2_2.B {36 216 108 288}  and2_2.X {504 216 576 288}
    mux2_2.A0  {144 288 216 360}  mux2_2.A1 {972 288 1044 360}
    mux2_2.S   {612 180 684 252}  mux2_2.X  {1260 216 1332 288}
    dfrbp_2.D {540 252 612 324}
    dfrbp_2.CLK {36 216 108 288}  dfrbp_2.Q {2592 216 2664 288}
    dfrbp_2.Q_N {3204 216 3276 288}
}
array set TYPE {x3 and2_2 x1 mux2_2 x2 mux2_2 xdff0 dfrbp_2 xdff1 dfrbp_2}
proc pin {inst p} { global PIN TYPE; G $inst {*}$PIN($TYPE($inst).$p) }
# mcon pad on a pin, plus via1 if met2 continues from it; returns the box
proc pad {inst p {v1 0}} {
    set b [pin $inst $p]; mcon $b
    if {$v1} { via1 $b }
    return $b
}
# free met1 band (local y) in and2 / mux / the flop's first 0.54 um
set UB {396 468}
proc band {inst} { y0 [G $inst 0 [lindex $::UB 0] 0 [lindex $::UB 1]] }
# flop RESET_B: via1 onto the cell's own RESET_B met1 line (local y 439..495)
proc rb {inst} { set b [G $inst 1584 432 1656 504]; via1 $b; return $b }

# ---------------------------------------------------- in-cell met1 routes
# flop Q_N -> D on the flop's free met1 track, local y 72..124
proc qn_to_d {inst} {
    set d [pad $inst D 1]
    tech unlock *; R via1 [G $inst 550 72 602 124]; tech revert
    R m2 [G $inst 540 72 612 324]
    pad $inst Q_N
    R m1 [G $inst 3204 72 3276 288]
    R m1 [G $inst 540 72 3276 124]
}
qn_to_d xdff0
qn_to_d xdff1

# net6: x3.X -> x1.A0 -> xdff0.CLK on the top row's met1 band
set by [band x3]
set b1 [pad x3 X]; set b2 [pad x1 A0]; set b3 [pad xdff0 CLK]
m1h $by [x0 $b1] [expr {[x0 $b3] + 2*$L}]
foreach b [list $b1 $b2 $b3] { m1v [x0 $b] [ym $b] [expr {$by + $L}] }

# clk: top pin at x 0.18, met2 down to via1 on the band, met1 over to A
set a [pad x3 A]
set clkx 0.18
via1 [sq $clkx $by]
m2v $clkx $by $Yedge
m1h $by $clkx [expr {[x0 $a] + 2*$L}]
m1v [x0 $a] [ym $a] [expr {$by + $L}]
set CLKPIN [list $clkx [expr {$Yedge - 2*$L}] [expr {$clkx + 2*$L}] $Yedge]

# clk_r: x2.X to the bottom row's met1 band, then left to the edge
set ky [band x2]
set b [pad x2 X]
m1v [x0 $b] [ym $b] [expr {$ky + $L}]
m1h $ky 0 [expr {[x0 $b] + 2*$L}]
set CLKRPIN [sq 0 $ky]

# ------------------------------------------------------- met2 / met3 nets
# a net on met3 track T (bottom edge): every access box (already carrying
# via1) gets a met2 column to a via2 on the track
proc net3 {T boxes} {
    set xs {}
    foreach b $boxes {
        set x [x0 $b]
        via2 [sq $x $T]
        m2v $x [ym $b] [expr {$T + $::L}]
        lappend xs $x
    }
    m3h $T [tcl::mathfunc::min {*}$xs] [expr {[tcl::mathfunc::max {*}$xs] + 2*$::L}]
}

# en: top pin over x3.B, met2 down to B's pad; met3 to the flops' RESET_B
set b [pad x3 B 1]
m2v [x0 $b] [ym $b] $Yedge
set ENPIN [list [x0 $b] [expr {$Yedge - 2*$L}] [expr {[x0 $b] + 2*$L}] $Yedge]
net3 5.40 [list $b [rb xdff0] [rb xdff1]]

# net2: xdff0.Q -> x1.A1, xdff1.CLK
net3 2.52 [list [pad xdff0 Q 1] [pad x1 A1 1] [pad xdff1 CLK 1]]
# net4: x1.X -> x2.A0
net3 3.24 [list [pad x1 X 1] [pad x2 A0 1]]
# net5: xdff1.Q -> x2.A1
net3 0.36 [list [pad xdff1 Q 1] [pad x2 A1 1]]

# r[0]: top pin straight down to x1.S; r[1]: down through the top row to x2.S
set b [pad x1 S 1]
m2v [x0 $b] [ym $b] $Yedge
set R0PIN [list [x0 $b] [expr {$Yedge - 2*$L}] [expr {[x0 $b] + 2*$L}] $Yedge]
set b [pad x2 S 1]
m2v [x0 $b] [ym $b] $Yedge
set R1PIN [list [x0 $b] [expr {$Yedge - 2*$L}] [expr {[x0 $b] + 2*$L}] $Yedge]

# ----------------------------------------------------------------- power
set VGND {{-0.54 0.18} {5.94 6.66}}
set VPWR {{2.70 3.42}}
# the VGND rails meet through a met2 strap at the right end
set sx [expr {$W - 2*$L}]
m2v $sx -0.54 6.66
foreach r $VGND { via1 [list $sx [expr {[lindex $r 0] + $L}] [expr {$sx + 2*$L}] [expr {[lindex $r 1] - $L}]] }

# ------------------------------------------------------------------ pins
# in schematic port order: en clk clk_r r[1] vdd gnd r[0]
proc mkpin {name layer b {use default}} {
    lassign $b x0 y0 x1 y1
    box values ${x0}um ${y0}um ${x1}um ${y1}um
    efx::pin_place $name $layer 1 FreeSans 0.18 center {} default $use
}
proc rail_pins {name rails use} {
    foreach r $rails {
        lassign $r y0 y1
        foreach x [list 0 [expr {$::W - 2*$::L}]] {
            set b [list $x [expr {$y0 + $::L}] [expr {$x + 2*$::L}] [expr {$y1 - $::L}]]
            R m1 $b
            mkpin $name m1 $b $use
        }
    }
}
mkpin en m2 $ENPIN
mkpin clk m2 $CLKPIN
mkpin clk_r m1 $CLKRPIN
mkpin {r[1]} m2 $R1PIN
rail_pins vdd $VPWR power
rail_pins gnd $VGND ground
mkpin {r[0]} m2 $R0PIN

# outline: rails' outer edges
box values 0um -0.54um ${W}um ${Yedge}um
property FIXED_BBOX [box values]

save $cellname
quit -noprompt
