import numpy as np, trimesh, manifold3d as m3d
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MPoly
t = trimesh.load("D:/Local_projects/VMC/stl/box_frame.stl"); F = m3d.Manifold(m3d.Mesh(vert_properties=np.array(t.vertices, np.float32), tri_verts=np.array(t.faces, np.uint32)))
zs = [0.3, 8, 15, 30, 120]
fig, axs = plt.subplots(2, len(zs), figsize=(24, 10))
for j, (x0, ttl) in enumerate([(38, "left (-X) wall"), (268, "right (+X) wall")]):
    for i, z in enumerate(zs):
        ax = axs[j, i]
        for poly in (F.slice(z) ^ m3d.CrossSection.square([30, 20]).translate([x0, -18.5])).to_polygons():
            ax.add_patch(MPoly(np.array(poly), closed=True, fc="lightsteelblue", ec="navy", lw=0.8))
        ax.set_xlim(x0, x0 + 30); ax.set_ylim(-18.5, 1.5); ax.set_aspect("equal"); ax.grid(alpha=.4); ax.set_title(f"{ttl}, z = {z}", fontsize=10)
        ax.xaxis.set_major_locator(plt.MultipleLocator(2)); ax.yaxis.set_major_locator(plt.MultipleLocator(2))
plt.tight_layout(); plt.savefig("D:/Local_projects/VMC/sketches/v19/v19_12_rib_slices.png", dpi=70)
