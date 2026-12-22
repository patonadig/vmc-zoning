# v27: 1:1 A4 portrait drilling template for the cable manager fusing holes in the existing lid.
# Lid outline and top port holes come from stl/box_lid.stl (section through the roof); holes and
# outline from scad/cable_manager.scad (CM_HOLES / CM_P, copied below - keep in step).
import numpy as np, trimesh
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = "D:/Local_projects/VMC/"
OUT = ROOT + "sketches/v27/"
STEM_X, STEM_W = 164.5, 24
EB_Y1o = -51.05                       # ebox +Y outer face
Y_TOP = 119.5
P = [[STEM_X - 12, EB_Y1o + 0.3], [STEM_X + 12, EB_Y1o + 0.3], [STEM_X + 12, 58], [211, 87], [236, Y_TOP], [93, Y_TOP], [118, 87], [STEM_X - 12, 58]]
HOLES = [[STEM_X, -36], [STEM_X, 2], [STEM_X, 40], [STEM_X, 72], [140, 88], [189, 88], [113, 108], [216, 108], [STEM_X, 105]]
LID_Y = 121.91

# page coordinates (mm): world -> page
XO, YO = STEM_X - 105, EB_Y1o - 50
pg = lambda x, y: (np.asarray(x) - XO, np.asarray(y) - YO)

lid = trimesh.load(ROOT + "stl/box_lid.stl")          # printed roof-down: world = (x, -y, 218 - z)
sec = lid.section(plane_origin=[0, 0, 1.5], plane_normal=[0, 0, 1])

fig = plt.figure(figsize=(210 / 25.4, 297 / 25.4))
ax = fig.add_axes([0, 0, 1, 1]); ax.set_xlim(0, 210); ax.set_ylim(0, 297); ax.set_aspect("equal"); ax.axis("off")
for q in sec.discrete:
    x, y = q[:, 0], -q[:, 1]
    small = np.ptp(x) < 120                           # port holes vs lid outline / ebox holes
    if np.ptp(x) < 10: continue                       # old ebox screw holes
    ax.plot(*pg(x, y), c="#2a2" if small else "k", lw=0.6 if small else 0.9)
# ebox outline (+Y wall is the reference edge)
ax.plot(*pg([52.86, 281.66, 281.66, 52.86, 52.86], [EB_Y1o, EB_Y1o, -133.85, -133.85, EB_Y1o]), c="k", lw=0.9)
ax.fill_between(*pg([52.86, 281.66], [EB_Y1o, EB_Y1o]), pg(0, -140)[1], color="#ddd", zorder=0)
ax.text(*pg(STEM_X, EB_Y1o - 12), "EBOX\n(butt this edge against the ebox +Y wall)", ha="center", va="top", fontsize=8)
# cable manager outline
Pc = np.array(P + [P[0]]); ax.plot(*pg(Pc[:, 0], Pc[:, 1]), c="#36c", lw=0.8, ls="--")
ax.text(*pg(STEM_X, 66), "cable manager outline", ha="center", fontsize=7, color="#36c")
# holes
for i, (x, y) in enumerate(HOLES, 1):
    px, py = pg(x, y)
    ax.add_patch(plt.Circle((px, py), 1.5, fill=False, ec="r", lw=0.7))
    ax.plot([px - 5, px + 5], [py, py], c="r", lw=0.4); ax.plot([px, px], [py - 5, py + 5], c="r", lw=0.4)
    ax.text(px + 2.5, py + 1.5, f"{i}", color="r", fontsize=8)
# dimensions from the references
def dim(p0, p1, txt, off=(0, 0), **kw):
    ax.annotate("", p1, p0, arrowprops=dict(arrowstyle="<->", lw=0.5))
    ax.text((p0[0] + p1[0]) / 2 + off[0], (p0[1] + p1[1]) / 2 + off[1], txt, fontsize=7, ha="center", va="center", backgroundcolor="w", **kw)
dim(pg(STEM_X + 22, EB_Y1o), pg(STEM_X + 22, -36), f"{-36 - EB_Y1o:.1f}")
dim(pg(STEM_X + 22, -36), pg(STEM_X + 22, 2), "38.0"); dim(pg(STEM_X + 22, 2), pg(STEM_X + 22, 40), "38.0")
dim(pg(113, 108), pg(113, LID_Y), f"{LID_Y - 108:.1f}", off=(-6, 0))
dim(pg(113, 104), pg(216, 104), "103.0", off=(25, 0))
ax.plot(*pg([STEM_X] * 2, [EB_Y1o - 3, LID_Y + 3]), c="#999", lw=0.3, ls="-.")
ax.text(*pg(STEM_X + 1, LID_Y + 4), "centre line, halfway between the two top port holes", fontsize=6, color="#666")
# scale bar
x0 = 55
ax.plot([x0, x0 + 100], [18, 18], c="k", lw=0.8)
for i in range(11): ax.plot([x0 + 10 * i] * 2, [18, 21 if i % 5 else 23], c="k", lw=0.6)
ax.text(x0 + 50, 11, "scale check: this bar must measure 100 mm", ha="center", fontsize=8)
ax.text(105, 288, "LID DRILLING TEMPLATE  -  CABLE MANAGER v27  -  TOP of the lid facing you", ha="center", fontsize=10, weight="bold")
ax.text(105, 275, "Print at 100 % (no fit to page), A4 portrait. Lay it on the lid with the ebox fitted:\n"
        "bottom edge of the black line against the ebox +Y wall, top black line on the lid's +Y edge,\n"
        "green arcs over the two top port holes. Drill the 9 red holes Ø3, deburr.", ha="center", va="top", fontsize=8)
fig.savefig(OUT + "lid_drilling_template_A4.pdf"); fig.savefig(OUT + "lid_drilling_template_preview.png", dpi=80)
print("ok")
