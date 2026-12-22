import subprocess, numpy as np, trimesh, manifold3d as m3d, os, tempfile
ROOT = "D:/Local_projects/VMC/"; SC = "C:/Program Files/OpenSCAD/openscad.com"
T = tempfile.mkdtemp()
def man(tm): return m3d.Manifold(m3d.Mesh(vert_properties=np.array(tm.vertices, np.float32), tri_verts=np.array(tm.faces, np.uint32)))
def part(expr, name):
    src = f'include <{ROOT}scad/box.scad>\npart="none";\n$fn=64;\n{expr}'
    f = f"{T}/{name}.scad"; open(f, "w").write(src)
    r = subprocess.run([SC, "-o", f"{T}/{name}.stl", f], capture_output=True, text=True)
    assert r.returncode == 0, r.stderr[-800:]
    if "ERROR" in r.stderr or "WARNING" in r.stderr: print(name, [l for l in r.stderr.splitlines() if "ERR" in l or "WARN" in l][:4])
    return trimesh.load(f"{T}/{name}.stl")
P = {n: part(e, n) for n, e in dict(tray="ebox_tray();", cover="ebox_cover();", pcb="pcb_dummy();", lid="lid_raw();",
     hose="translate([EB_X0+EB_HOSE_L-4+0.5+12+0.75,EB_HOSE_Y,EB_Z0+EB_FLOOR+EB_HOSE_Z]) rotate([0,-90,0]) intersection(){ union(){cylinder(d=16,h=60); for(i=[0:15]) translate([0,0,i*4+1.5]) cylinder(d=20,h=2.5);} translate([0,0,8.7]) cylinder(d=30,h=60);}",
     heads="for(b=eb_boss_xy()) translate([b[0],b[1],ROOF_Z-40]) cylinder(d=6,h=39.9);").items()}
for f in ("box_ebox_tray", "box_ebox_cover", "box_lid", "Test/ebox_hose_test"):
    t = trimesh.load(ROOT + f"stl/{f}.stl"); print(f, "watertight", t.is_watertight, "size", np.round(t.extents, 1), "bodies", len(t.split(only_watertight=False)), "zmin", round(t.bounds[0][2], 3), "cm3", round(t.volume/1000, 1))
M = {k: man(v) for k, v in P.items()}
for k, m in M.items(): assert m.status() == m3d.Error.NoError, (k, m.status())
for a, b in (("tray", "cover"), ("tray", "pcb"), ("cover", "pcb"), ("tray", "lid"), ("tray", "hose"), ("cover", "hose"), ("pcb", "hose"), ("heads", "lid")):
    I = M[a] ^ M[b]; v = I.volume()
    print(a, b, "overlap mm3", round(v, 3), [tuple(np.round(p.bounding_box(), 1)) for p in I.decompose()][:8] if v > .01 else "")
def gap(a, b): return round(M[a].min_gap(M[b], 10), 2)
print("gaps: cover-pcb", gap("cover", "pcb"), "tray-cover", gap("tray", "cover"))
# the cover must go straight down, boards must go straight down: sweep
for n, mov, st in (("cover down onto tray", "cover", "tray"), ("boards+psu down into tray", "pcb", "tray"), ("cover down over contents", "cover", "pcb")):
    w = max((M[mov].translate([0, 0, d]) ^ M[st]).volume() for d in np.arange(1, 45, 1.5)); print(n, "max overlap on the way", round(w, 3))
print("gaps: tray-hose", gap("tray", "hose"), "cover-hose", gap("cover", "hose"))
for dx in (-1.5, 1.5): print("pull", dx, "mm: blocked by tray mm3", round((M["hose"].translate([dx, 0, 0]) ^ M["tray"]).volume(), 1))
