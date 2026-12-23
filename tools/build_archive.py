#!/usr/bin/env python3
# Builds src/archive/pc/mod/FovSentinel.archive with one antialiased padlock atlas per style and the texts of
# localization/*.json, plus FovSentinel.archive.xl that registers those texts with ArchiveXL.
# Usage: build_archive.py [WolvenKit] where WolvenKit is the WolvenKit console folder, WolvenKit.CLI, WolvenKit.CLI.exe
# or WolvenKit.CLI.dll. Without it the WOLVENKIT_CLI environment variable is used. See README.md, section Building.
# Requires Pillow. WolvenKit's own texture import needs DirectXTex, which is missing on Linux,
# so the textures are written uncompressed and only converted from JSON.
# Every part exists in many pixel heights and Hud.reds draws the one matching the on-screen size 1:1.
# Keep SIZES in sync with FovSentinelPadlockSize and STYLES in sync with FovSentinelPadlockStyle.
# The game did not load a 1024x1024 uncompressed texture while 1024x256 works, so each style gets its own texture.

import argparse
import base64
import os
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import PIL
from PIL import Image, ImageChops, ImageDraw, ImageFont

DEPOT_DIR = "fovsentinel"

# ArchiveXL shows en-us for every language without its own file.
FALLBACK_LANGUAGE = "en-us"

# Design units match Hud.reds with a padlock canvas of 88 x 118, the body at 54..118 and a default stroke of 6.
DESIGN_W, DESIGN_H = 88.0, 118.0
SIZES = [16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38, 40, 44, 48, 52, 56, 60, 64, 72, 80, 88, 96, 104, 112, 120, 128]
TEX_W, TEX_H = 1024, 256
PADDING = 2
SUPERSAMPLE = 8
FILL_ALPHA = 0.35

# Order and names must match FovSentinelPadlockStyle, FovSentinelPadlockAtlas and FovSentinelPadlockSolid.
STYLES = {
    "chamfer": dict(body_chamfer=(16, 0, 16, 0), shackle="chamfer"),
    "chamfer_full": dict(body_chamfer=(10, 10, 10, 10), shackle="chamfer"),
    "chamfer_solid": dict(body_chamfer=(16, 0, 16, 0), shackle="chamfer", body="solid"),
    "chamfer_solid_closed": dict(body_chamfer=(16, 0, 16, 0), shackle="chamfer", locked_body="solid"),
    "round": dict(),
    "round_thin": dict(stroke=4),
    "round_bold": dict(stroke=9),
    "round_solid": dict(body="solid"),
    "round_brackets": dict(body="brackets"),
    "round_brackets_closed": dict(body="brackets", locked_body="outline"),
    "round_pill": dict(body_radius=26),
    "square": dict(body_radius=0, shackle="square"),
    "square_soft": dict(body_radius=6, shackle=10),
}


def part_width(height: int) -> int:
    return round(DESIGN_W * height / DESIGN_H)


def shape(size, box, radius=0, chamfer=None, corners=None) -> Image.Image:
    img = Image.new("L", size, 0)
    d = ImageDraw.Draw(img)
    x0, y0, x1, y1 = box
    if chamfer:
        tl, tr, br, bl = chamfer
        d.polygon([(x0 + tl, y0), (x1 - tr, y0), (x1, y0 + tr), (x1, y1 - br), (x1 - br, y1), (x0 + bl, y1), (x0, y1 - bl), (x0, y0 + tl)], fill=255)
    elif radius > 0:
        d.rounded_rectangle([x0, y0, x1 - 1, y1 - 1], radius=radius, fill=255, corners=corners)
    else:
        d.rectangle([x0, y0, x1 - 1, y1 - 1], fill=255)
    return img


# Returns color coverage and alpha. Geometry snaps to whole output pixels per height so straight edges stay crisp.
# The body fill is premultiplied black, so ink needs no separate rectangle behind the image.
def draw_style(spec: dict, locked: bool, height: int) -> tuple[Image.Image, Image.Image]:
    S = SUPERSAMPLE
    k = height / DESIGN_H
    size = (part_width(height) * S, height * S)
    s = max(1, round(spec.get("stroke", 6) * k)) * S
    inset = s * (2 - 2 ** 0.5)

    def p(v):
        return round(v * k) * S

    def r(v):
        return round(v * k * S)

    def ring(box, radius=0, chamfer=None, corners=None, open_bottom=False):
        x0, y0, x1, y1 = box
        inner = (x0 + s, y0 + s, x1 - s, y1 + s if open_bottom else y1 - s)
        inner_chamfer = tuple(max(0, c - inset) if c else 0 for c in chamfer) if chamfer else None
        outer = shape(size, box, radius, chamfer, corners)
        return ImageChops.subtract(outer, shape(size, inner, max(0, radius - s), inner_chamfer, corners)), outer

    # A closed shackle sits 14 units lower and reaches into the body outline. An open one keeps its right leg short.
    top = 14 if locked else 0
    x0, x1 = p(18), p(70)
    body_top = p(54)
    kind = spec.get("shackle", "round")
    radius, chamfer = 0, None
    if kind == "round":
        radius = (x1 - x0) // 2
    elif kind == "chamfer":
        chamfer = (r(14), r(14), 0, 0)
    elif kind != "square":
        radius = r(kind)
    shackle, _ = ring((x0, p(top), x1, body_top + s), radius, chamfer, (True, True, False, False), open_bottom=True)
    if not locked:
        ImageDraw.Draw(shackle).rectangle([(x0 + x1) // 2, p(top + 30), size[0], size[1]], fill=0)

    body_box = (0, body_top, size[0], size[1])
    body_chamfer = tuple(r(c) for c in spec["body_chamfer"]) if "body_chamfer" in spec else None
    body_ring, body_shape = ring(body_box, r(spec.get("body_radius", 11)), body_chamfer)
    mode = spec.get("locked_body", spec.get("body", "outline")) if locked else spec.get("body", "outline")
    if mode == "solid":
        line = ImageChops.lighter(shackle, body_shape)
        fill = Image.new("L", size, 0)
    else:
        if mode == "brackets":
            arm = r(22)
            keep = Image.new("L", size, 255)
            ImageDraw.Draw(keep).rectangle([arm, 0, size[0] - arm - 1, size[1]], fill=0)
            ImageDraw.Draw(keep).rectangle([0, body_top + arm, size[0], size[1] - arm - 1], fill=0)
            ImageDraw.Draw(keep).rectangle([0, 0, size[0], body_top - 1], fill=255)
            body_ring = ImageChops.multiply(body_ring, keep)
        line = ImageChops.lighter(shackle, body_ring)
        fill = body_shape

    w, h = part_width(height), height
    line = line.resize((w, h), Image.BOX)
    fill = fill.resize((w, h), Image.BOX).point(lambda v: round(v * FILL_ALPHA))
    alpha = ImageChops.add(line, ImageChops.multiply(fill, ImageChops.invert(line)))
    return line, alpha


def build_texture(spec: dict) -> tuple[Image.Image, list[dict]]:
    # Shelf packing with the largest sizes first. Each part keeps a transparent border against bilinear bleeding.
    placed = []
    x, y, shelf = PADDING, PADDING, 0
    for height in sorted(SIZES, reverse=True):
        for locked in (True, False):
            color, alpha = draw_style(spec, locked, height)
            if x + color.width + PADDING > TEX_W:
                x, y, shelf = PADDING, y + shelf + 2 * PADDING, 0
            placed.append((f"{'locked' if locked else 'unlocked'}_{height}", color, alpha, x, y))
            x += color.width + 2 * PADDING
            shelf = max(shelf, color.height)
    if y + shelf + PADDING > TEX_H:
        sys.exit(f"SIZES need {y + shelf + PADDING} px height, the texture has {TEX_H}")

    rgb = Image.new("L", (TEX_W, TEX_H), 0)
    alpha = Image.new("L", (TEX_W, TEX_H), 0)
    mappers = []
    for name, c, a, px, py in placed:
        rgb.paste(c, (px, py))
        alpha.paste(a, (px, py))
        mappers.append({
            "$type": "inkTextureAtlasMapper",
            "clippingRectInPixels": {"$type": "Rect", "bottom": 0, "left": 0, "right": 0, "top": 0},
            "clippingRectInUVCoords": {"$type": "RectF", "Bottom": (py + c.height) / TEX_H, "Left": px / TEX_W, "Right": (px + c.width) / TEX_W, "Top": py / TEX_H},
            "partName": {"$type": "CName", "$storage": "string", "$value": name},
        })
    # ink blends textures as premultiplied alpha. White color in transparent pixels showed as a glowing square.
    return Image.merge("RGBA", (rgb, rgb, rgb, alpha)), mappers


def cr2w(root: dict, build_version: int) -> dict:
    return {
        "Header": {"WolvenKitVersion": "9.1.1", "WKitJsonVersion": "0.0.9", "GameVersion": 2310, "DataType": "CR2W"},
        "Data": {"Version": 195, "BuildVersion": build_version, "RootChunk": root, "EmbeddedFiles": []},
    }


# There is no mipchain because ink samples UI textures 1:1 here and downscaled atlas parts looked unacceptable at Full HD.
def texture_json(texture: Image.Image) -> dict:
    data = texture.tobytes()
    root = {
        "$type": "CBitmapTexture",
        "cookingPlatform": "PLATFORM_PC",
        "depth": 1,
        "height": texture.height,
        "histBiasAddCoef": {"$type": "Vector3", "X": 0, "Y": 0, "Z": 0},
        "histBiasMulCoef": {"$type": "Vector3", "X": 1, "Y": 1, "Z": 1},
        "renderResourceBlob": None,
        "renderTextureResource": {
            "$type": "rendRenderTextureResource",
            "renderResourceBlobPC": {
                "HandleId": "0",
                "Data": {
                    "$type": "rendRenderTextureBlobPC",
                    "header": {
                        "$type": "rendRenderTextureBlobHeader",
                        "flags": 1,
                        "histogramData": [],
                        "mipMapInfo": [{
                            "$type": "rendRenderTextureBlobMipMapInfo",
                            "layout": {"$type": "rendRenderTextureBlobMemoryLayout", "rowPitch": texture.width * 4, "slicePitch": len(data)},
                            "placement": {"$type": "rendRenderTextureBlobPlacement", "offset": 0, "size": len(data)},
                        }],
                        "sizeInfo": {"$type": "rendRenderTextureBlobSizeInfo", "depth": 1, "height": texture.height, "width": texture.width},
                        "textureInfo": {
                            "$type": "rendRenderTextureBlobTextureInfo",
                            "dataAlignment": 8,
                            "mipCount": 1,
                            "sliceCount": 1,
                            "sliceSize": len(data),
                            "textureDataSize": len(data),
                            "type": "TEXTYPE_2D",
                        },
                        "version": 2,
                    },
                    "textureData": {"Bytes": base64.b64encode(data).decode("ascii")},
                },
            },
        },
        "setup": {
            "$type": "STextureGroupSetup",
            "allowTextureDowngrade": 0,
            "alphaToCoverageThreshold": 0,
            "compression": "TCM_None",
            "group": "TEXG_Generic_UI",
            "hasMipchain": 0,
            "isGamma": 1,
            "isStreamable": 0,
            "platformMipBiasConsole": 0,
            "platformMipBiasPC": 0,
            "rawFormat": "TRF_TrueColor",
        },
        "width": texture.width,
    }
    return cr2w(root, len(data))


def atlas_json(mappers: list[dict], texture_path: str) -> dict:
    def path(value):
        return {"DepotPath": {"$type": "ResourcePath", "$storage": "string", "$value": value}, "Flags": "Soft"}

    def empty():
        return {"DepotPath": {"$type": "ResourcePath", "$storage": "uint64", "$value": "0"}, "Flags": "Soft"}

    slot = {"$type": "inkTextureSlot", "parts": mappers, "slices": [], "texture": path(texture_path)}
    root = {
        "$type": "inkTextureAtlas",
        "activeTexture": "StaticTexture",
        "cookingPlatform": "PLATFORM_PC",
        "dynamicTexture": empty(),
        "dynamicTextureSlot": {"$type": "inkDynamicTextureSlot", "parts": [], "texture": empty()},
        "isSingleTextureMode": 1,
        "parts": [],
        "slices": [],
        "slots": {"Elements": [slot, json.loads(json.dumps(slot)), json.loads(json.dumps(slot))]},
        "texture": empty(),
        "textureResolution": "UltraHD_3840_2160",
    }
    return cr2w(root, 0)


# Overview of every style in locked and unlocked state for the README, at Full HD, WQHD and UHD widget sizes.
def preview(path: Path) -> None:
    tint = (73, 230, 242)
    heights = [34, 48, 64]
    cell_w = max(part_width(h) for h in heights) * 2 + 24
    font = ImageFont.load_default(size=22)
    names = {name: name.replace("_", " ").title() for name in STYLES}
    label_w = max(round(font.getlength(text)) for text in names.values()) + 36
    rows = []
    for name, spec in STYLES.items():
        row = Image.new("RGBA", (label_w + cell_w * len(heights), max(heights) + 16), (30, 32, 36, 255))
        ImageDraw.Draw(row).text((12, row.height // 2), names[name], fill=(220, 220, 220, 255), font=font, anchor="lm")
        for i, h in enumerate(heights):
            for j, locked in enumerate((True, False)):
                color, alpha = draw_style(spec, locked, h)
                rgb = Image.merge("RGB", [color.point(lambda v, c=c: v * c // 255) for c in tint])
                layer = Image.new("RGBA", row.size, (0, 0, 0, 0))
                layer.paste(Image.merge("RGBA", (*rgb.split(), alpha)), (label_w + i * cell_w + j * (part_width(h) + 8), row.height - h - 8))
                # Premultiplied colors composited as straight alpha make antialiased edges slightly darker here.
                row.alpha_composite(layer)
        rows.append(row)
    out = Image.new("RGBA", (rows[0].width, sum(r.height for r in rows)))
    for i, row in enumerate(rows):
        out.paste(row, (0, i * row.height))
    path.parent.mkdir(parents=True, exist_ok=True)
    out.save(path)


def load_localizations(repo: Path) -> dict[str, dict[str, str]]:
    folder = repo / "localization"
    base = json.loads((folder / f"{FALLBACK_LANGUAGE}.json").read_text(encoding="utf-8"))

    # Every key the scripts use must have an English text, otherwise the game shows the raw key.
    used = set()
    for script in (repo / "src" / "r6" / "scripts").rglob("*.reds"):
        used |= set(re.findall(r'"(FovSentinel-[A-Za-z0-9-]+)"', script.read_text(encoding="utf-8")))
    missing = sorted(used - base.keys())
    if missing:
        sys.exit(f"keys missing in {FALLBACK_LANGUAGE}.json: {', '.join(missing)}")
    unused = sorted(base.keys() - used)
    if unused:
        print(f"warning: keys not used by any script: {', '.join(unused)}")

    languages = {}
    for file in sorted(folder.glob("*.json")):
        texts = json.loads(file.read_text(encoding="utf-8"))
        unknown = sorted(texts.keys() - base.keys())
        if unknown:
            print(f"warning: {file.name} has keys that {FALLBACK_LANGUAGE}.json lacks: {', '.join(unknown)}")
        # Untranslated keys fall back to English, so a partial translation still works.
        languages[file.stem] = {k: texts.get(k, v) for k, v in base.items()}
    return languages


def localization_json(texts: dict[str, str]) -> dict:
    entries = [{
        "$type": "localizationPersistenceOnScreenEntry",
        "femaleVariant": text,
        "maleVariant": "",
        "primaryKey": "0",
        "secondaryKey": key,
    } for key, text in texts.items()]
    root = {
        "$type": "JsonResource",
        "cookingPlatform": "PLATFORM_PC",
        "root": {"HandleId": "0", "Data": {"$type": "localizationPersistenceOnScreenEntries", "entries": entries}},
    }
    return cr2w(root, 0)


def localization_xl(languages: list[str]) -> str:
    lines = ["localization:", "  onscreens:"]
    for language in sorted(languages, key=lambda name: (name != FALLBACK_LANGUAGE, name)):
        lines.append(f"    {language}: {DEPOT_DIR}\\localization\\{language}.json")
    return "\n".join(lines) + "\n"


# Returns the command that starts the WolvenKit console. A .dll runs through the dotnet host.
def find_wolvenkit(given: str | None) -> list[str]:
    value = given or os.environ.get("WOLVENKIT_CLI")
    if not value:
        sys.exit("WolvenKit console not given. Pass its folder or executable or set WOLVENKIT_CLI, see README.md, section Building.")
    path = Path(value).expanduser().resolve()
    if path.is_dir():
        names = ["WolvenKit.CLI.exe", "WolvenKit.CLI.dll"] if os.name == "nt" else ["WolvenKit.CLI", "WolvenKit.CLI.dll"]
        found = next((path / name for name in names if (path / name).is_file()), None)
        if found is None:
            sys.exit(f"no WolvenKit.CLI found in {path}")
        path = found
    if not path.is_file():
        sys.exit(f"WolvenKit console not found: {path}")
    if path.suffix == ".dll":
        dotnet = shutil.which("dotnet")
        if dotnet is None:
            sys.exit("WolvenKit.CLI.dll needs the dotnet command of the .NET runtime")
        return [dotnet, str(path)]
    if os.name != "nt" and not os.access(path, os.X_OK):
        sys.exit(f"{path} is not executable, make it executable with chmod +x \"{path}\"")
    return [str(path)]


def main() -> None:
    parser = argparse.ArgumentParser(description="Builds the FOV Sentinel archive, its ArchiveXL file and the padlock overview.")
    parser.add_argument("wolvenkit", nargs="?", help="WolvenKit console folder or WolvenKit.CLI(.exe/.dll), defaults to WOLVENKIT_CLI")
    args = parser.parse_args()

    if tuple(int(part) for part in PIL.__version__.split(".")[:2]) < (10, 1):
        sys.exit(f"Pillow 10.1 or newer is needed, found {PIL.__version__}. Update it with python3 -m pip install --upgrade pillow")
    cli = find_wolvenkit(args.wolvenkit)
    cwd = Path(cli[-1]).parent
    repo = Path(__file__).resolve().parent.parent

    preview(repo / "docs" / "padlock_styles.png")
    languages = load_localizations(repo)

    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        stage = tmp / "FovSentinel" / DEPOT_DIR
        stage.mkdir(parents=True)
        jsons = {}
        for name, spec in STYLES.items():
            texture, mappers = build_texture(spec)
            # The engine places the first data row at the bottom of the image while atlas UVs count from the top,
            # so the rows are stored flipped. This was confirmed in game and by the vanilla ico_lock placement.
            jsons[f"padlock_{name}.xbm.json"] = texture_json(texture.transpose(Image.Transpose.FLIP_TOP_BOTTOM))
            jsons[f"padlock_{name}.inkatlas.json"] = atlas_json(mappers, f"{DEPOT_DIR}\\padlock_{name}.xbm")
        for language, texts in languages.items():
            jsons[f"localization/{language}.json.json"] = localization_json(texts)
        for name, content in jsons.items():
            src = tmp / "json" / name
            src.parent.mkdir(parents=True, exist_ok=True)
            src.write_text(json.dumps(content, ensure_ascii=False), encoding="utf-8")
            target = stage / Path(name).parent
            target.mkdir(parents=True, exist_ok=True)
            subprocess.run([*cli, "convert", "deserialize", str(src), "-o", str(target)], cwd=cwd, check=True, stdout=subprocess.DEVNULL)
            # WolvenKit reports conversion errors only in its log, the exit code stays 0.
            if not (stage / name.removesuffix(".json")).is_file():
                sys.exit(f"conversion failed: {name}")

        out = repo / "src" / "archive" / "pc" / "mod"
        out.mkdir(parents=True, exist_ok=True)
        subprocess.run([*cli, "pack", str(tmp / "FovSentinel"), "-o", str(tmp)], cwd=cwd, check=True, stdout=subprocess.DEVNULL)
        shutil.copyfile(tmp / "FovSentinel.archive", out / "FovSentinel.archive")
        (out / "FovSentinel.archive.xl").write_text(localization_xl(list(languages)), encoding="utf-8")
        print("written", out / "FovSentinel.archive", "and", out / "FovSentinel.archive.xl")


if __name__ == "__main__":
    main()
