# v21: ebox concept, order reversed: hose (-X) | TXL 025-05S | ESP32 on carrier (+X). 2D sketches, not the design.
import re, sys, numpy as np, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle as R, Circle as C, Polygon as P
from shapely.geometry import Polygon, LineString, Point
sys.path.insert(0, "D:/Local_projects/VMC/sketches/v20")
from hose_bend import env

ROOT = "D:/Local_projects/VMC/"
OUT = ROOT + "sketches/v21/"
W, FL, CV, H, PZ = 2.4, 2.4, 2.4, 43.0, 5.0
CH, G1, G2, END = 28, 5, 8, 5
EL, EW = 80, 45
IN_L, IN_W = CH + G1 + 93 + G2 + EL + END, 78.0
OL, OW = IN_L + 2*W, IN_W + 2*W
X0, Y0 = 49.5, -133.85
X1, Y1 = X0 + OL, Y0 + OW
IX0, IX1, IY0, IY1 = X0 + W, X1 - W, Y0 + W, Y1 - W
YC = (Y0 + Y1)/2
XA = IX0 + CH + G1                  # PSU terminal end
YA = IY0 + 6                        # PSU 6 off the -Y wall
XR = IX1 - END                      # antenna end of the ESP board
XH = XR - 3 - 33                    # carrier holes
XE = XR - EL
A = np.radians(20)                  # hose entry angle
HL = 25.0                           # hose length held inside
DV = np.array([-np.sin(A), np.cos(A)])           # hose axis, outwards
NV = np.array([np.cos(A), np.sin(A)])
HC = np.array([IX0 + 11/np.cos(A) + W*np.tan(A) + .3, IY1])   # hose axis at the inner +Y face; touches the corner inside
BOSS = [(IX0+4, IY0+4), (IX1-4, IY0+4), (IX1-4, IY1-4), (XA+10, IY1-4)]
EDGE = [(122.41, 86.71), (198.52, 86.6), (198.52, 121.92), (173.32, 121.92), (171.56, 119.05),
        (148.84, 119.05), (146.84, 121.95), (122.35, 121.99)]
k = lambda kx, ky: (XH + (ky - 90), YC + (kx - 160.435))
YE = k(160.27, 90)[1]
ENV = env(105, 220.9, 242.9)


def hose_path(rb=66):
    """smallest bend (after the 20 deg entry) that keeps 4 mm to the port; returns (heading, line, gap)"""
    s = HC + DV*3.5
    for a1 in range(20, 91, 5):
        th = np.radians(np.linspace(20, a1, 30))
        q = [tuple(s + [-rb*(np.cos(th[0]) - np.cos(t)), rb*(np.sin(t) - np.sin(th[0]))]) for t in th]
        q.append((q[-1][0] - 70*np.sin(th[-1]), q[-1][1] + 70*np.cos(th[-1])))
        ls = LineString([tuple(HC - DV*HL)] + q)
        if ls.distance(ENV) - 11 >= 4:
            return a1, ls, ls.distance(ENV) - 11
    raise SystemExit("hose does not clear")


A1, HP, HGAP = hose_path()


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
    poly(ax, HP.buffer(11, cap_style=2), fc="#c9b3e6", ec="indigo", lw=1.2, alpha=.8, zorder=6)
    if detail:
        for d in np.arange(2, HL, 4.5):
            e, f = HC - DV*d + NV*12.2, HC - DV*d - NV*12.2
            ax.plot([e[0], max(f[0], IX0)], [e[1], f[1]], c="#7a4", lw=2.2, zorder=7)
    ax.add_patch(R((XA+14, YA), 79, 51, fc="#f2b8a0", ec="darkred", lw=1.3, zorder=3))
    ax.add_patch(R((XA, YA+6), 14, 40, fc="#d99", ec="darkred", lw=1, zorder=3))
    for i, t in enumerate(("L", "N", "PE", "Vout", "Vout")):
        ax.text(XA+7, YA+42-i*8, t, ha="center", va="center", fontsize=7 if detail else 5, zorder=10)
    ax.text(XA+55, YA+37, "TXL 025-05S", ha="center", fontsize=f2, zorder=4)
    for d in (11, 66):
        ax.add_patch(C((XA+93-d, YA+25.5), 1.6, fc="w", ec="r", lw=1.2, zorder=7))
    ax.add_patch(P([k(*p) for p in EDGE], fc="#8fc98f", ec="darkgreen", lw=1.3, zorder=3))
    ax.add_patch(R((XE, YE-EW/2), EL, EW, fc="#7aa6e8", ec="navy", lw=1.3, alpha=.45, zorder=4))
    for kx in (143, 175):
        ax.add_patch(R(k(kx-1.27, 94.63), 25.4, 5.08, fc="none", ec="k", lw=.9, zorder=5))
    for kx, n in ((130.35, "servos"), (185.23, "sensors")):
        a = k(kx-1.27, 94)
        ax.add_patch(R(a, 27, 7.62, fc="#ffd27f", ec="k", lw=.7, zorder=5))
        ax.text(a[0]+13.5, a[1]+3.8, "7 "+n, ha="center", va="center", fontsize=f1, zorder=6)
        for i in range(7):                                   # cable notches 4.4 wide, pitch 6
            ax.add_patch(R((XH - 8 + i*6, IY1 if n == "sensors" else Y0), 4.4, W, fc="yellow", ec="k", lw=.4, zorder=8))
    for kx in (130, 190):
        ax.add_patch(C(k(kx, 90), 1.5, fc="w", ec="r", lw=1.2, zorder=7))
    for kx in (124.9, 196):
        ax.add_patch(C(k(kx, 120.6), 1.2, fc="gray", ec="k", lw=.6, zorder=7))
    for x in (XR-3, XR-77):
        for dy in (-19.5, 19.5):
            ax.add_patch(C((x, YE+dy), 1.5, fc="w", ec="r", lw=1.2, zorder=7))
    ax.add_patch(R((XH-6.5, YE+EW/2+.5), 1.8, IY1-YE-EW/2-.5, fc="k", zorder=8))
    ax.text(XE+20, YE, "mains +\nrelay end", ha="center", va="center", fontsize=f1, color="navy", zorder=8)
    ax.text(XR-15, YE, "antenna\nend", ha="center", va="center", fontsize=f1, color="navy", zorder=8)
    for y in (Y0, IY1):
        for i in range(8):
            ax.add_patch(R((XA+27+i*7, y), 2, W, fc="cyan", ec="k", lw=.3, zorder=8))
    ax.add_patch(R((X0, IY0+20), W, 6, fc="orange", ec="k", lw=.6, zorder=8))
    if detail:
        ax.plot([XA+7, XA+7, XE+12, XE+12], [YA+46, IY1-11, IY1-11, YE+15], c="r", lw=1.5, zorder=9)
        ax.text(XA+55, IY1-7, "mains to relay board", color="r", fontsize=8, ha="center")
        ax.plot([XA, XA-3, XA-3, XH, XH], [YA+12, YA+12, IY0+3, IY0+3, IY0+8], c="b", lw=1.5, zorder=9)
        ax.text(XA+40, IY0+4.2, "5 V to carrier", color="b", fontsize=8, ha="center", va="center", zorder=10,
                bbox=dict(fc="w", ec="none", pad=.4))
        ax.text(IX0+13, IY0+31, "splices\n(Wago)", ha="center", fontsize=8, color="dimgray")
        ax.text(X0-2, IY0+23, "Ø6 motor\ncable", ha="right", va="center", fontsize=8, color="darkorange")


# ---- sheet 1
src = open(ROOT + "scad/vmc2_outline.scad").read()
LID = Polygon(eval(re.search(r"vmc2_wall_outer\s*=\s*(\[.*?\]);", src, re.S).group(1)))
fig, ax = plt.subplots(figsize=(11.5, 11))
poly(ax, LID, fc="#dcdcdc", ec="k")
for cx in (105, 230):
    poly(ax, ENV if cx == 105 else env(230, 220.9, 242.9), fc="#b6e3b6", ec="g")
    ax.text(cx, 5, "top port", ha="center")
ax.add_patch(R((172, -178), 113, 39, fc="r", alpha=.3))
ax.text(228, -160, "VMC exhaust (-Y side, low)", ha="center", fontsize=9)
plan(ax, False)
th = np.radians(np.linspace(0, 90, 40)); xc = X0 + W + .3 + 11     # straight-entry alternative
alt = LineString([(xc, IY1)] + [(xc - 36*(1-np.cos(t)), Y1 + 36*np.sin(t)) for t in th] + [(-15, Y1+36)])
poly(ax, alt.buffer(11, cap_style=2), fc="none", ec="crimson", ls="--", lw=1.2, zorder=12)
ax.text(-28, -50, "dashed: straight entry,\nneeds R 36", color="crimson", fontsize=9)
ax.text(-28, 60, f"purple: 20° entry, then R 66 (3 x OD)\nto {A1}° heading; {HGAP:.0f} mm to the port", color="indigo", fontsize=9, zorder=20)
dim(ax, X1, 288.25, f"{288.25-X1:.0f}", -100)
dim(ax, Y1, -38.7, f"{-38.7-Y1:.1f}", 110, v=True)
ax.text(168, 108, "+Y (lobe side)", ha="center"); ax.text(300, -20, "+X", ha="center")
fin(ax, (-30, 310), (-185, 130), "v21-1  Ebox on the lid, from above: no overhang")
fig.savefig(OUT + "v21_1_on_lid.png", dpi=105, bbox_inches="tight"); plt.close(fig)

# ---- sheet 2
fig, axs = plt.subplots(2, 1, figsize=(16, 13.5), gridspec_kw=dict(height_ratios=[1.75, 1]))
ax = axs[0]; plan(ax)
dim(ax, X0, X1, f"outer {OL:.1f}  (inside {IN_L:.0f})", Y0-20)
for a, b, t in ((IX0, XA-G1, CH), (XA-G1, XA, G1), (XA, XA+14, 14), (XA+14, XA+93, 79), (XA+93, XE, G2), (XE, XR, 80), (XR, IX1, END)):
    dim(ax, a, b, str(t), Y0-9)
dim(ax, Y0, Y1, f"outer {OW:.1f}  (inside 78)", X1+12, v=True)
dim(ax, XH-41, XH, "41", Y1+9, col="r"); dim(ax, XH, XR-3, "33", Y1+9, col="r")
dim(ax, IY0, YA, "6", XA+88, v=True, fs=7); dim(ax, YA, YA+51, "51", XA+88, v=True); dim(ax, YA+51, IY1, f"{IY1-YA-51:.0f}", XA+88, v=True)
dim(ax, XA+27, XA+82, "55 (2 x M3)", YA+18, col="r")
ax.text(X0+45, Y1+22, "red circles = holes / posts;  yellow = notches 7 + 7;  cyan = side vents;  black bar = mains / low-voltage rib;  green lines = clamp ribs", fontsize=9)
fin(ax, (X0-32, X1+20), (Y0-28, Y1+45), "v21-2  Plan")
ax = axs[1]
ax.add_patch(R((X0, 0), OL, FL, fc="#555")); ax.add_patch(R((X0, FL+H), OL, CV, fc="#888"))
for x in (X0, X1-W):
    ax.add_patch(R((x, 0), W, FL+H, fc="#555"))
z = FL + PZ; z2 = z + 7.6
ax.add_patch(R((XH-2.5, FL), 5, PZ, fc="orange", ec="k", lw=.6)); ax.add_patch(R((XE+.5, FL), 5, z2-FL, fc="orange", ec="k", lw=.6))
ax.add_patch(R((XH+29.3, FL), 2.4, PZ, fc="gray", ec="k", lw=.6)); ax.add_patch(R((XH+32.35, FL), XR-.5-XH-32.35, z2-FL, fc="orange", ec="k", lw=.6))
ax.add_patch(R((XH-3.4, z), 35.4, 1.6, fc="#8fc98f", ec="darkgreen")); ax.add_patch(R((XE, z2), 80, 1.6, fc="#7aa6e8", ec="navy"))
ax.add_patch(R((XE, z2+1.6), 80, 27, fc="#7aa6e8", ec="navy", alpha=.15, ls="--"))
ax.text(XE+40, z2+14, "ESP32 components, 27 high", ha="center")
ax.add_patch(R((XA+14, FL), 79, 28.5, fc="#f2b8a0", ec="darkred")); ax.add_patch(R((XA, FL+8), 14, 14, fc="#d99", ec="darkred"))
ax.text(XA+55, FL+18, "TXL 025-05S", ha="center")
for i in range(8):
    ax.add_patch(R((XA+27+i*7, FL+4), 2, 10, fc="none", ec="c", lw=1.3)); ax.add_patch(R((XA+27+i*7, FL+31), 2, 7, fc="none", ec="c", lw=1.3))
ax.add_patch(C((HC[0], FL+13.5), 11, fc="#c9b3e6", ec="indigo")); ax.text(HC[0], FL+14.5, "hose Ø22", ha="center", fontsize=8)
ax.plot([HC[0]-12, HC[0]+14], [FL+13.5]*2, c="k", ls="--", lw=.9)
ax.text(HC[0]+3, FL+30, "upper half clamp\non the cover", ha="center", fontsize=8)
for x in (XA+27, XA+82):
    ax.add_patch(R((x-1.5, 0), 3, FL+2.4, fc="r"))
dim(ax, FL, FL+H, f"inside {H:.0f}", X1+5, v=True); dim(ax, 0, FL+H+CV, f"outer {FL+H+CV:.1f}", X1+13, v=True)
dim(ax, z2+28.6, FL+H, f"{FL+H-z2-28.6:.1f}", XE+12, v=True, fs=7); dim(ax, FL+28.5, FL+H, f"{H-28.5:.1f}", XA+12, v=True)
dim(ax, FL, z, "5", XH+9, v=True, fs=7); dim(ax, z+1.6, z2, "6", XH+16, v=True, fs=7)
fin(ax, (X0-32, X1+20), (-6, 58), "v21-3  Side section, seen from -Y (red = 2 x M3 from below into the PSU)")
fig.tight_layout(); fig.savefig(OUT + "v21_2_plan_section.png", dpi=100)

hp = HP.buffer(11, cap_style=2)
psu = Polygon([(XA, YA), (XA+93, YA), (XA+93, YA+51), (XA, YA+51)])
inside = Polygon([(0, IY0), (0, IY1), (400, IY1), (400, IY0)])
print("outer", OL, OW, FL+H+CV, "x", X0, X1, "y", Y0, Y1)
print("hose end angle", A1, "port gap", round(HGAP, 1), "to PSU", round(hp.distance(psu), 1), "to end wall", round(hp.intersection(inside).bounds[0]-IX0, 2),
      "to boss 4", round(hp.distance(Point(BOSS[3]))-4, 1))
print("inside lid", LID.contains(Polygon([(X0, Y0), (X1, Y0), (X1, Y1), (X0, Y1)])), "boss to lid edge", [round(LID.exterior.distance(Point(b)), 1) for b in BOSS])
