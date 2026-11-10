import os
import sys

INSPECT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
for folder in ("compare", "report"):
    path = os.path.join(INSPECT, folder)
    if path not in sys.path:
        sys.path.insert(0, path)
