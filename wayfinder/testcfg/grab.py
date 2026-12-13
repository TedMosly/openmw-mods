"""Capture the OpenMW window when the test harness requests a screenshot."""

# usage: grab.py <outdir> <max_seconds>   Tails openmw.log; on "SHOT <name>" waits 0.7 s and saves
# <name>.png of the OpenMW X11 window.
from __future__ import annotations

import os
import sys
import time
from pathlib import Path
from typing import TYPE_CHECKING

from PIL import Image
from Xlib import X, display, error

if TYPE_CHECKING:
    from Xlib.xobject.drawable import Window

MIN_WINDOW_WIDTH = 300

out = sys.argv[1]
limit = float(sys.argv[2])
Path(out).mkdir(parents=True, exist_ok=True)
log = os.environ.get("WF_LOG") or Path(Path(__file__).resolve().parent) / "openmw.log"
d = display.Display()


def find(w: Window) -> Window | None:
    """Find the OpenMW window in the X11 window tree."""
    try:
        name = w.get_wm_name()
        if name and "OpenMW" in str(name) and w.get_geometry().width > MIN_WINDOW_WIDTH:
            return w
        for c in w.query_tree().children:
            r = find(c)
            if r:
                return r
    except error.BadWindow:
        return None
    return None


def grab(name: str) -> None:
    """Capture the game window under the requested name."""
    w = find(d.screen().root)
    if not w:
        sys.stdout.write(" ".join(["no window", str(name)]) + "\n")
        sys.stdout.flush()
        return
    g = w.get_geometry()
    if g.x != 0 or g.y != 0:
        # no window manager on the private X server: SDL centres the window, which can leave it partly
        # off-screen
        w.configure(x=0, y=0)
        d.sync()
        time.sleep(0.5)
        g = w.get_geometry()
    try:
        raw = w.get_image(0, 0, g.width, g.height, X.ZPixmap, 0xFFFFFFFF)
    except error.BadMatch:
        # BadMatch on some Xwayland setups (window larger than/partly outside the screen): crop the root
        # window instead
        root = d.screen().root
        c = w.translate_coords(root, 0, 0)
        x0, y0 = max(0, -c.x), max(0, -c.y)
        sw, sh = d.screen().width_in_pixels, d.screen().height_in_pixels
        g = type("G", (), {"width": min(g.width, sw - x0), "height": min(g.height, sh - y0)})
        raw = root.get_image(x0, y0, g.width, g.height, X.ZPixmap, 0xFFFFFFFF)
    Image.frombytes("RGB", (g.width, g.height), raw.data, "raw", "BGRX").save(f"{out}/{name}.png")
    sys.stdout.write(" ".join(["saved", str(name), str(g.width), str(g.height)]) + "\n")
    sys.stdout.flush()


t0 = time.time()
pos = 0
seen = set()
while time.time() - t0 < limit:
    try:
        with Path(log).open("rb") as f:
            f.seek(pos)
            data = f.read()
            pos += len(data)
    except FileNotFoundError:
        time.sleep(0.3)
        continue
    for line in data.decode("utf8", "replace").splitlines():
        if "SHOT " in line:
            name = line.split("SHOT ", 1)[1].strip().split()[0]
            sys.stdout.write(
                " ".join(["seen", str(name), str(line[1:13]), str(time.strftime("%H:%M:%S"))]) + "\n"
            )
            sys.stdout.flush()
            time.sleep(0.7)
            try:
                grab(name)
            except (error.XError, OSError, ValueError) as e:
                sys.stdout.write(" ".join(["err", str(name), str(e)]) + "\n")
                sys.stdout.flush()
    time.sleep(0.2)
