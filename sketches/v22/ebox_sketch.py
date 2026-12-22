# v22: hose through the -X end wall, 27 mm total stack, 10 mm walls around the PSU. 2D sketches, not the design.
import re, sys, numpy as np, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle as R, Circle as C, Polygon as P
from shapely.geometry import Polygon, Point
sys.path.insert(0, "D:/Local_projects/VMC/sketches/v20")
from hose_bend import env

ROOT = "D:/Local_projects/VMC/"
OUT = ROOT + "sketches/v22/"
W, FL, CV, H, PZ = 2.4, 2.4, 2.4, 36.0, 5.0
STACK = 27.0                        # carrier underside to the top of the tallest part
HL, G1, G2, END = 25, 13, 8, 5      # hose clamp, wiring room, gap to ESP, end gap
IN_L, IN_W = HL + G1 + 93 + G2 + 80 + END, 78.0
OL, OW = IN_L + 2*W, IN_W + 2*W
X0, Y0 = 49.5, -133.85
X1, Y1 = X0 + OL, Y0 + OW
IX0, IX1, IY0, IY1 = X0 + W, X1 - W, Y0 + W, Y1 - W
YC = (Y0 + Y1)/2
XA = IX0 + HL + G1
YA = IY0 + 8
XR = IX1 - END
XH, XE = XR - 36, XR - 80
HY = IY1 - 9 - 2 - 11               # hose axis: beside the corner boss
HZ = FL + 2 + 11.5
LW = 2.0                            # PSU locating wall
BOSS = [(x, y) for x in (IX0+4, IX1-4) for y in (IY0+4, IY1-4)]
EDGE = [(122.41, 86.71), (198.52, 86.6), (198.52, 121.92), (173.32, 121.92), (171.56, 119.05),
        (148.84, 119.05), (146.84, 121.95), (122.35, 121.99)]
k = lambda kx, ky: (XH + (ky - 90), YC + (kx - 160.435))
YE = k(160.27, 90)[1]


def poly(ax, g, **kw):
    for p in (g.geoms if hasattr(g, "geoms") else [g]):
        ax.add_patch(P(np.array(p.exterior.coords), **kw))


def dim(ax, a, b, t, off=0, v=False, fs=8, col="k"):
    p, q = ((off, a), (off, b)) if v else ((a, off), (b, off))
    ax.annotate("", p, q, arrowprops=dict(arrowstyle="<->", lw=.8, color=col, shrinkA=0, shrinkB=0), zorder=19)
    ax.text((p[0]+q[0])/2, (p[1]+q[1])/2, t, ha="center", va="center", rotation=90 if v else 0, fontsize=fs,
            color=col, zorder=20, bbox=dict(fc="w", ec="none", pad=.5))


def fin(ax, x, y, t):
    ax.set_xlim(*x); ax.set_ylim(*y); ax.set_aspect("equal"); ax.axis("off"); ax.set_title(t, fontsize=11, loc="left")


def plan(ax, detail=True):
    f1, f2 = (8, 10) if detail else (6, 8)
    ax.add_patch(R((X0, Y0), OL, OW, fc="#555")); ax.add_patch(R((IX0, IY0), IN_L, IN_W, fc="#f3f3f3"))
    for b in BOSS:
        ax.add_patch(C(b, 4, fc="#999", ec="k", lw=.6, zorder=2))
    # hose
    ax.add_patch(R((X0-40, HY-11), 40+W+HL, 22, fc="#c9b3e6", ec="indigo", lw=1.2, alpha=.8, zorder=6))
    if detail:
        for d in np.arange(3, HL, 4.5):
            ax.plot([IX0+d]*2, [HY-12.5, HY+12.5], c="#7a4", lw=2.2, zorder=7)
        ax.text(X0-20, HY, "hose\nØ22", ha="center", va="center", fontsize=9, zorder=8)
    # PSU + locating walls
    cx0, cx1, cy0, cy1 = XA+14-.3, XA+93+.3, YA-.3, YA+51.3
    wk = dict(fc="#777", ec="k", lw=.4, zorder=4)
    for y in (cy0-LW, cy1):
        ax.add_patch(R((cx0+8, y), 55, LW, **wk))
    ax.add_patch(R((cx1, cy0+8), LW, 35.6, **wk))
    ax.add_patch(R((cx0-LW, cy0), LW, 8, **wk))
    ax.add_patch(R((XA+14, YA), 79, 51, fc="#f2b8a0", ec="darkred", lw=1.3, zorder=3))
    ax.add_patch(R((XA, YA+10), 14, 41, fc="#d99", ec="darkred", lw=1, zorder=3))
    for i, t in enumerate(("L", "N", "PE", "Vout", "Vout")):
        ax.text(XA+7, YA+46-i*8, t, ha="center", va="center", fontsize=7 if detail else 5, zorder=10)
    ax.text(XA+52, YA+25, "TXL 025-05S", ha="center", fontsize=f2, zorder=5)
    if detail:
        for x in (XA+22, XA+85):
            for y in (YA+5, YA+46):
                ax.add_patch(C((x, y), 3, fc="none", ec="purple", lw=1.4, ls="--", zorder=8))
    # carrier + ESP
    ax.add_patch(P([k(*p) for p in EDGE], fc="#8fc98f", ec="darkgreen", lw=1.3, zorder=3))
    ax.add_patch(R((XE, YE-22.5), 80, 45, fc="#7aa6e8", ec="navy", lw=1.3, alpha=.45, zorder=4))
    for kx in (143, 175):
        ax.add_patch(R(k(kx-1.27, 94.63), 25.4, 5.08, fc="none", ec="k", lw=.9, zorder=5))
    for kx, n in ((130.35, "servos"), (185.23, "sensors")):
        a = k(kx-1.27, 94)
        ax.add_patch(R(a, 27, 7.62, fc="#ffd27f", ec="k", lw=.7, zorder=5))
        ax.text(a[0]+13.5, a[1]+3.8, "7 "+n, ha="center", va="center", fontsize=f1, zorder=6)
        for i in range(7):
            ax.add_patch(R((XH - 8 + i*6, IY1 if n == "sensors" else Y0), 4.4, W, fc="yellow", ec="k", lw=.4, zorder=8))
    for p in (k(130, 90), k(190, 90)) + tuple((x, YE+d) for x in (XR-3, XR-77) for d in (-19.5, 19.5)):
        ax.add_patch(C(p, 1.5, fc="w", ec="r", lw=1.2, zorder=7))
    for kx in (124.9, 196):
        ax.add_patch(C(k(kx, 120.6), 1.2, fc="gray", ec="k", lw=.6, zorder=7))
    ax.add_patch(R((XH-6.5, YE+23), 1.8, IY1-YE-23, fc="k", zorder=8))
    ax.text(XE+20, YE, "mains +\nrelay end", ha="center", va="center", fontsize=f1, color="navy", zorder=8)
    ax.text(XR-15, YE, "antenna\nend", ha="center", va="center", fontsize=f1, color="navy", zorder=8)
    for y in (Y0, IY1):
        for i in range(8):
            ax.add_patch(R((XA+27+i*7, y), 2, W, fc="cyan", ec="k", lw=.3, zorder=8))
    ax.add_patch(R((X0, IY0+17), W, 6, fc="orange", ec="k", lw=.6, zorder=8))
    if detail:
        ax.plot([XA+7, XA+7, XE+12, XE+12], [YA+49, IY1-8, IY1-8, YE+15], c="r", lw=1.5, zorder=9)
        ax.text(XA+55, IY1-5, "mains to relay board", color="r", fontsize=8, ha="center")
        ax.plot([XA, XA-3, XA-3, XH, XH], [YA+14, YA+14, IY0+2.5, IY0+2.5, IY0+8], c="b", lw=1.5, zorder=9)
        ax.text(XA+110, IY0+5, "5 V to carrier", color="b", fontsize=8, ha="center", zorder=10)
        ax.text(IX0+20, IY0+25, "splices + motor\ncable tie anchor", ha="center", fontsize=8, color="dimgray")
        ax.text(X0-2, IY0+20, "Ø6 motor\ncable", ha="right", va="center", fontsize=8, color="darkorange")


# ---- sheet 1
src = open(ROOT + "scad/vmc2_outline.scad").read()
LID = Polygon(eval(re.search(r"vmc2_wall_outer\s*=\s*(\[.*?\]);", src, re.S).group(1)))
fig, ax = plt.subplots(figsize=(11.5, 11))
poly(ax, LID, fc="#dcdcdc", ec="k")
for cx in (105, 230):
    poly(ax, env(cx, 220.9, 242.9), fc="#b6e3b6", ec="g"); ax.text(cx, 5, "top port", ha="center")
ax.add_patch(R((172, -178), 113, 39, fc="r", alpha=.3)); ax.text(228, -160, "VMC exhaust (-Y side, low)", ha="center", fontsize=9)
plan(ax, False)
dim(ax, X1, 288.25, f"{288.25-X1:.0f}", -100); dim(ax, Y1, -38.7, f"{-38.7-Y1:.1f}", 115, v=True)
ax.text(168, 108, "+Y (lobe side)", ha="center"); ax.text(300, -20, "+X", ha="center"); ax.text(25, -20, "-X", ha="center")
fin(ax, (0, 310), (-185, 130), "v22-1  Ebox on the lid, from above")
fig.savefig(OUT + "v22_1_on_lid.png", dpi=105, bbox_inches="tight"); plt.close(fig)

# ---- sheet 2
fig, axs = plt.subplots(2, 1, figsize=(17, 13), gridspec_kw=dict(height_ratios=[1.8, 1]))
ax = axs[0]; plan(ax)
dim(ax, X0, X1, f"outer {OL:.1f}  (inside {IN_L:.0f})", Y0-20)
for a, b, t in ((IX0, IX0+HL, HL), (IX0+HL, XA, G1), (XA, XA+14, 14), (XA+14, XA+93, 79), (XA+93, XE, G2), (XE, XR, 80), (XR, IX1, END)):
    dim(ax, a, b, str(t), Y0-9)
dim(ax, Y0, Y1, f"outer {OW:.1f}  (inside 78)", X1+12, v=True)
dim(ax, IY0, YA, "8", XA+75, v=True, fs=7); dim(ax, YA, YA+51, "51", XA+75, v=True); dim(ax, YA+51, IY1, f"{IY1-YA-51:.0f}", XA+75, v=True)
dim(ax, HY-11, IY1, f"{IY1-HY+11:.0f}", IX0+HL+4, v=True, fs=7)
dim(ax, XH-41, XH, "41", Y1+7, col="r"); dim(ax, XH, XR-3, "33", Y1+7, col="r")
ax.text(X0, Y1+15, "red circles = holes / posts;  dark grey = PSU walls, 10 high;  purple dashed = cover pads;  yellow = notches 7 + 7;  cyan = side vents;  black = mains / low-voltage rib", fontsize=9)
fin(ax, (X0-44, X1+20), (Y0-28, Y1+22), "v22-2  Plan")
ax = axs[1]
ax.add_patch(R((X0, 0), OL, FL, fc="#555")); ax.add_patch(R((X0, FL+H), OL, CV, fc="#888"))
for x in (X0, X1-W):
    ax.add_patch(R((x, 0), W, FL+H, fc="#555"))
z = FL + PZ; z2 = z + 7.6
ax.add_patch(R((XH-2.5, FL), 5, PZ, fc="orange", ec="k", lw=.6)); ax.add_patch(R((XE+.5, FL), 5, z2-FL, fc="orange", ec="k", lw=.6))
ax.add_patch(R((XH+29.3, FL), 2.4, PZ, fc="gray", ec="k", lw=.6)); ax.add_patch(R((XH+32.35, FL), XR-.5-XH-32.35, z2-FL, fc="orange", ec="k", lw=.6))
ax.add_patch(R((XH-3.4, z), 35.4, 1.6, fc="#8fc98f", ec="darkgreen")); ax.add_patch(R((XE, z2), 80, 1.6, fc="#7aa6e8", ec="navy"))
ax.add_patch(R((XE, z2+1.6), 80, STACK-9.2, fc="#7aa6e8", ec="navy", alpha=.15, ls="--")); ax.text(XE+30, z2+9, "ESP32 components", ha="center")
ax.add_patch(R((XA+14, FL), 79, 28.5, fc="#f2b8a0", ec="darkred")); ax.add_patch(R((XA, FL+6), 14, 14.5, fc="#d99", ec="darkred"))
ax.text(XA+52, FL+19, "TXL 025-05S", ha="center")
ax.add_patch(R((XA+93.3, FL), LW, 10, fc="#777", ec="k")); ax.add_patch(R((XA+13.7-LW, FL), LW, 10, fc="#777", ec="k"))
ax.add_patch(R((XA+21.7, FL), 55, 10, fc="#777", ec="k", alpha=.5))
for x in (XA+22, XA+85):
    ax.add_patch(R((x-3, FL+28.8), 6, H-28.8, fc="none", ec="purple", lw=1.4, ls="--"))
for i in range(8):
    ax.add_patch(R((XA+27+i*7, FL+12), 2, 5, fc="none", ec="c", lw=1.2)); ax.add_patch(R((XA+27+i*7, FL+30), 2, 4.5, fc="none", ec="c", lw=1.2))
ax.add_patch(R((X0-40, HZ-11), 40+W+HL, 22, fc="#c9b3e6", ec="indigo", alpha=.8))
for d in np.arange(3, HL, 4.5):
    ax.add_patch(R((IX0+d-.6, FL), 1.2, HZ-FL, fc="#7a4")); ax.add_patch(R((IX0+d-.6, HZ), 1.2, FL+H-HZ, fc="none", ec="#7a4", lw=1))
ax.text(X0-20, HZ, "hose Ø22", ha="center", va="center", fontsize=9)
dim(ax, FL, FL+H, f"inside {H:.0f}", X1+5, v=True); dim(ax, 0, FL+H+CV, f"outer {FL+H+CV:.1f}", X1+13, v=True)
dim(ax, z, z+STACK, "27 stack", XE+60, v=True); dim(ax, z+STACK, FL+H, f"{FL+H-z-STACK:.0f}", XE+70, v=True, fs=7)
dim(ax, FL+28.5, FL+H, f"{H-28.5:.1f}", XA+50, v=True); dim(ax, FL, FL+10, "10", XA+60, v=True, fs=7)
fin(ax, (X0-44, X1+20), (-5, 48), "v22-3  Side section, seen from -Y (solid green = clamp ribs on the tray, outlined = on the cover)")
fig.tight_layout(); fig.savefig(OUT + "v22_2_plan_section.png", dpi=100)
print("outer", OL, OW, FL+H+CV, "x", X0, X1, "| inside lid", LID.contains(Polygon([(X0, Y0), (X1, Y0), (X1, Y1), (X0, Y1)])),
      "bosses to lid edge", [round(LID.exterior.distance(Point(b)), 1) for b in BOSS], "hose y", HY-11, HY+11, "z", HZ-11, HZ+11)
