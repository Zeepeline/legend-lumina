#!/usr/bin/env python3
"""Regression checks for visually distinct city-road paving."""

from pathlib import Path
import sys
import unittest

import numpy as np
from PIL import ImageDraw

TOOLS_DIR = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(TOOLS_DIR))

import build_city_ground as city_ground  # noqa: E402
import seam_ground  # noqa: E402


def mean_luminance(pixels: np.ndarray) -> float:
    rgb = pixels.astype(np.float32)
    luminance = rgb[..., 0] * 0.2126 + rgb[..., 1] * 0.7152 + rgb[..., 2] * 0.0722
    return float(np.mean(luminance))


class CityRoadContrastTest(unittest.TestCase):
    def test_light_road_remains_distinct_from_background_paving(self) -> None:
        cobble = city_ground.make_cobble_tile()
        road = city_ground.make_plaza_tile()

        def pave_all(draw: ImageDraw.ImageDraw) -> None:
            draw.rectangle([0, 0, 63, 63], fill=255)

        def pave_road(draw: ImageDraw.ImageDraw) -> None:
            draw.rectangle([16, 16, 47, 47], fill=255)

        output = city_ground.paint_district(
            64,
            64,
            cobble,
            cobble,
            road,
            pave_all,
            pave_road,
        )
        background_luminance = mean_luminance(output[0:16, 0:16])
        road_luminance = mean_luminance(output[20:44, 20:44])

        self.assertGreaterEqual(
            road_luminance - background_luminance,
            45.0,
            "Ubin jalan terang kembali menyatu dengan paving latar kota",
        )

    def test_seam_pipeline_preserves_light_stone_as_paving(self) -> None:
        road = city_ground.make_plaza_tile()
        paving_ratio = float(np.mean(seam_ground.is_dirt(road)))

        self.assertGreaterEqual(
            paving_ratio,
            0.95,
            "Penyambung batas benua salah mengubah paving terang menjadi rumput",
        )


if __name__ == "__main__":
    unittest.main()
