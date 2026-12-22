# v18 sketches: rebuilt interface (lobe B -1/-1) vs VMC4 (VMC3 mirrored)
import sys, math, os, numpy as np, trimesh, manifold3d as m3d
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MPoly
ROOT = "D:/Local_projects/VMC"; sys.path.insert(0, ROOT + "/scad"); import vmc_interface_gen as G
SP = "C:/Users/pato_/AppData/Local/Temp/claude/0b19faf43f2a69c8/7685b682-74e9-4d75-adfb-e5a0eedcb357/scratchpad/"
OUT = ROOT + "/sketches/v18/"
d = np.load(SP + "vmc4_union.npz"); OLD = m3d.Manifold(m3d.Mesh(vert_properties=d["v"].astype(np.float32), tri_verts=d["f"].astype(np.uint32)))
t = trimesh.load(ROOT + "/stl/Test/vmc_interface.stl"); NEW = m3d.Manifold(m3d.Mesh(vert_properties=np.array(t.vertices, np.float32), tri_verts=np.array(t.faces, np.uint32)))
R0 = G.R0; R1 = np.load(ROOT + "/VMC Interface/R_corrected.npy")

# ---- 1: outline R, full + zoom on lobe B
fig, axs = plt.subplots(1, 3, figsize=(24, 9))
for ax, (xl, yl, ttl) in zip(axs, [((40, 295), (-145, 125), "inner face R (motor band), seen from above"),
                                    ((195, 215), (85, 105), "top cusp of lobe B"), ((262, 282), (28, 48), "waist cusp of lobe B")]):
    ax.plot(*np.r_[R0, R0[:1]].T, color="gray", lw=2.5, label="VMC4 (as printed, mirrored)")
    ax.plot(*np.r_[R1, R1[:1]].T, color="red", lw=1.2, label="corrected: lobe B 1 mm left + 1 mm down")
    for c, col in ((G.LOBE_B_C, "gray"), (np.array(G.LOBE_B_C) + G.LOBE_B_SHIFT, "red")): ax.plot(*c, "+", color=col, ms=12)
    ax.set_xlim(*xl); ax.set_ylim(*yl); ax.set_aspect("equal"); ax.grid(alpha=.3); ax.set_title(ttl)
axs[0].text(244.5, 60, "lobe B", ha="center", fontsize=13); axs[0].text(90, 60, "lobe A (unchanged)", ha="center", fontsize=13)
axs[0].text(228, -128, "vent", color="green", fontsize=12); axs[0].legend(loc="center")
plt.tight_layout(); plt.savefig(OUT + "v18_01_outline_lobeB.png", dpi=80); plt.close()

# ---- 2: vertical sections, old (grey) vs new (red)
def vsec(man, p, u, lo, hi):
    u = np.array(u, float) / np.linalg.norm(u); nrm = np.array([u[1], -u[0], 0.0])
    # new coords: X = (q - p).u , Y = z , Z = (q - p).n
    Mx = np.array([[u[0], u[1], 0, -(p[0] * u[0] + p[1] * u[1])], [0, 0, 1, 0], [nrm[0], nrm[1], 0, -(p[0] * nrm[0] + p[1] * nrm[1])]])
    cs = man.transform(Mx.tolist()).slice(0.0)
    box = m3d.CrossSection.square([hi - lo, 60]).translate([lo, -5])
    return (cs ^ box).to_polygons()
cB1 = np.array(G.LOBE_B_C) + G.LOBE_B_SHIFT
cuspT = np.array([206.90, 94.54]); C = np.array(G.CENTER)
S = [("lobe B, 45 deg through its centre", cB1, (1, 1), 38, 52),
     ("lobe B top cusp (ray from centre)", C, cuspT - C, 105, 140),
     ("between the lobes, x = 167.26", (167.26, 0), (0, 1), 95, 127),
     ("lobe B waist, y = 20", (0, 20), (1, 0), 268, 300),
     ("right side, y = -60", (0, -60), (1, 0), 278, 300),
     ("lobe A, 135 deg (unchanged)", np.array(G.LOBE_A_C), (-1, 1), 38, 52),
     ("bottom, x = 100 (skirt)", (100, 0), (0, -1), 128, 150),
     ("bottom, x = 230 (vent)", (230, 0), (0, -1), 128, 150)]
fig, axs = plt.subplots(1, 8, figsize=(30, 10))
for ax, (ttl, p, u, lo, hi) in zip(axs, S):
    for man, kw in ((OLD, dict(fc="lightgray", ec="gray", lw=1)), (NEW, dict(fc="none", ec="red", lw=1.3))):
        for poly in vsec(man, p, u, lo, hi): ax.add_patch(MPoly(np.array(poly), closed=True, **kw))
    ax.set_xlim(lo, hi); ax.set_ylim(-1, 51); ax.set_aspect("equal"); ax.grid(alpha=.35); ax.set_title(ttl, fontsize=10)
    ax.set_xlabel("outwards ->"); ax.xaxis.set_major_locator(plt.MultipleLocator(5)); ax.yaxis.set_major_locator(plt.MultipleLocator(5))
axs[0].set_ylabel("z (mm)  - grey = VMC4 as printed, red = rebuilt")
plt.tight_layout(); plt.savefig(OUT + "v18_02_sections.png", dpi=75); plt.close()

# ---- 3: overhang map of the loft (printed upright, motor face on the bed)
ang = np.linspace(-math.pi, math.pi, 1440, endpoint=False)
rMo = G.polar(G.offset(R1, G.WALL), ang); rRo = G.polar(G.RECT_O, ang); dth = np.gradient(ang)
smax = np.zeros(len(ang))
for z in np.linspace(G.Z_L0, G.Z_L1, 60):
    F, g = G.ease((z - G.Z_L0) / (G.Z_L1 - G.Z_L0)); ro = rMo + F * (rRo - rMo)
    cosb = ro / np.sqrt(ro ** 2 + (np.gradient(ro) / dth) ** 2)
    smax = np.maximum(smax, g / (G.Z_L1 - G.Z_L0) * (rRo - rMo) * cosb)
deg = np.degrees(np.arctan(np.clip(smax, 0, None)))
fig, ax = plt.subplots(figsize=(11, 11))
ax.plot(*np.r_[R1, R1[:1]].T, color="k", lw=0.8); ax.plot(*np.r_[G.RECT_O, G.RECT_O[:1]].T, color="k", lw=0.8)
xy = C + np.c_[np.cos(ang), np.sin(ang)] * ((rMo + rRo) / 2)[:, None]
sc = ax.scatter(xy[:, 0], xy[:, 1], c=deg, cmap="RdYlGn_r", vmin=0, vmax=65, s=10)
plt.colorbar(sc, ax=ax, shrink=0.7, label="max overhang of the outer face (deg from vertical), printed upright")
ax.set_aspect("equal"); ax.grid(alpha=.3); ax.set_title("loft z 18.8 .. 35: overhang (>45 deg = red)")
plt.savefig(OUT + "v18_03_overhang_map.png", dpi=80, bbox_inches="tight"); plt.close()
print("ok; overhang > 45 deg on", round(np.mean(deg > 45) * 100), "% of the outline, max", round(deg.max()))
