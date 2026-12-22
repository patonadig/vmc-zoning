# v23: cable slots moved next to PSU / ESP32 with slack bays; PSU orientation A / B; 1:1 drilling template for the lid.
import re, sys, numpy as np, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle as R, Circle as C, Polygon as P
from shapely.geometry import Polygon, Point, box
sys.path.insert(0, "D:/Local_projects/VMC/sketches/v20")
from hose_bend import env

ROOT = "D:/Local_projects/VMC/"
OUT = ROOT + "sketches/v23/"
W, FL, CV, H = 2.4, 2.4, 2.4, 36.0
IN_L, IN_W, END, HL = 224.0, 78.0, 6.5, 25
OL, OW = IN_L + 2*W, IN_W + 2*W
LX0, LX1, LYN = 46.268, 288.246, -138.852       # lid edges
X0 = (LX0 + LX1)/2 - OL/2                        # centred on the lid
Y0 = -133.85
X1, Y1 = X0 + OL, Y0 + OW
IX0, IX1, IY0, IY1 = X0 + W, X1 - W, Y0 + W, Y1 - W
YC = (Y0 + Y1)/2
YA = IY0 + 8
XR = IX1 - END
XH, XE = XR - 36, XR - 80
HY = IY1 - 22
BOSS = [(x, y) for x in (IX0+5.5, IX1-5.5) for y in (IY0+4, IY1-4)]
OLD = [(168+i*66, -95.45+j*32) for i in (-1, 1) for j in (-1, 1)]
EDGE = [(122.41, 86.71), (198.52, 86.6), (198.52, 121.92), (173.32, 121.92), (171.56, 119.05),
        (148.84, 119.05), (146.84, 121.95), (122.35, 121.99)]
k = lambda kx, ky: (XH + (ky - 90), YC + (kx - 160.435))
YE = k(160.27, 90)[1]
FY1, FY0 = YE + 22.5 + 1, YE - 22.5 - 1          # fences beside the ESP board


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


def plan(ax, var):
    """var A: PSU terminals towards the hose; B: towards the ESP32"""
    g1 = 11.5 if var == "A" else 2.5
    xa = IX0 + HL + g1                                  # PSU start (incl. terminals)
    xc = xa + 14 if var == "A" else xa                  # case start
    xt = xa if var == "A" else xa + 79                  # terminal block start
    gap = XE - xa - 93
    ax.add_patch(R((X0, Y0), OL, OW, fc="#555")); ax.add_patch(R((IX0, IY0), IN_L, IN_W, fc="#f3f3f3"))
    for b in BOSS:
        ax.add_patch(C(b, 4, fc="#999", ec="k", lw=.6, zorder=2))
    ax.add_patch(R((X0-35, HY-11), 35+W+HL, 22, fc="#c9b3e6", ec="indigo", alpha=.8, zorder=6))
    ax.text(X0-18, HY, "hose Ø22", ha="center", va="center", fontsize=8)
    for d in np.arange(3, HL, 4.5):
        ax.plot([IX0+d]*2, [HY-12.5, HY+12.5], c="#7a4", lw=2, zorder=7)
    ax.add_patch(R((X0, IY0+17), W, 6, fc="orange", ec="k", lw=.6, zorder=8))
    # slack bays
    ax.add_patch(R((xc, YA+51+2.3), XH-5-xc, IY1-YA-53.3, fc="#fff3b0", ec="goldenrod", ls="--", zorder=1))
    ax.add_patch(R((XE, IY0), XH-5-XE, FY0-2-IY0, fc="#fff3b0", ec="goldenrod", ls="--", zorder=1))
    ax.text(xc+30, IY1-10, "slack bay", ha="center", fontsize=9, color="#8a6d00")
    ax.text(XE+18, IY0+6, "slack bay", ha="center", fontsize=8, color="#8a6d00")
    # PSU
    wk = dict(fc="#777", ec="k", lw=.4, zorder=4)
    for y in (YA-2.3, YA+51.3):
        ax.add_patch(R((xc+8, y), 55, 2, **wk))
    far = xc+79.3 if var == "A" else xc-2.3
    ax.add_patch(R((far, YA+8), 2, 35, **wk))
    ax.add_patch(R((xc, YA), 79, 51, fc="#f2b8a0", ec="darkred", lw=1.2, zorder=3))
    ty = YA+10 if var == "A" else YA
    ax.add_patch(R((xt, ty), 14, 41, fc="#d99", ec="darkred", zorder=3))
    for i, t in enumerate(("L", "N", "PE", "Vo", "Vo")):
        ax.text(xt+7, ty+36-i*8 if var == "A" else ty+5+i*8, t, ha="center", va="center", fontsize=7, zorder=10)
    ax.text(xc+40, YA+25, "TXL 025-05S", ha="center", fontsize=9, zorder=5)
    # boards
    ax.add_patch(P([k(*p) for p in EDGE], fc="#8fc98f", ec="darkgreen", lw=1.2, zorder=3))
    ax.add_patch(R((XE, YE-22.5), 80, 45, fc="#7aa6e8", ec="navy", lw=1.2, alpha=.45, zorder=4))
    for kx, n in ((130.35, "servos"), (185.23, "sensors")):
        a = k(kx-1.27, 94)
        ax.add_patch(R(a, 27, 7.62, fc="#ffd27f", ec="k", lw=.7, zorder=5))
        ax.text(a[0]+13.5, a[1]+3.8, "7 "+n, ha="center", va="center", fontsize=7, zorder=6)
    for p in (k(130, 90), k(190, 90)) + tuple((x, YE+d) for x in (XR-3, XR-77) for d in (-19.5, 19.5)):
        ax.add_patch(C(p, 1.5, fc="w", ec="r", lw=1.2, zorder=7))
    ax.text(XE+18, YE, "mains +\nrelay end", ha="center", va="center", fontsize=8, color="navy", zorder=8)
    # fences = mains pocket
    for y in (FY1, FY0-2):
        ax.add_patch(R((XE-2, y), XH-5-XE+2, 2, fc="k", zorder=8))
    ax.add_patch(R((XE-2, IY0), 2, FY0-IY0, fc="k", zorder=8))
    # slots: 10 on +Y, 4 on -Y
    s10 = XE + 34 - 9*7
    for i in range(10):
        ax.add_patch(R((s10+i*7-2.2, IY1), 4.4, W, fc="yellow", ec="k", lw=.4, zorder=9))
    for i in range(4):
        ax.add_patch(R((XE+9+i*7-2.2, Y0), 4.4, W, fc="yellow", ec="k", lw=.4, zorder=9))
    for i in range(8):
        for y in (Y0, IY1):
            ax.add_patch(R((xc+10+i*7, y), 2, W/2, fc="cyan", ec="k", lw=.3, zorder=10))
    # wires
    if var == "A":
        ax.plot([IX0+HL, xt, xt+7], [HY, HY, ty+36], c="r", lw=1.5, zorder=11)
        ax.plot([IX0+26, IX0+26, XE-4, XE-4, XE+6], [HY-14, IY0+4, IY0+4, YE, YE], c="r", lw=1.5, zorder=11)
        ax.plot([xt, xt-2.5, xt-2.5, XE-6, XE-6], [ty+5, ty+5, IY0+6.5, IY0+6.5, FY1-4], c="b", lw=1.5, zorder=11)
        ax.plot([XE-6, XE-6, XH, XH], [FY1-4, FY1+5, FY1+5, FY1-1], c="b", lw=1.5, zorder=11)
    else:
        ax.plot([IX0+22, IX0+22, XE-6, XE-6, XE+6], [HY-14, IY0+4, IY0+4, YE-8, YE-8], c="r", lw=1.5, zorder=11)
        ax.plot([XE-6, xt+10], [ty+5, ty+5], c="r", lw=1.5, zorder=11)
        ax.plot([xt+10, XE-5, XE-5, XH, XH], [ty+37, ty+37, FY1+5, FY1+5, FY1-1], c="b", lw=1.5, zorder=11)
    ax.text(IX0+14, IY0+15, "splices", ha="center", fontsize=8, color="dimgray")
    for a, b in ((IX0, IX0+HL), (IX0+HL, xa), (xa, xa+93), (xa+93, XE), (XE, XR), (XR, IX1)):
        dim(ax, a, b, f"{b-a:g}" if abs(b-a-round(b-a, 1)) > 1e-6 else f"{round(b-a, 1):g}", Y0-7)
    dim(ax, X0, X1, f"outer {OL:.1f}", Y0-15)
    dim(ax, YA+53.3, IY1, f"{IY1-YA-53.3:.1f}", xc+60, v=True, fs=7)
    return gap


fig, axs = plt.subplots(2, 1, figsize=(16, 15.5))
ga = plan(axs[0], "A"); fin(axs[0], (X0-40, X1+5), (Y0-20, Y1+4), "v23-1  A: PSU terminals towards the hose (as agreed in v22). Red = mains, blue = 5 V, black = fences")
gb = plan(axs[1], "B"); fin(axs[1], (X0-40, X1+5), (Y0-20, Y1+4), "v23-2  B: PSU turned round, terminals towards the ESP32 (suggested)")
fig.tight_layout(); fig.savefig(OUT + "v23_1_slots_A_B.png", dpi=95); plt.close(fig)

# ---- drilling template, A4 landscape, 1:1
src = open(ROOT + "scad/vmc2_outline.scad").read()
LID = Polygon(eval(re.search(r"vmc2_wall_outer\s*=\s*(\[.*?\]);", src, re.S).group(1)))
fig = plt.figure(figsize=(297/25.4, 210/25.4))
ax = fig.add_axes([0, 0, 1, 1]); ax.axis("off")
cx, cy = (LX0+LX1)/2, -78
ax.set_xlim(cx-148.5, cx+148.5); ax.set_ylim(cy-105, cy+105)
part = LID.intersection(box(0, -200, 400, -20))
xy = np.array(LID.exterior.coords)
m = np.where(xy[:, 1] <= -19, 1, np.nan)
ax.plot(xy[:, 0]*m, xy[:, 1]*m, "k", lw=.6)
ax.add_patch(R((X0, Y0), OL, OW, fc="none", ec="b", lw=.5, ls="--"))
for n, b in enumerate(BOSS, 1):
    ax.add_patch(C(b, 1.7, fc="none", ec="r", lw=.6))
    ax.plot([b[0]-7, b[0]+7], [b[1]]*2, "r", lw=.35); ax.plot([b[0]]*2, [b[1]-7, b[1]+7], "r", lw=.35)
    ax.text(b[0]+(9 if b[0] < cx else -9), b[1]+3, f"{n}  drill Ø3.4", fontsize=8, color="r", ha="left" if b[0] < cx else "right")
for b in OLD:
    ax.add_patch(C(b, 1.7, fc="none", ec="gray", lw=.5, ls=":"))
    ax.text(b[0], b[1]+3, "old hole", fontsize=6, color="gray", ha="center")
for c in (105, 230):
    ax.add_patch(C((c, 5), 43.7, fc="none", ec="g", lw=.4, ls=":"))
bx, by = [b[0] for b in BOSS], [b[1] for b in BOSS]
dim(ax, min(bx), max(bx), f"{max(bx)-min(bx):.1f}", -110); dim(ax, min(by), max(by), f"{max(by)-min(by):.1f}", 120, v=True)
dim(ax, LX0, min(bx), f"{min(bx)-LX0:.1f}", -100); dim(ax, max(bx), LX1, f"{LX1-max(bx):.1f}", -100)
dim(ax, LYN, min(by), f"{min(by)-LYN:.1f}", 85, v=True, fs=7)
ax.text(cx, -80, "LID DRILLING TEMPLATE  -  EBOX v23  -  TOP of the lid facing you\nPrint at 100 % (no fit to page), A4 landscape. Align the black outline with the lid edges (-Y edge at the bottom).\n"
        "Drill Ø3.4, countersink Ø6 x 90° from the UNDERSIDE. Seal the old holes (air leak).", ha="center", va="center", fontsize=9)
sx = cx - 50
ax.plot([sx, sx+100], [-152, -152], "k", lw=.8)
for i in range(0, 101, 10):
    ax.plot([sx+i]*2, [-152, -149.5 if i % 50 else -148], "k", lw=.6)
ax.text(cx, -158, "scale check: this bar must measure 100 mm", ha="center", fontsize=8)
sxv = LX0 - 11                                    # vertical check bar
ax.plot([sxv, sxv], [-130, -30], "k", lw=.8)
for i in range(0, 101, 10):
    ax.plot([sxv, sxv+(2.5 if i % 50 else 4)], [-130+i]*2, "k", lw=.6)
ax.text(sxv-3, -80, "100 mm", rotation=90, ha="center", va="center", fontsize=7)
fig.savefig(OUT + "lid_drilling_template_A4.pdf"); fig.savefig(OUT + "lid_drilling_template_preview.png", dpi=80)

# ---- checks: screw heads (r 3) against what hangs under the lid
lip = LID.buffer(-3.15).difference(LID.buffer(-3.15-2.4))
bosses = [box(LX0, y-5, LX0+9.0, y+5) for y in (-60, 40)] + [box(LX1-9.0, y-5, LX1, y+5) for y in (-60, 40)] + \
         [box(x-5, LYN, x+5, LYN+9.0) for x in (80, 168, 256)]
print("outer", OL, OW, FL+H+CV, "x", round(X0, 2), round(X1, 2), "y", Y0, Y1, "holes", [tuple(np.round(b, 2)) for b in BOSS])
print("head edge to lip / lid bosses", [(round(Point(b).distance(lip)-3, 1), round(min(Point(b).distance(q) for q in bosses)-3, 1)) for b in BOSS])
print("v22 holes for comparison", [round(min(Point(b).distance(q) for q in bosses)-3, 1) for b in ((55.9, -127.45), (55.9, -57.45), (271.9, -127.45), (271.9, -57.45))])
print("carrier +X edge to boss", round(IX1-9.5-(XH+32), 2), "gap PSU-ESP A/B", ga, gb, "old-new hole min", round(min(np.hypot(a[0]-b[0], a[1]-b[1]) for a in OLD for b in BOSS), 1))
