#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Build the efx_pll96_div_f layout: lvdig cells in four abutted rows,
routed over the cells on met2 (vertical) and met3 (horizontal), with short
same-row links on met1 where the cells leave room. The method is that of
scripts/mag_build_div_r.tcl (lvdig README, "Using the cells in a layout");
here placement, track choice and spacing checks are done in Python.

    python3 scripts/mag_build_div_f.py      # from the repo root

Writes a Magic script (in a temporary directory, removed afterwards; set
KEEP=1 to keep it) and runs it in mag/, which deletes and rebuilds
mag/efx_pll96_div_f.mag. Before anything is drawn, every shape is checked
against the other shapes (spacing, and Magic's same-net notches) and the
cells' own met1 (from flattened copies of the cells); via areas are checked
against each other. DRC and LVS are still the final word:
make lvs CELL=efx_pll96_div_f, and DRC in both drc(full) and drc(fast).

Floorplan (y up), each row from a 6L tap (under the power straps) to a 4L tap:
  R3 (flipped)  : x21 mux | x15 edfx (bit 4) | x19 x18 | x16 dfxtp | x14 clkbuf
  R2 (unflipped): x3 x4 x13 | x12 mux | x11 edfx (bit 3)
  R1 (flipped)  : x7 x10 x17 | x9 mux | x8 edfx (bit 2)
  R0 (unflipped): x1 mux | x2 dfxbp (bit 0) | x6 mux | x5 edfx (bit 1)
Shorter rows are padded after their closing tap with decap20 (vdd-gnd decoupling)
where it fits, then fillers.
Pins: c[4:0] on met2 at the bottom edge; clk and clk_f on met1 at the right
edge; vdd / gnd on the met1 rails at both edges. Met2 straps at the left end
tie the VGND rails together and the VPWR rails together.
"""
import itertools
import math
import os
import shutil
import subprocess
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIB = os.path.join(ROOT, "dependencies", "sky130_efx_ip__lvdig", "mag")
WORK = tempfile.mkdtemp(prefix="div_f_")  # flattened cells, build.tcl; removed at the end
CELL = "efx_pll96_div_f"
P = "sky130_efx_lvdig__"

L = 36                                  # 0.18 um in internal units (0.005 um)
SPACE = {"m1": 28, "m2": 28, "m3": 60}  # met1.2, met2.2, met3.2


# ------------------------------------------------------------ library cells
def read_cell(name):
    """FIXED_BBOX width and li pin label boxes of an lvdig cell."""
    w, pins = None, {}
    with open(os.path.join(LIB, P + name + ".mag")) as f:
        for line in f:
            t = line.split()
            if line.startswith("string FIXED_BBOX"):
                w = int(t[4]) - int(t[2])
            elif t and t[0] == "flabel" and t[1] == "locali":
                k = 3 if t[2] == "s" else 2
                pins[t[-1]] = tuple(map(int, t[k:k + 4]))
    return w, pins


def flat_met1(names):
    """met1 rectangles of each cell, from flattened copies (device subcells
    included)."""
    os.makedirs(WORK, exist_ok=True)
    tcl = []
    for n in names:
        tcl += [f"load {P}{n}", f"flatten {n}_flat", f"load {n}_flat",
                f"save {WORK}/{n}_flat"]
    tcl.append("quit -noprompt")
    subprocess.run(["magic", "-dnull", "-noconsole"], input="\n".join(tcl),
                   text=True, cwd=os.path.join(ROOT, "mag"), check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    out = {}
    for n in names:
        layer, rects = None, []
        with open(os.path.join(WORK, n + "_flat.mag")) as f:
            for line in f:
                t = line.split()
                if t and t[0] == "<<":
                    layer = t[1]
                elif t and t[0] == "rect" and layer == "metal1":
                    rects.append(tuple(map(int, t[1:5])))
        out[n] = rects
    return out


# ---------------------------------------------------------------- placement
# Rows bottom to top; odd rows are flipped so neighbours share a rail. Each
# entry is a bare cell type (taps, fillers) or (type, instance); "OFF" marks
# where a row's offset filler goes. Every row has a tap at both ends and one
# between its bits, so no diffusion is more than ~13 um from a tap (LU.2 and
# LU.3 allow 15).
ROW_PLAN = [
    ["tapvpwrvgnd_2", "OFF", ("mux2_1", "x1"), ("dfxbp_2", "x2"), "tapvpwrvgnd_1",
     ("mux2_1", "x6"), ("edfxbp_1", "x5"), "tapvpwrvgnd_1"],
    ["tapvpwrvgnd_2", "OFF", ("and2_1", "x7"), ("and3_1", "x10"), ("and2_1", "x17"),
     ("mux2_1", "x9"), "tapvpwrvgnd_1", ("edfxbp_1", "x8"), "tapvpwrvgnd_1"],
    ["tapvpwrvgnd_2", "OFF", ("nor2_2", "x3"), ("nor3_2", "x4"), ("and3_1", "x13"),
     ("mux2_1", "x12"), "tapvpwrvgnd_1", ("edfxbp_1", "x11"), "tapvpwrvgnd_1"],
    ["tapvpwrvgnd_2", "OFF", ("mux2_1", "x21"), ("edfxbp_1", "x15"), "tapvpwrvgnd_1",
     ("inv_1", "x19"), ("inv_2", "x18"), ("dfxtp_2", "x16"), ("clkbuf_2", "x14"),
     "tapvpwrvgnd_1"],
]
ROWH = 648                     # 3.24 um
NROW = len(ROW_PLAN)
# row r spans y 648r - 36 .. 648r + 612; an unflipped row's origin is at
# 648r, a flipped row's at its top, 648r + 576
ORIGIN = [(ROWH * r + (576 if r % 2 else 0), r % 2 == 1) for r in range(NROW)]
# rails (met1, 4L, centred on the row edges): VGND on even edges, VPWR on odd
RAILS = {"gnd": [(ROWH * k - 36 - 72, ROWH * k - 36 + 72) for k in range(0, NROW + 1, 2)],
         "vdd": [(ROWH * k - 36 - 72, ROWH * k - 36 + 72) for k in range(1, NROW + 1, 2)]}
YBOT = -108
YTOP = ROWH * NROW - 36 + 72
BOTTOM_MUX = ["x1", "x6", "x9", "x12", "x21"]          # c[0] .. c[4] go to A1

TYPES = sorted({(c[0] if isinstance(c, tuple) else c) for r in ROW_PLAN for c in r
                if c != "OFF"} | {"decap20", "filler2", "filler4", "filler6", "filler8"})
LIBC = {t: read_cell(t) for t in TYPES}


def place(offsets):
    """Place the rows with the given offset filler (in L) per row."""
    inst, placed, widths = {}, [], []
    for (y, flip), cells, off in zip(ORIGIN, ROW_PLAN, offsets):
        x = 0
        for c in cells:
            if c == "OFF":
                if off:
                    placed.append((f"filler{off}", None, x, y, flip))
                    x += off * L
                continue
            t, name = c if isinstance(c, tuple) else (c, None)
            placed.append((t, name, x, y, flip))
            if name:
                inst[name] = (t, x, y, flip)
            x += LIBC[t][0]
        widths.append(x)
    return inst, placed, widths


def all_pads(inst):
    out = {}
    for name, (t, x, y, flip) in inst.items():
        for p, (x0, y0, x1, y1) in LIBC[t][1].items():
            out[name + "." + p] = ((x + x0, y - y1, x + x1, y - y0) if flip
                                   else (x + x0, y + y0, x + x1, y + y1))
    return out


def bottom_clear(inst):
    """Each c[k] column (bottom edge to its mux's A1) clears every other pad."""
    pads = all_pads(inst)
    for m in BOTTOM_MUX:
        b = pads[m + ".A1"]
        c = (b[0], YBOT, b[2], b[3])
        for n, g in pads.items():
            if n != m + ".A1" and math.hypot(max(g[0] - c[2], c[0] - g[2], 0),
                                             max(g[1] - c[3], c[1] - g[3], 0)) < SPACE["m2"]:
                return False
    return True


# Offsets (0..8L at the start of each row) are searched so that every c[k]
# column, running up from the bottom edge to its mux, clears the other rows'
# pins; the narrowest such placement wins.
best = None
for offs in itertools.product((0, 2, 4, 6, 8), repeat=NROW):
    inst, placed, widths = place(offs)
    if bottom_clear(inst):
        key = (max(widths), sum(offs))
        if best is None or key < best[0]:
            best = (key, offs)
if best is None:
    raise SystemExit("no row offsets clear the c[k] columns")
OFFS = best[1]
inst, placed, widths = place(OFFS)
W = max(widths)
for (y, flip), x in zip(ORIGIN, widths):          # pad short rows at the end:
    gap_l = (W - x) // L                           # decap20 where it fits, then fillers
    for t, f in (("decap20", 20), ("filler8", 8), ("filler6", 6), ("filler4", 4),
                 ("filler2", 2)):
        while gap_l >= f:
            placed.append((t, None, x, y, flip))
            x += f * L
            gap_l -= f
    assert gap_l == 0, "row width not a multiple of 2L"
print("row offsets (L):", OFFS)


def xform(name, box):
    _, x, y, flip = inst[name]
    x0, y0, x1, y1 = box
    return (x + x0, y - y1, x + x1, y - y0) if flip else (x + x0, y + y0, x + x1, y + y1)


def pin_box(pin):
    name, p = pin.split(".")
    return xform(name, LIBC[inst[name][0]][1][p])


# ------------------------------------------------------------------ netlist
NETS = {
    "clk_bb": ["x14.X", "x2.CLK", "x5.CLK", "x8.CLK", "x11.CLK", "x15.CLK", "x16.CLK"],
    "q_b[0]": ["x2.Q_N", "x1.A0", "x5.DE", "x7.B", "x10.C", "x3.B"],
    "q_b[1]": ["x5.Q_N", "x6.A0", "x7.A", "x10.B"],
    "q_b[2]": ["x8.Q_N", "x9.A0", "x10.A"],
    "q_b[3]": ["x11.Q_N", "x12.A0", "x17.A"],
    "q_b[4]": ["x15.Q_N", "x21.A0"],
    "q[1]": ["x5.Q", "x3.A"],
    "q[2]": ["x8.Q", "x4.C"],
    "q[3]": ["x11.Q", "x4.B"],
    "q[4]": ["x15.Q", "x4.A"],
    "t[2]": ["x7.X", "x8.DE"],
    "t[3]": ["x10.X", "x11.DE", "x17.B"],
    "t[4]": ["x17.X", "x15.DE"],
    "net1": ["x1.X", "x2.D"],
    "net2": ["x6.X", "x5.D"],
    "net3": ["x9.X", "x8.D"],
    "net4": ["x12.X", "x11.D"],
    "net5": ["x21.X", "x15.D"],
    "ld": ["x18.Y", "x1.S", "x6.S", "x9.S", "x12.S", "x21.S"],
    "ld_b": ["x19.Y", "x18.A", "x13.C"],
    "clk_f": ["x16.Q", "x19.A"],
    "net6": ["x13.X", "x16.D"],
    "net8": ["x3.Y", "x13.B"],
    "net9": ["x4.Y", "x13.A"],
    "clk": ["x14.A"],
}
BOTTOM = {f"c[{k}]": m + ".A1" for k, m in enumerate(BOTTOM_MUX)}
for n, p in BOTTOM.items():
    NETS[n] = [p]
# x2.Q (net7) is unused

# -------------------------------------------------------- geometry & checks
shapes = []    # (layer, box, net): everything drawn here
obst = []      # cells' met1 (any net)
paint = []     # Tcl drawing ops


def gap(a, b):
    dx = max(b[0] - a[2], a[0] - b[2], 0)
    dy = max(b[1] - a[3], a[1] - b[3], 0)
    return math.hypot(dx, dy)


RESERVE = []   # (box, net): met2 keep-outs over every pin pad, not drawn


def clash(layer, box, net, cells=True):
    for l2, b2, n2 in shapes:
        if l2 != layer:
            continue
        g = gap(box, b2)
        if n2 != net and g < SPACE[layer]:
            return f"{layer} {net} {box} vs {n2} {b2}"
        if n2 == net and 0 < g < SPACE[layer]:
            return f"{layer} {net} {box} notch to its own {b2}"
    if layer == "m2":
        for b2, n2 in RESERVE:
            if n2 != net and gap(box, b2) < SPACE["m2"]:
                return f"m2 {net} {box} vs {n2}'s pad {b2}"
    if layer == "m1" and cells:
        for b2 in obst:
            if gap(box, b2) < SPACE["m1"]:
                return f"m1 {net} {box} vs cell met1 {b2}"
    return None


def add(layer, box, net, cells=True):
    c = clash(layer, box, net, cells)
    if c:
        raise SystemExit("clash: " + c)
    shapes.append((layer, box, net))
    paint.append(("rect", layer, box))


def ok(cands, net):
    return all(clash(l, b, net) is None for l, b in cands)


def norm(x0, y0, x1, y1):
    return (min(x0, x1), min(y0, y1), max(x0, x1), max(y0, y1))


def col(x, ya, yb):
    return norm(x, ya, x + 2 * L, yb)


def via2_shapes(x, T):
    return [("m2", (x, T - L, x + 2 * L, T + 3 * L)), ("m3", (x, T, x + 2 * L, T + 2 * L))]


FLAT = flat_met1(sorted({t for t, n, *_ in placed if n}))
for t, name, *_ in placed:
    if name:
        obst += [xform(name, b) for b in FLAT[t]]

# the rails run the full width (taps and fillers included): register them as
# their nets' met1 so nothing else comes near them (drawn by the cells)
for net, rails in RAILS.items():
    for r0, r1 in rails:
        shapes.append(("m1", (0, r0, W, r1), net))

# pin pads (met1 + mcon): DRC clean against their own cell by construction
# (lvdig "make pins"), so not checked against the cells' met1
PADS = {}
for net, pins in NETS.items():
    for p in pins:
        PADS[p] = pin_box(p)
        RESERVE.append((PADS[p], net))
        add("m1", PADS[p], net, cells=False)
        paint.append(("mcon", PADS[p]))

# power straps over the left 6L taps: gnd at x 0..2L, vdd at 3L..5L
for net, x in (("gnd", 0), ("vdd", 3 * L)):
    ys = [v for r in RAILS[net] for v in r]
    add("m2", (x, min(ys), x + 2 * L, max(ys)), net)
    for r0, r1 in RAILS[net]:
        b = (x, r0 + L, x + 2 * L, r1 - L)
        add("m1", b, net, cells=False)
        paint.append(("via1", b))


def via1_at(b, net):
    add("m2", b, net)
    paint.append(("via1", b))


routes = {}
# ---- bottom-edge control pins: a met2 column from the edge to the mux A1
for net, p in BOTTOM.items():
    b = PADS[p]
    via1_at(b, net)
    add("m2", col(b[0], YBOT, b[3]), net)
    routes[net] = "met2 from the bottom edge"

# ---- clk: met1 from the right edge to clkbuf A, at the nearest free y
a = PADS["x14.A"]
for ye in sorted(range(YBOT, YTOP - 2 * L + 1, L), key=lambda v: abs(v - a[1])):
    cand = [("m1", (a[0], ye, W, ye + 2 * L)),
            ("m1", norm(a[0], min(a[1], ye), a[0] + 2 * L, max(a[3], ye + 2 * L)))]
    if ok(cand, "clk"):
        for l, b in cand:
            add(l, b, "clk")
        PIN_CLK = (W - 2 * L, ye, W, ye + 2 * L)
        routes["clk"] = "met1 from the right edge"
        break
else:
    raise SystemExit("no met1 path for clk")

# ---- two-pin nets with both pads in one row: try a met1 L first
def m1_link(net, a, b):
    for h_pad, v_pad in ((a, b), (b, a)):
        hy = h_pad[1]
        h = norm(min(a[0], b[0]), hy, max(a[2], b[2]), hy + 2 * L)
        v = norm(v_pad[0], min(hy, v_pad[1]), v_pad[0] + 2 * L, max(hy + 2 * L, v_pad[3]))
        if ok([("m1", h), ("m1", v)], net):
            return [("m1", h), ("m1", v)]
    return None


def row_of(b):
    return (b[1] + 36) // ROWH


def m1_trunk(net, pads):
    """All pads in one row: a horizontal met1 trunk at a free height in the
    row, with a met1 riser from each pad. Returns the shapes or None."""
    r = row_of(pads[0])
    lo, hi = ROWH * r - 36 + 72 + L, ROWH * r - 36 + ROWH - 72 - L - 2 * L
    x0, x1 = min(b[0] for b in pads), max(b[2] for b in pads)
    ym = sum(b[1] for b in pads) / len(pads)
    for ty in sorted(range(lo - lo % L + L, hi + 1, L), key=lambda v: abs(v - ym)):
        cand = [("m1", (x0, ty, x1, ty + 2 * L))]
        cand += [("m1", norm(b[0], min(b[1], ty), b[2], max(b[3], ty + 2 * L))) for b in pads]
        if ok(cand, net):
            return cand
    return None


# same-row nets on met1: two-pin L links first, then trunks
for net, pins in NETS.items():
    if net in routes or len(pins) < 2:
        continue
    pads = [PADS[p] for p in pins]
    if len({row_of(b) for b in pads}) != 1:
        continue
    cand = None
    if len(pins) == 2 and abs(pads[0][1] - pads[1][1]) <= 2 * L:
        cand = m1_link(net, pads[0], pads[1])
    cand = cand or m1_trunk(net, pads)
    if cand:
        for l, bx in cand:
            add(l, bx, net)
        routes[net] = "met1 in the row"

# ---- clk_f also leaves at the right edge: a via1 near the edge with a met1
# stub to the edge, joined to clk_f's track like a pin
def edge_access(net):
    for ye in sorted(range(YBOT, YTOP - 2 * L + 1, L), key=lambda v: abs(v - YTOP + 648)):
        for xv in range(W - 4 * L, W - 16 * L, -L):
            vb = (xv, ye, xv + 2 * L, ye + 2 * L)
            stub = (xv, ye, W, ye + 2 * L)
            if clash("m1", stub, net) is None and clash("m2", vb, net) is None:
                return vb, stub
    raise SystemExit("no edge access for " + net)


EDGE = {}
vb, stub = edge_access("clk_f")
add("m1", stub, "clk_f")
EDGE["clk_f"] = vb
PIN_CLKF = (W - 2 * L, stub[1], W, stub[3])

# ---- the rest on met3 tracks: met2 columns from each access box to a track
TRACKS = range(0, YTOP - 2 * L - L + 1, L)


OFFSETS = [0, -3 * L, 3 * L, -4 * L, 4 * L, -6 * L, 6 * L, -8 * L, 8 * L]


def access(net, b, T, fixed=False):
    """Shapes joining the access box b to track T: via1 at b, or on a met1
    stub dx to the side when b's own column is blocked. Returns
    (shapes, via1 box, cost) or None."""
    for dx in ([0] if fixed else OFFSETS):
        v = (b[0] + dx, b[1], b[2] + dx, b[3])
        cand = [("m1", norm(min(b[0], v[0]), b[1], max(b[2], v[2]), b[3]))] if dx else []
        cand += [("m2", v), ("m2", col(v[0], (v[1] + v[3]) // 2, T + L))]
        if ok(cand + via2_shapes(v[0], T), net):
            return cand, v, abs((v[1] + v[3]) // 2 - T - L) + 4 * abs(dx)
    return None


def plan(net, boxes, fixed=()):
    best, why = None, None
    for T in TRACKS:
        cand, vias, cost = [], [], 0
        for b in boxes:
            a = access(net, b, T, fixed=b in fixed)
            if a is None:
                why = f"track {T * 0.005:.2f}: no access for {b}"
                break
            cand += a[0]
            vias.append(a[1])
            cost += a[2]
        else:
            xs = [v[0] for v in vias]
            # columns closer than 3L share one via2 (via2 areas need 0.12,
            # any net): bridge them with met2 at the track
            ux, keep, bridges = sorted(set(xs)), [], []
            for x in ux:
                if keep and x - keep[-1][-1] < 3 * L:
                    keep[-1].append(x)
                else:
                    keep.append([x])
            for grp in keep:
                bridges += via2_shapes(grp[0], T)
                if len(grp) > 1:
                    bridges.append(("m2", (grp[0], T - L, grp[-1] + 2 * L, T + 3 * L)))
            if not ok(bridges, net):
                why = f"track {T * 0.005:.2f}: via2 or bridge blocked"
                continue
            cand += bridges
            via2x = [g[0] for g in keep]
            if len(set(xs)) > 1:
                m3 = ("m3", (min(xs), T, max(xs) + 2 * L, T + 2 * L))
                if clash(*m3, net):
                    why = f"track {T * 0.005:.2f}: {clash(*m3, net)}"
                    continue
                cand.append(m3)
            # the net's own shapes must not crowd each other in odd ways;
            # different-net checks were done shape by shape above
            if best is None or cost < best[0]:
                best = (cost, T, cand, vias, via2x)
    return best, why


def route_tracks(order):
    """Route nets in this order; returns (routes, failed) and leaves their
    shapes in shapes/paint."""
    got, failed = {}, []
    for net in order:
        boxes = [PADS[p] for p in NETS[net]] + ([EDGE[net]] if net in EDGE else [])
        best, why = plan(net, boxes, fixed=[EDGE[net]] if net in EDGE else [])
        if best is None:
            failed.append(f"{net} ({why})")
            continue
        _, T, cand, vias, via2x = best
        seen = set()
        for l, b in cand:
            if (l, b) not in seen:
                seen.add((l, b))
                add(l, b, net)
        for v in vias:
            paint.append(("via1", v))
        for x in via2x:
            paint.append(("via2", (x, T, x + 2 * L, T + 2 * L)))
        moved = sum(1 for v, b in zip(vias, boxes) if v != b)
        got[net] = f"met3 track y {T * 0.005:.2f}" + (f", {moved} via1 moved" if moved else "")
    return got, failed


# Rip-up and retry: the clock first, then short nets (fewest track choices
# near their pins); nets that fail move to the front for the next attempt.
todo = [n for n in NETS if n not in routes]
todo.sort(key=lambda n: max(PADS[p][0] for p in NETS[n]) - min(PADS[p][0] for p in NETS[n]))
todo.remove("clk_bb")
todo.insert(0, "clk_bb")
base_shapes, base_paint = list(shapes), list(paint)
for attempt in range(30):
    shapes[:], paint[:] = list(base_shapes), list(base_paint)
    got, failed = route_tracks(todo)
    if not failed:
        break
    bad = [f.split(" ")[0] for f in failed]
    todo = bad + [n for n in todo if n not in bad]
else:
    for n, r in {**routes, **got}.items():
        print(f"  {n}: {r}")
    raise SystemExit("unrouted after 30 attempts:\n  " + "\n  ".join(failed))
routes.update(got)
print(f"routed in {attempt + 1} attempt(s)")

# Final check of all via areas against each other, any net: Magic's via1
# area is the 0.30 box (2L inset 0.03), needing 0.06 between areas (0.17 cut
# spacing); via2's is 2L inset 0.04, needing 0.12 (via2.2 - 2 * via2.4).
VIA = {"via1": (6, 12), "via2": (8, 24)}
for kind, (ins, sp) in VIA.items():
    areas = sorted({op[1] for op in paint if op[0] == kind})
    areas = [(b[0] + ins, b[1] + ins, b[2] - ins, b[3] - ins) for b in areas]
    for i, a in enumerate(areas):
        for b in areas[i + 1:]:
            if gap(a, b) < sp:
                raise SystemExit(f"{kind} areas too close: {a} {b}")

# ---------------------------------------------------------------- Tcl out
def um(v):
    return f"{v * 0.005:.3f}um"


def box(b):
    return "box values " + " ".join(um(v) for v in b)


def inset(b, d):
    return (b[0] + d, b[1] + d, b[2] - d, b[3] - d)


LAYER = {"m1": "metal1", "m2": "metal2", "m3": "metal3"}
tcl = ["# generated by scripts/mag_build_div_f.py; do not edit",
       f"if {{[file exists {CELL}.mag]}} {{ file delete {CELL}.mag }}",
       f"load {CELL}"]
nfill = 0
for t, name, x, y, flip in placed:
    tcl.append(box((x, y, x, y)))
    tcl.append(f"getcell {P}{t} {'v ' if flip else ''}child 0 0 parent {um(x)} {um(y)}")
    if not name:
        nfill += 1
        name = f"{t}_{nfill}"
    tcl.append(f"identify {name}")
tcl.append("tech unlock *")
for op in paint:
    if op[0] == "rect":
        tcl += [box(op[2]), f"paint {LAYER[op[1]]}"]
    elif op[0] == "mcon":                 # li + met1, viali inset L/2
        tcl += [box(op[1]), "paint locali", "paint metal1",
                box(inset(op[1], L // 2)), "paint viali"]
    elif op[0] == "via1":                 # met1 + met2, via1 inset 0.03
        tcl += [box(op[1]), "paint metal1", "paint metal2",
                box(inset(op[1], 6)), "paint via1"]
    elif op[0] == "via2":                 # met2 + met3, via2 area inset 0.04
        tcl += [box(op[1]), "paint metal2", "paint metal3",
                box(inset(op[1], 8)), "paint via2"]
tcl.append("tech revert")

# pins, in the schematic's port order: c[4] c[3] c[2] c[1] c[0] clk clk_f vdd gnd
def pin(name, layer, b, use="default"):
    return [box(b), f"efx::pin_place {name} {layer} 1 FreeSans 0.18 center {{}} default {use}"]


for k in (4, 3, 2, 1, 0):
    b = PADS[BOTTOM[f"c[{k}]"]]
    tcl += pin(f"c\\[{k}\\]", "m2", (b[0], YBOT, b[0] + 2 * L, YBOT + 2 * L))
tcl += pin("clk", "m1", PIN_CLK)
tcl += pin("clk_f", "m1", PIN_CLKF)
for net, use in (("vdd", "power"), ("gnd", "ground")):
    for r0, r1 in RAILS[net]:
        for x in (0, W - 2 * L):
            b = (x, r0 + L, x + 2 * L, r1 - L)
            tcl += [box(b), "paint metal1"] + pin(net, "m1", b, use)
tcl += [box((0, YBOT, W, YTOP)), "property FIXED_BBOX [box values]",
        f"save {CELL}", "quit -noprompt"]

with open(os.path.join(WORK, "build.tcl"), "w") as f:
    f.write("\n".join(tcl) + "\n")
for n in NETS:
    print(f"  {n:7s} {routes[n]}")
print(f"cell {W * 0.005:.2f} x {(YTOP - YBOT) * 0.005:.2f} um; running Magic")
r = subprocess.run(["magic", "-dnull", "-noconsole", os.path.join(WORK, "build.tcl")],
                   cwd=os.path.join(ROOT, "mag"), capture_output=True, text=True)
for line in (r.stdout + r.stderr).split("\n"):
    if "rror" in line or "efx:" in line and "efx: pin" not in line:
        print("  magic:", line)
print("wrote mag/" + CELL + ".mag")
if os.environ.get("KEEP"):
    print("kept " + WORK)
else:
    shutil.rmtree(WORK)
