import numpy as np, trimesh, manifold3d as m3d
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MPoly
t = trimesh.load("D:/Local_projects/VMC/stl/box_frame.stl"); F = m3d.Manifold(m3d.Mesh(vert_properties=np.array(t.vertices, np.float32), tri_verts=np.array(t.faces, np.uint32)))
xs = [130, 150, 167, 185, 200]
fig, axs = plt.subplots(1, len(xs), figsize=(24, 8))
for ax, x in zip(axs, xs):
    Mx = [[0, 1, 0, 0], [0, 0, 1, 0], [1, 0, 0, -x]]
    for poly in (F.transform(Mx).slice(0.0) ^ m3d.CrossSection.square([30, 35]).translate([95, 20])).to_polygons():
        ax.add_patch(MPoly(np.array(poly), closed=True, fc="lightsteelblue", ec="navy", lw=0.8))
    ax.set_xlim(95, 125); ax.set_ylim(20, 55); ax.set_aspect("equal"); ax.grid(alpha=.4); ax.set_title(f"x = {x}  (y ->, +Y wall on the right)")
    ax.xaxis.set_major_locator(plt.MultipleLocator(2)); ax.yaxis.set_major_locator(plt.MultipleLocator(2))
plt.tight_layout(); plt.savefig("D:/Local_projects/VMC/sketches/v19/lipcheck.png", dpi=70)
