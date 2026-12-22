# one-off: put the new ebox block into box.scad, then export the STLs
import os, re, shutil, subprocess
ROOT = "D:/Local_projects/VMC/"
B = ROOT + "scad/box.scad"
TMP = ROOT + "scad/_ebox_block.tmp"
os.makedirs(ROOT + "scad/obsolete", exist_ok=True); os.makedirs(ROOT + "stl/obsolete", exist_ok=True)
if os.path.exists(TMP):
    raw = open(B, newline="").read()
    nl = "\r\n" if "\r\n" in raw else "\n"
    t = raw.replace("\r\n", "\n")
    if not os.path.exists(ROOT + "scad/obsolete/box_before_v24.scad"):
        shutil.copy(B, ROOT + "scad/obsolete/box_before_v24.scad")
        for f in ("box_ebox_tray", "box_ebox_cover", "box_lid"):
            shutil.copy(ROOT + f"stl/{f}.stl", ROOT + f"stl/obsolete/{f}_before_v24.stl")
    a, b = t.index("// ================= ELECTRONICS BOX"), t.index("// ================= HANDLING BRACE")
    t = t[:a] + open(TMP).read() + t[b:]
    if "ebox_hose_test()" not in t[t.index("print layouts"):]:
        t = t.replace('else if (part == "brace") brace_print();', 'else if (part == "ebox_hose_test") ebox_hose_test();\nelse if (part == "brace") brace_print();')
        t = t.replace('"ebox_tray" | "ebox_cover" | "brace"', '"ebox_tray" | "ebox_cover" | "ebox_hose_test" | "brace"')
    t = re.sub(r'"; notches \+Y ".*?\)\);', '"; holes ", eb_boss_xy()));', t, flags=re.S)
    open(B, "w", newline="").write(t.replace("\n", nl))
SC = "C:/Program Files/OpenSCAD/openscad.com"
for part, out in (("ebox_tray", "box_ebox_tray"), ("ebox_cover", "box_ebox_cover"), ("lid", "box_lid"), ("ebox_hose_test", "Test/ebox_hose_test")):
    r = subprocess.run([SC, "-o", ROOT + f"stl/{out}.stl", "-D", f'part="{part}"', B], capture_output=True, text=True)
    print(part, r.returncode, [l for l in r.stderr.splitlines() if re.search("WARN|ERROR|ECHO: \"ebox|Simple|Volumes", l)])
