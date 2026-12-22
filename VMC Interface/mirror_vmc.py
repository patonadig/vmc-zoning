"""VMC3.step -> fixed (solid orientation), fused, mirrored about x = XC -> STEP + STL"""
import sys
from OCP.STEPControl import STEPControl_Reader, STEPControl_Writer, STEPControl_AsIs
from OCP.TopExp import TopExp_Explorer
from OCP.TopAbs import TopAbs_SOLID
from OCP.TopoDS import TopoDS
from OCP.BRepLib import BRepLib
from OCP.BRepAlgoAPI import BRepAlgoAPI_Fuse
from OCP.BRepBuilderAPI import BRepBuilderAPI_Transform
from OCP.ShapeUpgrade import ShapeUpgrade_UnifySameDomain
from OCP.gp import gp_Trsf, gp_Ax2, gp_Pnt, gp_Dir
from OCP.GProp import GProp_GProps
from OCP.BRepGProp import BRepGProp
from OCP.BRepCheck import BRepCheck_Analyzer
from OCP.BRepMesh import BRepMesh_IncrementalMesh
from OCP.StlAPI import StlAPI_Writer
src, XC, out_step, out_stl = sys.argv[1], float(sys.argv[2]), sys.argv[3], sys.argv[4]
r = STEPControl_Reader(); r.ReadFile(src); r.TransferRoots(); s = r.OneShape()
sol = []; e = TopExp_Explorer(s, TopAbs_SOLID)
while e.More():
    so = TopoDS.Solid(e.Current()); BRepLib.OrientClosedSolid_s(so); sol.append(so); e.Next()
def vol(x):
    p = GProp_GProps(); BRepGProp.VolumeProperties_s(x, p); return p.Mass()
fixed = []
for x in sol:
    if vol(x) < 0: x = x.Reversed()          # solid 2 of VMC3.step is inside-out
    print("  solid", round(vol(x)))
    fixed.append(x)
sol = fixed
# fusing drops the upper solid (coincident faces in the z 17..18.9 overlap) -> keep a compound of the 2 solids
from OCP.BRep import BRep_Builder
from OCP.TopoDS import TopoDS_Compound
bb = BRep_Builder(); f = TopoDS_Compound(); bb.MakeCompound(f)
for x in sol: bb.Add(f, x)
print("compound volume", round(vol(f)))
t = gp_Trsf(); t.SetMirror(gp_Ax2(gp_Pnt(XC, 0, 0), gp_Dir(1, 0, 0)))
m = BRepBuilderAPI_Transform(f, t, True).Shape()
print("mirrored volume", round(vol(m)), "valid", BRepCheck_Analyzer(m).IsValid())
w = STEPControl_Writer(); w.Transfer(m, STEPControl_AsIs); w.Write(out_step)
# one STL per solid (each closed); OpenSCAD unions them
from OCP.TopAbs import TopAbs_SOLID as S
e = TopExp_Explorer(m, S); i = 0
while e.More():
    i += 1; x = e.Current(); BRepMesh_IncrementalMesh(x, 0.05, False, 0.2, True)
    sw = StlAPI_Writer(); sw.Write(x, out_stl.replace(".stl", f"_{i}.stl")); print("written", i, round(vol(x))); e.Next()
