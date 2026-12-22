"""
VMC INTERFACE GENERATOR  -  rebuilds the user's VMC3 interface (corrected = VMC4) as a parametric solid
=====================================================================================================
Why Python and not OpenSCAD: the interface is a smooth loft from the "mickey" motor outline to the
box rectangle, with a constant wall thickness. OpenSCAD 2021 can't loft, and it is very slow on
the booleans. This script builds the mesh directly (numpy + shapely + manifold3d) and writes STLs.

Coordinates = VMC4 (= VMC3.step mirrored about x = 167.26, seen from above: lobes at +Y, the vent
exhaust at the bottom right). Measured input: "VMC Interface/vmc4_measured.json".

  R       = inner face of the motor band (vertical, z 11.8 .. 18.8): lobe A + top arc + lobe B +
            waist arcs + rectangle-ish lower part, 4 sharp cusps
  profile = measured cross-section, as distance d OUTWARDS from R:
            z 0 .. 11.8   skirt, inner face d 4.0 -> 3.16 (draft), shelf at z 11.8 (rests on the motor rim)
            z 0 .. 13.8   outer face d 6.0 -> 5.0 (draft)
            z 13.8..16.8  r 3 fillet up to the 2 mm wall (d 0 .. 2)
            z 18.8..35    LOFT to the box rectangle (smooth, wall thickness kept ~2 mm)
            z 35 .. 50    straight rectangle wall (the box sleeve sits over z 36 .. 50)
  features: 3 tabs z 0..4 (left, right, top), vent cut-out on -Y (no skirt, x 172 .. 285 tapered)

usage:  python scad/vmc_interface_gen.py            -> stl/Test/vmc_interface.stl (+ data for the sketches)
        python scad/vmc_interface_gen.py testband   -> also stl/Test/vmc_interface_testband.stl (z 0 .. 22)
"""
import json, sys, math, os
import numpy as np
from shapely.geometry import Polygon
import manifold3d as m3d

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

# ======================= PARAMETERS =======================
LOBE_A_C = (90.333, 72.801)       # measured lobe centres (inner face circles, r 43.0)
LOBE_B_C = (244.52, 73.000)
LOBE_R = 43.0
LOBE_B_SHIFT = (-1.0, -1.0)       # 2026-11-13: lobe B 1 mm too far up/right on the printed VMC3

Z_SHELF = 11.8                    # shelf = top of the motor rim
D_IN0, D_IN1 = 4.0, 3.16          # skirt inner face at z 0 / at the shelf
D_OUT0, D_OUT1, Z_OUT1 = 6.0, 5.0, 13.8   # skirt outer face at z 0 / at z 13.8
FIL_R = 3.0                       # fillet from the skirt top to the wall
WALL = 2.0                        # wall above the fillet and in the loft
Z_L0, Z_L1, Z_TOP = 18.8, 35.0, 50.0      # loft start / end (rectangle) / top
RAMP = 0.15                       # loft: fraction of the height used to ease in / out (tangent start + end)

TABS = [  # (x0, x1, y0, y1, corner r) z 0..4; the inner ends stop inside the skirt
    (35.30, 44.00, -118.39, -102.23, 1.5),   # left
    (290.50, 299.13, -118.43, -102.43, 1.5), # right
    (152.84, 168.54, 107.30, 115.71, 1.75),  # top
]
TAB_H = 4.0
VENT_X0 = (172.40, 0.7415)        # left edge of the vent cut  x = a + b*z
VENT_X1 = (284.54, -0.7415)       # right edge
VENT_Y = -138.85 + 0.01           # cut everything outside the 2 mm wall on -Y ...
VENT_ZTOP = 16.8                  # ... up to the top of the fillet

CENTER = (167.26, -10.0)          # polar centre for the ring sampling
N_ANG = 1440
N_FIL, N_LOFT = 12, 30
TESTBAND_Z = 22.0

# ---- merged into the box frame (2026-11-14): the loft goes straight to the box walls ----
FRAME_Z_T = 39.0                  # transition top = start of the straight box walls (keep = Z_T in box.scad)
FRAME_OVERLAP = 1.0               # straight bit above FRAME_Z_T, overlaps the OpenSCAD walls for the union
BOX_WALL = 3.0                    # box wall: outer face = VMC rectangle (scad/vmc2_outline.scad), 3 mm inwards

# ======================= GEOMETRY =======================
M = json.load(open(os.path.join(ROOT, "VMC Interface", "vmc4_measured.json")))
R0 = np.array(M["R_inner_face_z13"])
RECT_O = np.array(M["rect_outer_z45"])
RECT_I = np.array(M["rect_inner_z45"])


def fit_circle(p):
    A = np.c_[2 * p[:, 0], 2 * p[:, 1], np.ones(len(p))]
    c = np.linalg.lstsq(A, (p ** 2).sum(1), rcond=None)[0]
    return np.array(c[:2]), math.sqrt(c[2] + c[0] ** 2 + c[1] ** 2)


def circ_x(c1, r1, c2, r2, near):
    d = np.linalg.norm(c2 - c1)
    a = (r1 ** 2 - r2 ** 2 + d ** 2) / (2 * d)
    h = math.sqrt(max(r1 ** 2 - a ** 2, 0))
    m = c1 + a * (c2 - c1) / d
    perp = np.array([-(c2 - c1)[1], (c2 - c1)[0]]) / d
    pts = [m + h * perp, m - h * perp]
    return min(pts, key=lambda p: np.linalg.norm(p - near))


def arc(c, r, p0, p1, cw, step=0.4):
    a0 = math.atan2(p0[1] - c[1], p0[0] - c[0]); a1 = math.atan2(p1[1] - c[1], p1[0] - c[0])
    if cw:
        while a1 > a0: a1 -= 2 * math.pi
    else:
        while a1 < a0: a1 += 2 * math.pi
    n = max(2, int(abs(a1 - a0) * r / step) + 1)
    t = np.linspace(a0, a1, n)
    return np.c_[c[0] + r * np.cos(t), c[1] + r * np.sin(t)]


def corrected_R():
    """R with lobe B moved by LOBE_B_SHIFT; the top arc and the right waist arc are re-trimmed to it"""
    R = R0
    cB = np.array(LOBE_B_C)
    onB = np.abs(np.linalg.norm(R - cB, axis=1) - LOBE_R) < 0.03
    iB = np.where(onB)[0]; b0, b1 = iB.min(), iB.max()          # lobe B arc: top cusp .. waist cusp
    onA = np.abs(np.linalg.norm(R - np.array(LOBE_A_C), axis=1) - LOBE_R) < 0.03
    a_end = max(i for i in np.where(onA)[0] if i < b0)          # top-left cusp (end of lobe A)
    cT, rT = fit_circle(R[a_end:b0 + 1])                         # top arc between the lobes
    w_end = b1 + 1
    while R[w_end, 0] < 286.2: w_end += 1                        # right waist arc ends on the straight side
    cW, rW = fit_circle(R[b1:w_end + 1])
    cB2 = cB + np.array(LOBE_B_SHIFT)
    pT = circ_x(cT, rT, cB2, LOBE_R, R[b0])                      # new top cusp
    pW = circ_x(cW, rW, cB2, LOBE_R, R[b1])                      # new waist cusp
    new = np.vstack([R[:a_end + 1],
                     arc(cT, rT, R[a_end], pT, cw=True)[1:],
                     arc(cB2, LOBE_R, pT, pW, cw=True)[1:],
                     arc(cW, rW, pW, R[w_end], cw=True)[1:-1],
                     R[w_end:]])
    info = dict(top_arc=(cT.tolist(), rT), waist_arc=(cW.tolist(), rW), cusp_top=(R[b0].tolist(), pT.tolist()),
                cusp_waist=(R[b1].tolist(), pW.tolist()), lobeB=(cB.tolist(), cB2.tolist()))
    return new, info


def polar(ring, ang):
    """radius of a star-shaped closed ring along the rays at angles ang (from CENTER)"""
    poly = Polygon(ring).segmentize(0.2)
    p = np.array(poly.exterior.coords)[:-1] - CENTER
    th = np.unwrap(np.arctan2(p[:, 1], p[:, 0])); r = np.hypot(p[:, 0], p[:, 1])
    if th[-1] < th[0]: th, r = th[::-1], r[::-1]
    if np.any(np.diff(th) <= 0): raise ValueError("ring is not star-shaped about CENTER")
    t0 = th[0]
    return np.interp((ang - t0) % (2 * math.pi) + t0, np.r_[th, th[0] + 2 * math.pi], np.r_[r, r[0]])


def offset(ring, d):
    if d == 0: return ring
    return np.array(Polygon(ring).buffer(d, join_style="mitre", mitre_limit=20).exterior.coords)[:-1]


def sharp_angles(ring, deg=15):
    p = np.array(Polygon(ring).exterior.coords)[:-1]
    v1 = p - np.roll(p, 1, 0); v2 = np.roll(p, -1, 0) - p
    turn = np.degrees(np.abs(np.arctan2(v1[:, 0] * v2[:, 1] - v1[:, 1] * v2[:, 0], (v1 * v2).sum(1))))
    q = p[turn > deg] - CENTER
    return np.arctan2(q[:, 1], q[:, 0])


def ease(u):
    a = RAMP
    if u <= 0: return 0.0, 0.0
    if u >= 1: return 1.0, 0.0
    if u < a: F, g = u * u / (2 * a), u / a
    elif u <= 1 - a: F, g = a / 2 + (u - a), 1.0
    else: F, g = (1 - a) - (1 - u) ** 2 / (2 * a), (1 - u) / a
    return F / (1 - a), g / (1 - a)


def box_outlines():
    import re
    txt = open(os.path.join(ROOT, "scad", "vmc2_outline.scad")).read()
    m = re.search(r"vmc2_wall_outer\s*=\s*\[(.*?)\];", txt, re.S)
    pts = np.array([[float(a), float(b)] for a, b in re.findall(r"\[([-\d.]+),\s*([-\d.]+)\]", m.group(1))])
    po = Polygon(pts)
    pi = po.buffer(-BOX_WALL, join_style="round", quad_segs=16)
    return np.array(po.exterior.coords)[:-1], np.array(pi.exterior.coords)[:-1]


def build(mode="interface"):
    """mode "interface": standalone part (rectangle wall z 35..50, as VMC3/4)
       mode "frame":     lower part of the box frame (band + loft to the 3 mm box walls, up to FRAME_Z_T + overlap)"""
    if mode == "frame":
        TO, TI = box_outlines(); z_l1, z_top, wall_top = FRAME_Z_T, FRAME_Z_T + FRAME_OVERLAP, BOX_WALL
    else:
        TO, TI = RECT_O, RECT_I; z_l1, z_top, wall_top = Z_L1, Z_TOP, WALL
    R, info = corrected_R()
    rings_xy = {d: offset(R, d) for d in (0.0, WALL, D_IN1, D_IN0, D_OUT1, D_OUT0)}
    extra = np.concatenate([sharp_angles(r) for r in list(rings_xy.values()) + [TO, TI]])
    ang = np.unique(np.round(np.r_[np.linspace(-math.pi, math.pi, N_ANG, endpoint=False), extra], 6))
    ang = ang[np.r_[True, np.diff(ang) > 1e-4]]
    P = {k: polar(v, ang) for k, v in rings_xy.items()}
    rRo, rRi = polar(TO, ang), polar(TI, ang)
    def rd(d): return P[d] if d in P else polar(offset(R, d), ang)

    rings = []                                     # (radius array, z) along the closed profile loop
    rings.append((rd(D_OUT0), 0.0))
    rings.append((rd(D_OUT1), Z_OUT1))
    for k in range(1, N_FIL + 1):                  # fillet: centre (d 5, z 16.8), r 3
        al = math.radians(90 * k / N_FIL)
        rings.append((rd(round(D_OUT1 - FIL_R * math.sin(al), 4)), Z_OUT1 + FIL_R * (1 - math.cos(al))))
    rings.append((P[WALL], Z_L0))
    # loft, outer then inner (normal wall thickness kept >= the end thickness)
    rMo, rMi = P[WALL], P[0.0]
    dth = np.gradient(ang)
    zs = [Z_L0 + (z_l1 - Z_L0) * k / N_LOFT for k in range(N_LOFT + 1)]
    outer, inner, slope_max = [], [], 0.0
    for z in zs:
        F, g = ease((z - Z_L0) / (z_l1 - Z_L0))
        ro = rMo + F * (rRo - rMo)
        w = (rMo - rMi) + F * ((rRo - rRi) - (rMo - rMi))
        drdz = g / (z_l1 - Z_L0) * (rRo - rMo)
        drdth = np.gradient(ro) / dth
        cosb = ro / np.sqrt(ro ** 2 + drdth ** 2)
        s = drdz * cosb
        slope_max = max(slope_max, float(np.max(np.abs(s))))
        # inner face = its own smooth loft (R -> rectangle inner face), pushed inwards only where the wall
        # would be thinner than the end thickness measured square to the sloped surface
        ri_loft = rMi + F * (rRi - rMi)
        w_req = ((rMo - rMi) * (1 - F) + wall_top / cosb * F) * np.sqrt(1 + s ** 2)   # wall square to the surface
        outer.append((ro, z)); inner.append((np.minimum(ri_loft, ro - w_req), z))
    rings += outer[1:]
    rings.append((rRo, z_top)); rings.append((rRi, z_top))
    rings += inner[::-1][:-1]
    rings.append((rMi, Z_L0)); rings.append((P[0.0], Z_SHELF)); rings.append((P[D_IN1], Z_SHELF)); rings.append((P[D_IN0], 0.0))

    n = len(ang)
    V = np.vstack([np.c_[CENTER[0] + r * np.cos(ang), CENTER[1] + r * np.sin(ang), np.full(n, z)] for r, z in rings])
    F_ = []
    nr = len(rings)
    for i in range(nr):
        j = (i + 1) % nr
        for k in range(n):
            k2 = (k + 1) % n
            a, b, c, d = i * n + k, i * n + k2, j * n + k2, j * n + k
            F_ += [(a, b, c), (a, c, d)]
    F_ = np.array(F_)
    # orientation: outward normals = positive volume
    v0, v1, v2 = V[F_[:, 0]], V[F_[:, 1]], V[F_[:, 2]]
    if np.einsum("ij,ij->i", v0, np.cross(v1, v2)).sum() < 0: F_ = F_[:, ::-1]
    body = m3d.Manifold(m3d.Mesh(vert_properties=V.astype(np.float32), tri_verts=F_.astype(np.uint32)))
    if body.status() != m3d.Error.NoError: raise RuntimeError(f"body mesh not manifold: {body.status()}")

    for x0, x1, y0, y1, rr in TABS:
        cs = m3d.CrossSection.square([x1 - x0 - 2 * rr, y1 - y0 - 2 * rr]).translate([x0 + rr, y0 + rr]).offset(rr, m3d.JoinType.Round, circular_segments=24)
        body = body + m3d.Manifold.extrude(cs, TAB_H)
    # vent: trapezoid in x-z, extruded towards -y
    zt = VENT_ZTOP
    trap = [[VENT_X0[0] - 1 * VENT_X0[1], -1], [VENT_X1[0] - 1 * VENT_X1[1], -1],
            [VENT_X1[0] + zt * VENT_X1[1], zt], [VENT_X0[0] + zt * VENT_X0[1], zt]]
    vent = m3d.Manifold.extrude(m3d.CrossSection([trap]), 20).rotate([90, 0, 0]).translate([0, VENT_Y, 0])
    # extrude goes +z = local y after rotate [90,0,0] -> world -y ... make sure it points outwards
    if vent.bounding_box()[1] > VENT_Y + 1: vent = vent.translate([0, 0, 0]).mirror([0, 1, 0]).translate([0, 2 * VENT_Y, 0])
    body = body - vent
    # filled solid inside the OUTER face of the loft (z 18.8 - 1 .. top): used by build_frame.py to keep
    # the OpenSCAD seat chamfers below the transition top from poking out through the sloped wall
    orings = [(outer[0][0], Z_L0 - 1.0)] + outer + [(rRo, z_top + 1.0)]
    Vf = np.vstack([np.c_[CENTER[0] + r * np.cos(ang), CENTER[1] + r * np.sin(ang), np.full(n, z)] for r, z in orings]
                   + [np.array([[CENTER[0], CENTER[1], orings[0][1]], [CENTER[0], CENTER[1], orings[-1][1]]])])
    m_ = len(orings); cb, ct = m_ * n, m_ * n + 1
    Ff = []
    for i in range(m_ - 1):
        for k in range(n):
            k2 = (k + 1) % n; a, b, c, d = i * n + k, i * n + k2, (i + 1) * n + k2, (i + 1) * n + k
            Ff += [(a, b, c), (a, c, d)]
    for k in range(n):
        k2 = (k + 1) % n
        Ff += [(cb, k2, k), (ct, (m_ - 1) * n + k, (m_ - 1) * n + k2)]
    Ff = np.array(Ff)
    v0, v1, v2 = Vf[Ff[:, 0]], Vf[Ff[:, 1]], Vf[Ff[:, 2]]
    if np.einsum("ij,ij->i", v0, np.cross(v1, v2)).sum() < 0: Ff = Ff[:, ::-1]
    fill = m3d.Manifold(m3d.Mesh(vert_properties=Vf.astype(np.float32), tri_verts=Ff.astype(np.uint32)))
    return body, R, info, dict(slope_max=slope_max, n_ang=n, n_rings=nr, outer_fill=fill)


def save_stl(man, fn):
    mesh = man.to_mesh()
    V = np.array(mesh.vert_properties)[:, :3]; T = np.array(mesh.tri_verts)
    tri = V[T]
    nrm = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0]); nrm /= np.linalg.norm(nrm, axis=1)[:, None] + 1e-12
    data = np.zeros(len(T), dtype=[("n", "<f4", 3), ("v", "<f4", (3, 3)), ("a", "<u2")])
    data["n"] = nrm; data["v"] = tri
    with open(fn, "wb") as f:
        f.write(b"vmc_interface_gen".ljust(80, b" ")); f.write(np.uint32(len(T)).tobytes()); f.write(data.tobytes())


if __name__ == "__main__":
    body, R, info, st = build()
    out = os.path.join(ROOT, "stl", "Test", "vmc_interface.stl")
    save_stl(body, out)
    print("interface:", out, "volume %.0f mm3" % body.volume(), "genus", body.genus(), {k: v for k, v in st.items() if k != "outer_fill"})
    print("max loft slope (horizontal per vertical): %.2f = %.1f deg from vertical" % (st["slope_max"], math.degrees(math.atan(st["slope_max"]))))
    print(json.dumps(info))
    np.save(os.path.join(ROOT, "VMC Interface", "R_corrected.npy"), R)
    if "testband" in sys.argv:
        band = body ^ m3d.Manifold.cube([400, 400, TESTBAND_Z]).translate([0, -200, 0])
        save_stl(band, os.path.join(ROOT, "stl", "Test", "vmc_interface_testband.stl"))
        print("test band z 0 ..", TESTBAND_Z, "volume %.0f" % band.volume())
