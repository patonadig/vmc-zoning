# v20: ebox concept (ACDC + ESP32-on-carrier + 22 mm hose). 2D sketches only, not the design.
import re, numpy as np, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle as R, Circle as C, Polygon as P

ROOT = "D:/Local_projects/VMC/"
OUT = ROOT + "sketches/v20/"
W, FL, CV, H = 2.4, 2.4, 2.4, 40.0
IN_W = 78.0
HOSE, CH = 22, 23
G1, G2, END = 5, 8, 5
ACL, ACW, ACH = 93, 52, 29
EL, EW = 80, 45
IN_L = CH + G1 + ACL + G2 + EL + END
OL, OW = IN_L + 2*W, IN_W + 2*W
HX0 = 275.0                                  # hose x 275..297: clears the top port (273.7)
X1 = HX0 + HOSE + W + 0.4
X0 = X1 - OL
Y0 = -138.85 + 5
Y1 = Y0 + OW
YC = (Y0 + Y1)/2
IX0, IX1, IY0, IY1 = X0 + W, X1 - W, Y0 + W, Y1 - W
XE = IX0 + END                               # antenna end of the ESP board
XA = XE + EL + G2                            # ACDC start
HX = HX0 + HOSE/2
EDGE = [(122.41, 86.71), (198.52, 86.6), (198.52, 121.92), (173.32, 121.92), (171.56, 119.05),
        (148.84, 119.05), (146.84, 121.95), (122.35, 121.99)]   # carrier outline, KiCad


def stack(ax, near, xe, yc, fs=7):
    """near = distance carrier holes -> ESP hole row on the connector side (33 or 41)"""
    xh = xe + near + 3
    k = lambda kx, ky: (xh - (ky - 90), yc - (kx - 160.435))
    ax.add_patch(P([k(*p) for p in EDGE], fc="#8fc98f", ec="darkgreen", lw=1.3, zorder=3))
    ye = k(160.27, 90)[1]
    ax.add_patch(R((xe, ye - EW/2), EL, EW, fc="#7aa6e8", ec="navy", lw=1.3, alpha=.45, zorder=4))

    def krect(kxa, kya, kxb, kyb, **kw):
        a, b = k(kxa, kya), k(kxb, kyb)
        ax.add_patch(R((b[0], b[1]), a[0] - b[0], a[1] - b[1], **kw))
        return (a[0] + b[0])/2, (a[1] + b[1])/2
    for kx in (143, 175):
        krect(kx - 1.27, 94.63, kx + 3.81, 120.03, fc="none", ec="k", lw=.9, zorder=5)
    for kx, n in ((130.35, "servos"), (185.23, "sensors")):
        m = krect(kx - 1.27, 94, kx + 6.35, 121, fc="#ffd27f", ec="k", lw=.7, zorder=5)
        ax.text(*m, "7 " + n, ha="center", va="center", fontsize=fs, zorder=6)
    for kx in (130, 190):
        ax.add_patch(C(k(kx, 90), 1.5, fc="w", ec="r", lw=1.2, zorder=7))
    for kx in (124.9, 196):
        ax.add_patch(C(k(kx, 120.6), 1.2, fc="gray", ec="k", lw=.6, zorder=7))
    for dx in (3, 77):
        for dy in (-19.5, 19.5):
            ax.add_patch(C((xe + dx, ye + dy), 1.5, fc="w", ec="r", lw=1.2, zorder=7))
    return xh, ye


def dim(ax, a, b, t, off=0, v=False, fs=8, col="k"):
    """dimension along x (y = off), or along y (v: x = off)"""
    p, q = ((off, a), (off, b)) if v else ((a, off), (b, off))
    ax.annotate("", p, q, arrowprops=dict(arrowstyle="<->", lw=.8, color=col, shrinkA=0, shrinkB=0), zorder=9)
    ax.text((p[0] + q[0])/2, (p[1] + q[1])/2, t, ha="center", va="center", rotation=90 if v else 0,
            fontsize=fs, color=col, zorder=10, bbox=dict(fc="w", ec="none", pad=.5))


def fin(ax, x, y, t):
    ax.set_xlim(*x); ax.set_ylim(*y); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title(t, fontsize=11, loc="left")


def plan(ax, near=33):
    ax.add_patch(R((X0, Y0), OL, OW, fc="#555"))
    ax.add_patch(R((IX0, IY0), IN_L, IN_W, fc="#f3f3f3"))
    for x, y in ((IX0 + 4, IY0 + 4), (IX0 + 4, IY1 - 4), (IX1 - 4, IY0 + 4)):
        ax.add_patch(C((x, y), 4, fc="#999", ec="k", lw=.6, zorder=2))
    ax.add_patch(R((XA, IY0), ACL, ACW, fc="#f2b8a0", ec="darkred", lw=1.3, zorder=3))
    ax.text(XA + ACL/2, IY0 + ACW/2, "ACDC 5 V\n93 x 52 x 29", ha="center", va="center", fontsize=10, zorder=4)
    ax.text(XA + ACL/2, IY1 - 13, "wiring corridor 26 mm", ha="center", va="center", fontsize=8, color="dimgray")
    ax.add_patch(R((HX0, IY1 - 22), HOSE, 22 + W + 30, fc="#c9b3e6", ec="indigo", lw=1.2, alpha=.8, zorder=6))
    ax.text(HX, Y1 + 14, "hose\nØ22", ha="center", fontsize=8, zorder=7)
    xh, ye = stack(ax, near, XE, YC)
    ax.text(XE + 60, ye - 9, "ESP32 + relay\n80 x 45", ha="center", va="center", fontsize=8, color="navy", zorder=8)
    ax.text(XE + 16, ye, "antenna\nend (?)", ha="center", va="center", fontsize=7, color="navy", zorder=8)
    return xh, ye


# ---- sheet 1: on the lid
src = open(ROOT + "scad/vmc2_outline.scad").read()
pts = np.array(eval(re.search(r"vmc2_wall_outer\s*=\s*(\[.*?\]);", src, re.S).group(1)))
fig, ax = plt.subplots(figsize=(11, 11.5))
ax.add_patch(P(pts, fc="#dcdcdc", ec="k"))
for cx in (105, 230):
    ax.add_patch(R((cx - 18, 48), 23, 35, fc="#b6e3b6", ec="g"))
    ax.add_patch(R((cx - 50, -12), 12, 45, fc="#b6e3b6", ec="g"))
    ax.add_patch(C((cx, 5), 43.7, fc="#b6e3b6", ec="g"))
    ax.text(cx, 5, "top port", ha="center")
ax.add_patch(R((172, -178), 113, 39, fc="r", alpha=.3))
ax.text(228, -160, "VMC exhaust (-Y side, low)", ha="center", fontsize=9)
plan(ax)
ax.add_patch(R((HX0, Y1 + 30), HOSE, 150, fc="#c9b3e6", ec="indigo", alpha=.8))
ax.add_patch(R((95.6, -133.85), 144.8, 76.8, fc="none", ec="b", ls="--", lw=1.2, zorder=9))
ax.text(95, -147, "dashed blue = present ebox", color="b", fontsize=9)
dim(ax, 288.25, X1, f"{X1 - 288.25:.1f}", -146)
ax.text(X1 + 2, -140, "overhang past\nthe lid edge", fontsize=8)
dim(ax, Y1, -38.7, f"{-38.7 - Y1:.1f}", 105, v=True)
ax.text(168, 108, "+Y (lobe side)", ha="center"); ax.text(36, -20, "-X", ha="center"); ax.text(318, -20, "+X", ha="center")
fin(ax, (25, 335), (-185, 150), "v20-1  Ebox on the lid, seen from above")
fig.savefig(OUT + "v20_1_on_lid.png", dpi=110, bbox_inches="tight"); plt.close(fig)

# ---- sheet 2: plan + section
fig, axs = plt.subplots(2, 1, figsize=(16, 13.5), gridspec_kw=dict(height_ratios=[1.75, 1]))
ax = axs[0]
xh, ye = plan(ax)
dim(ax, X0, X1, f"outer {OL:.1f}  (inside {IN_L:.0f})", Y0 - 20)
for a, b, t in ((IX0, XE, END), (XE, XE + EL, EL), (XE + EL, XA, G2), (XA, XA + ACL, ACL),
                (XA + ACL, IX1 - CH, G1), (IX1 - CH, IX1, CH)):
    dim(ax, a, b, str(t), Y0 - 9)
dim(ax, Y0, Y1, f"outer {OW:.1f}  (inside {IN_W:.0f})", X0 - 14, v=True)
dim(ax, xh - 33, xh, "33", Y1 + 8, col="r"); dim(ax, xh, xh + 41, "41", Y1 + 8, col="r")
for x in (xh - 33, xh, xh + 41):
    ax.plot([x, x], [ye + 19.5, Y1 + 11], c="r", lw=.7, ls=":", zorder=8)
dim(ax, YC + 30.435, YC - 29.565, "60", xh + 9, v=True, col="r", fs=7)
dim(ax, ye - 19.5, ye + 19.5, "39 (assumed)", XE + 77, v=True, col="r", fs=7)
dim(ax, IY0, IY0 + ACW, "52", XA + ACL - 8, v=True); dim(ax, IY0 + ACW, IY1, "26", XA + 8, v=True)
ax.text(X0, Y1 + 20, "red circles = mounting holes / posts;  grey dots = plain rests for the free carrier edge;  green = carrier 76.2 x 35.4",
        fontsize=9)
fin(ax, (X0 - 22, X1 + 8), (Y0 - 28, Y1 + 34), "v20-2  Plan (drawn as case B: 33 mm on the connector side)")
ax = axs[1]
ax.add_patch(R((X0, 0), OL, FL, fc="#555")); ax.add_patch(R((X0, FL + H), OL, CV, fc="#888"))
for x in (X0, X1 - W):
    ax.add_patch(R((x, 0), W, FL + H, fc="#555"))
z = FL + 6
z2 = z + 1.6 + 6
cx0, cx1 = xh - 32, xh + 3.4
ax.add_patch(R((xh - 2.5, FL), 5, 6, fc="orange", ec="k", lw=.6))
ax.add_patch(R((cx0 + .3, FL), 2.4, 6, fc="gray", ec="k", lw=.6))
ax.add_patch(R((XE + .5, FL), cx0 - .35 - XE - .5, z2 - FL, fc="orange", ec="k", lw=.6))
ax.add_patch(R((XE + 74.5, FL), 5, z2 - FL, fc="orange", ec="k", lw=.6))
ax.add_patch(R((cx0, z), cx1 - cx0, 1.6, fc="#8fc98f", ec="darkgreen"))
ax.add_patch(R((XE, z2), EL, 1.6, fc="#7aa6e8", ec="navy"))
ax.add_patch(R((XE, z2 + 1.6), EL, FL + H - z2 - 1.6, fc="#7aa6e8", ec="navy", alpha=.15, ls="--"))
ax.text(XE + EL/2, z2 + 12, f"ESP32 components:\n{FL + H - z2 - 1.6:.1f} available (tallest part?)", ha="center", fontsize=9)
ax.add_patch(R((XA, FL), ACL, ACH, fc="#f2b8a0", ec="darkred")); ax.text(XA + ACL/2, FL + 14, "ACDC", ha="center")
ax.add_patch(C((HX, FL + 11.5), 11, fc="#c9b3e6", ec="indigo")); ax.text(HX, FL + 9, "hose\nØ22", ha="center", fontsize=8)
dim(ax, FL, FL + H, "inside 40", X0 - 6, v=True); dim(ax, 0, FL + H + CV, f"outer {FL + H + CV:.1f}", X0 - 14, v=True)
dim(ax, FL, FL + ACH, "29", XA + 10, v=True); dim(ax, FL + ACH, FL + H, "11", XA + 10, v=True)
dim(ax, FL, FL + 6, "6", xh + 9, v=True, fs=7); dim(ax, z + 1.6, z2, "6", xh + 18, v=True, fs=7)
fin(ax, (X0 - 22, X1 + 8), (-6, 56), "v20-3  Side section, seen from -Y")
fig.tight_layout(); fig.savefig(OUT + "v20_2_plan_section.png", dpi=100); plt.close(fig)

# ---- sheet 3: case A / B
fig, axs = plt.subplots(1, 2, figsize=(16, 8))
for ax, near in ((axs[0], 41), (axs[1], 33)):
    xh, ye = stack(ax, near, 0, 0)
    far = 74 - near
    dim(ax, xh - near, xh, str(near), 44, col="r"); dim(ax, xh, xh + far, str(far), 44, col="r")
    for x in (xh - near, xh, xh + far):
        ax.plot([x, x], [ye + 19.5, 46], c="r", lw=.7, ls=":", zorder=8)
    ax.text(xh - 18, ye, "2 x 20-pin\nconnectors", ha="center", va="center", fontsize=9, zorder=8)
    ax.text(xh + far - 14, ye, "other end\n(relay?)", ha="center", va="center", fontsize=9, zorder=8)
    if near == 41:
        ax.text(0, -52, "Post axis 9 mm outside the carrier: normal Ø5 posts with pins.", fontsize=10, color="g")
    else:
        ax.text(-8, -52, "Post axis only 1 mm outside the carrier: posts cut to a D, no pin on these two.", fontsize=10, color="r")
    fin(ax, (-14, 94), (-56, 50), f"CASE {'A' if near == 41 else 'B'}: {near} mm on the connector side")
fig.suptitle("v20-4  Which is right? (component side up, red circles = mounting holes)", fontsize=12)
fig.tight_layout(); fig.savefig(OUT + "v20_3_case_A_B.png", dpi=90)
print("outer", OL, OW, "x", X0, X1, "y", Y0, Y1, "XE", XE, "XA", XA, "xh,ye(A/B last)", xh, ye)
