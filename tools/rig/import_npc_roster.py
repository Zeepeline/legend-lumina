"""Potong lembar NPC delapan arah ke rig yang sudah digunakan game."""
import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image

import cut_character


def sprites_from_sheet(path):
    image = Image.open(path).convert("RGB")
    width, height = image.size
    sprites = []
    for index in range(5):
        col, row = index % 4, index // 4
        box = (round(col * width / 4), round(row * height / 2),
               round((col + 1) * width / 4), round((row + 1) * height / 2))
        pixels = np.array(image.crop(box))
        green = pixels[:, :, 1].astype(int) - np.maximum(
            pixels[:, :, 0], pixels[:, :, 2]).astype(int) > 45
        rgba = np.dstack((pixels, np.where(green, 0, 255).astype(np.uint8)))
        sprite = Image.fromarray(rgba)
        sprite = sprite.crop(sprite.getbbox())
        sprite = sprite.resize((round(sprite.width * 42 / sprite.height), 42), Image.Resampling.NEAREST)
        sprites.append(cut_character.tidy(np.array(sprite), 45))
    return sprites


def build(name):
    source = Path("tools/rig/chars") / name
    output = Path("godot/assets/rig") / name
    sprites = sprites_from_sheet(source / "ref.png")
    config = {"ref": str(source / "ref.png"), "out": str(output),
              "head_center_above_torso": 21, "dirs": {}}
    for index, direction in enumerate(cut_character.DIRS):
        sprite_path = source / (direction + ".png")
        Image.fromarray(sprites[index]).save(sprite_path)
        width = sprites[index].shape[1]
        center = width // 2
        arm_width = max(3, round(width * .23))
        side = direction == "W"
        if side:
            arm_front = [[center - 2, center + 2, 19, 32]]
            arm_back = arm_front
            leg_front = [[center - 3, width - 1, 32, 41]]
            leg_back = leg_front
        else:
            shoulders = np.nonzero(sprites[index][20:23, :, 3].any(axis=0))[0]
            left_end = max(arm_width - 1, int(shoulders.min()))
            right_start = min(width - arm_width, int(shoulders.max()))
            arm_back = [[0, left_end, 19, 32]]
            arm_front = [[right_start, width - 1, 19, 32]]
            leg_back = [[0, center - 1, 32, 41]]
            leg_front = [[center, width - 1, 32, 41]]
        config["dirs"][direction] = {
            "sprite": str(sprite_path), "head": 18, "elbow": 26,
            "arm_f": arm_front, "arm_b": arm_back,
            "leg_f": leg_front, "leg_b": leg_back, "mirror_back": side,
        }
    (source / "config.json").write_text(json.dumps(config, indent=2) + "\n")
    cut_character.main(name)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("names", nargs="+")
    args = parser.parse_args()
    for name in args.names:
        build(name)
