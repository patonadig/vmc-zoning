import sys, numpy as np, trimesh, manifold3d as m3d
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MPoly
ROOT = "D:/Local_projects/VMC"
t = trimesh.load(ROOT + "/stl/box_frame.stl"); F = m3d.Manifold(m3d.Mesh(vert_properties=np.array(t.vertices, np.float32), tri_verts=np.array(t.faces, np.uint32)))
d = np.load("C:/Users/pato_/AppData/Local/Temp/claude/0b19faf43f2a69c8/7685b682-74e9-4d75-adfb-e5a0eedcb357/scratchpad/vmc4_union.npz")
OLD = m3d.Manifold(m3d.Mesh(vert_properties=d["v"].astype(np.float32), tri_verts=d["f"].astype(np.uint32)))
def vsec(man, p, u, lo, hi, zt=230):
    u = np.array(u, float) / np.linalg.norm(u); n = np.array([u[1], -u[0], 0.0])
    Mx = [[u[0], u[1], 0, -(p[0]*u[0] + p[1]*u[1])], [0, 0, 1, 0], [n[0], n[1], 0, -(p[0]*n[0] + p[1]*n[1])]]
    return (man.transform(Mx).slice(0.0) ^ m3d.CrossSection.square([hi - lo, zt]).translate([lo, -2])).to_polygons()
S = [("lobe side, x = 140 (between the lobes)", (140, 0), (0, 1), 95, 130),
     ("kitchen side, x = 100 (skirt)", (100, 0), (0, -1), 125, 150),
     ("kitchen side, x = 230 (vent)", (230, 0), (0, -1), 125, 150),
     ("+X side, y = -60", (0, -60), (1, 0), 275, 300),
     ("lobe B waist, y = 20", (0, 20), (1, 0), 265, 300)]
fig, axs = plt.subplots(1, 5, figsize=(22, 13))
for ax, (ttl, p, u, lo, hi) in zip(axs, S):
    for poly in vsec(OLD, p, u, lo, hi, 52): ax.add_patch(MPoly(np.array(poly), closed=True, fc="none", ec="gray", lw=1, ls="--"))
    for poly in vsec(F, p, u, lo, hi): ax.add_patch(MPoly(np.array(poly), closed=True, fc="lightsteelblue", ec="navy", lw=0.8))
    ax.axhline(39, color="orange", lw=0.6); ax.axhline(40, color="green", lw=0.6)
    ax.set_xlim(lo, hi); ax.set_ylim(-2, 220); ax.set_aspect("equal"); ax.grid(alpha=.3); ax.set_title(ttl, fontsize=10); ax.set_xlabel("outwards ->")
axs[0].set_ylabel("z  (blue = new frame, dashed = old separate VMC4 interface; orange z 39 transition end, green z 40 panel bottom)")
plt.tight_layout(); plt.savefig(ROOT + "/sketches/v19/v19_06_frame_sections.png", dpi=70)
