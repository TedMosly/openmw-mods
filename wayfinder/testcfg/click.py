"""Send a timed sequence of clicks to the isolated OpenMW test display."""

# usage: click.py <x> <y> <delay_seconds> [<delay>...]   TEST ONLY: left-click at (x,y) on the private X
# server (:99) after each delay
# (dismisses the new-game tutorial message box so screenshots are clean).
import sys
import time

from Xlib import X, display
from Xlib.ext import xtest

x, y = int(sys.argv[1]), int(sys.argv[2])
d = display.Display()
t0 = time.time()
for s in sys.argv[3:]:
    wait = float(s) - (time.time() - t0)
    if wait > 0:
        time.sleep(wait)
    xtest.fake_input(d, X.MotionNotify, x=x, y=y)
    d.sync()
    time.sleep(0.15)
    xtest.fake_input(d, X.ButtonPress, 1)
    d.sync()
    time.sleep(0.1)
    xtest.fake_input(d, X.ButtonRelease, 1)
    d.sync()
    sys.stdout.write(f"clicked at {s}" + "\n")
    sys.stdout.flush()
