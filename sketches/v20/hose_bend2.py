import numpy as np
from shapely.geometry import LineString
from hose_bend import env
E = env(105, 220.9, 242.9)
def gap(xc, R, a0):
    best = -99
    for a1 in range(a0, 91, 5):
        th = np.radians(np.linspace(a0, a1, 40))
        q = [(xc - R*(np.cos(th[0]) - np.cos(t)), -51.05 + R*(np.sin(t) - np.sin(th[0]))) for t in th]
        q.append((q[-1][0] - 120*np.sin(th[-1]), q[-1][1] + 120*np.cos(th[-1])))
        best = max(best, LineString(q).distance(E) - 11)
    return best
for R in (40, 50, 66):
    for a0 in (0, 20, 30, 45):
        xs = [x for x in np.arange(66, 30, -.5) if gap(x, R, a0) >= 3]
        x = xs[0] if xs else None
        print("R", R, "entry angle", a0, "largest hose centre x", x, "box left", x and x - 13.8, "overhang", x and round(max(0, 46.27 - (x - 13.8)), 1))
