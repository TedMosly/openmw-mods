# usage: grab.py <outdir> <max_seconds>   Tails openmw.log; on "SHOT <name>" waits 0.7 s and saves <name>.png of the OpenMW X11 window.
import os
import sys
import time

from PIL import Image
from Xlib import X, display

out = sys.argv[1]
limit = float(sys.argv[2])
os.makedirs(out, exist_ok=True)
log = os.environ.get("WF_LOG") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "openmw.log")
d = display.Display()


def find(w):
    try:
        name = w.get_wm_name()
        if name and "OpenMW" in str(name) and w.get_geometry().width > 300:
            return w
        for c in w.query_tree().children:
            r = find(c)
            if r:
                return r
    except Exception:
        pass
    return None


def grab(name):
    w = find(d.screen().root)
    if not w:
        print("no window", name, flush=True)
        return
    g = w.get_geometry()
    if g.x != 0 or g.y != 0:
        # no window manager on the private X server: SDL centres the window, which can leave it partly off-screen
        w.configure(x=0, y=0)
        d.sync()
        time.sleep(0.5)
        g = w.get_geometry()
    try:
        raw = w.get_image(0, 0, g.width, g.height, X.ZPixmap, 0xFFFFFFFF)
    except Exception:
        # BadMatch on some Xwayland setups (window larger than/partly outside the screen): crop the root window instead
        root = d.screen().root
        c = w.translate_coords(root, 0, 0)
        x0, y0 = max(0, -c.x), max(0, -c.y)
        sw, sh = d.screen().width_in_pixels, d.screen().height_in_pixels
        g = type("G", (), {"width": min(g.width, sw - x0), "height": min(g.height, sh - y0)})
        raw = root.get_image(x0, y0, g.width, g.height, X.ZPixmap, 0xFFFFFFFF)
    Image.frombytes("RGB", (g.width, g.height), raw.data, "raw", "BGRX").save(f"{out}/{name}.png")
    print("saved", name, g.width, g.height, flush=True)


t0 = time.time()
pos = 0
seen = set()
while time.time() - t0 < limit:
    try:
        with open(log, "rb") as f:
            f.seek(pos)
            data = f.read()
            pos += len(data)
    except FileNotFoundError:
        time.sleep(0.3)
        continue
    for line in data.decode("utf8", "replace").splitlines():
        if "SHOT " in line:
            name = line.split("SHOT ", 1)[1].strip().split()[0]
            print("seen", name, line[1:13], time.strftime("%H:%M:%S"), flush=True)
            time.sleep(0.7)
            try:
                grab(name)
            except Exception as e:
                print("err", name, e, flush=True)
    time.sleep(0.2)
