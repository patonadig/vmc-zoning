"""
BUILD THE BOX FRAME = motor band + transition (vmc_interface_gen.py, mode "frame")
                    + walls, seats, holes (box.scad, part "frame_upper")
-> stl/box_frame.stl, printed upright (motor face on the bed).
usage: python scad/build_frame.py
"""
import os, sys, subprocess, tempfile
import numpy as np, trimesh, manifold3d as m3d
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import vmc_interface_gen as G
OPENSCAD = r"C:\Program Files\OpenSCAD\openscad.exe"

def from_stl(fn):
    t = trimesh.load(fn, force="mesh"); t.merge_vertices()
    if t.volume < 0: t.invert()
    m = m3d.Manifold(m3d.Mesh(vert_properties=np.array(t.vertices, np.float32), tri_verts=np.array(t.faces, np.uint32)))
    if m.status() != m3d.Error.NoError: raise RuntimeError(f"{fn}: {m.status()}")
    return m

if __name__ == "__main__":
    def scad_part(part):
        tmp = os.path.join(tempfile.gettempdir(), part + ".stl")
        r = subprocess.run([OPENSCAD, "-D", f'part="{part}"', "-o", tmp, os.path.join(HERE, "box.scad")], capture_output=True, text=True)
        if r.returncode: print(r.stderr); sys.exit(1)
        return from_stl(tmp)
    upper = scad_part("frame_upper")
    ribs = scad_part("print_ribs")      # removable print ribs, from the bed up (not clipped)
    lower, R, info, st = G.build("frame")
    # below the transition top, keep the OpenSCAD part (seat chamfers) only inside the sloped outer wall
    above = m3d.Manifold.cube([1000, 1000, 1000]).translate([-500, -500, G.FRAME_Z_T])
    upper = upper ^ (above + st["outer_fill"])
    frame = lower + upper + ribs
    G.save_stl(frame, os.path.join(ROOT, "stl", "box_frame.stl"))
    bb = frame.bounding_box()
    print("box_frame.stl: volume %.0f cm3, genus %d, bbox %s" % (frame.volume() / 1000, frame.genus(), [round(v, 1) for v in bb]))
    print("transition max overhang %.1f deg" % np.degrees(np.arctan(st["slope_max"])))
