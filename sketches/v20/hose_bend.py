import re, numpy as np, trimesh
from shapely.geometry import Polygon, LineString, Point
from shapely.ops import unary_union
def env(cx, z0, z1):
    v = trimesh.load("sketches/models/asm77.stl")
    v.apply_transform(trimesh.transformations.rotation_matrix(np.pi/2, [0,0,1])); v.apply_translation([cx, 5, 218])
    a = trimesh.intersections.slice_mesh_plane(v, [0,0,1], [0,0,z0]); a = trimesh.intersections.slice_mesh_plane(a, [0,0,-1], [0,0,z1])
    return unary_union([Polygon(t[:, :2]).buffer(.02) for t in a.triangles if Polygon(t[:, :2]).area > 1e-6])
if __name__ == "__main__":
    for zc in (231.9, 240, 250):
        E = env(105, zc-11, zc+11); print("zc", zc, E.bounds)
        for xc in (63.3,):
            for lead in (0, 5, 10):
                best = None
                for Rb in range(20, 120, 1):
                    th = np.linspace(0, np.pi/2, 60)
                    p = [(xc, -51.05)] + [(xc - Rb*(1-np.cos(t)), -51.05 + lead + Rb*np.sin(t)) for t in th] + [(xc-Rb-80, -51.05+lead+Rb)]
                    d = LineString(p).distance(E) - 11
                    if d >= 3: best = (Rb, round(d, 1))
                print("  lead", lead, "max centre-line radius with 3 mm gap:", best)
            # heading angle limited arcs: stop bending at angle a, then straight
            for Rb in (40, 50, 66):
                for a in range(5, 91, 5):
                    th = np.linspace(0, np.radians(a), 40)
                    q = [(xc - Rb*(1-np.cos(t)), -51.05 + 3 + Rb*np.sin(t)) for t in th]
                    q = [(xc, -51.05)] + q + [(q[-1][0]-150*np.sin(th[-1]), q[-1][1]+150*np.cos(th[-1]))]
                    d = LineString(q).distance(E) - 11
                    if d >= 3: print("  R", Rb, "min bend angle", a, "gap", round(d,1)); break
                else: print("  R", Rb, "never clears")
    src = open("scad/vmc2_outline.scad").read()
    O = Polygon(eval(re.search(r"vmc2_wall_outer\s*=\s*(\[.*?\]);", src, re.S).group(1)))
    for b in ((55.9,-127.45),(49.5,-133.85),(268.3,-133.85)): print(b, "inside lid by", round(O.exterior.distance(Point(b)),1), O.contains(Point(b)))
