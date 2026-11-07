"""Pixel grid of the side-view duel, read from the game configuration so the painters follow it.

The value comes from data/balance/effects_config.tres when it overrides units_per_pixel, otherwise
from the default in data/balance/effects_config.gd. Top-down modes keep their own grid and do not use this.
"""
import os
import re

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
VALUE = re.compile(r"units_per_pixel\s*(?::\s*float)?\s*=\s*([0-9.]+)")


def units_per_pixel():
    for path in ("data/balance/effects_config.tres", "data/balance/effects_config.gd"):
        with open(os.path.join(ROOT, path), encoding="utf-8") as handle:
            match = VALUE.search(handle.read())
        if match:
            return float(match.group(1))
    raise ValueError("units_per_pixel not found")


def pixels_per_unit():
    return 1.0 / units_per_pixel()


def snap(value):
    step = units_per_pixel()
    return round(round(value / step) * step, 4)
