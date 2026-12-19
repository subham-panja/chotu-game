#!/usr/bin/env python3
"""
Independent QA Audit against /rnd/improvement_v1.md.
Checks every quantitative, structural, GLB, shader, scale, skyline,
animation, and GDScript syntax invariant without needing Godot/Blender.
"""
from __future__ import annotations

import json
import os
import re
import struct
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GAME_SCRIPTS = ROOT / "game" / "scripts"
ADDONS_CORE = ROOT / "addons" / "gully_core"
VFX_DIR = ROOT / "game" / "assets" / "vfx"
ASSETS_DIR = ROOT / "assets"

PASS_COUNT = 0
FAIL_COUNT = 0
WARN_COUNT = 0
FAILURES: list[str] = []
WARNINGS: list[str] = []


def check(cond: bool, label: str, detail: str = "") -> None:
    global PASS_COUNT, FAIL_COUNT
    if cond:
        PASS_COUNT += 1
        print(f"  [PASS] {label}")
    else:
        FAIL_COUNT += 1
        msg = f"{label}" + (f" -> {detail}" if detail else "")
        FAILURES.append(msg)
        print(f"  [FAIL] {msg}")


def warn(label: str, detail: str = "") -> None:
    global WARN_COUNT
    WARN_COUNT += 1
    msg = f"{label}" + (f" -> {detail}" if detail else "")
    WARNINGS.append(msg)
    print(f"  [WARN] {msg}")


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def strip_comments(text: str) -> str:
    return "\n".join(line.split("#", 1)[0] for line in text.splitlines())


def extract_func_body(text: str, func_name: str) -> str:
    pat = re.compile(rf"^(?:static\s+)?func {re.escape(func_name)}\s*\([\s\S]*?\)\s*(?:->\s*[^:\n]+)?\s*:", re.MULTILINE)
    m = pat.search(text)
    if not m:
        return ""
    start = m.end()
    next_func = re.search(r"^(?:static\s+)?func\s+\w+\s*\(", text[start:], re.MULTILINE)
    return text[start : start + next_func.start()] if next_func else text[start:]


def extract_static_func_body(text: str, func_name: str) -> str:
    return extract_func_body(text, func_name)


def audit_wall_coverage(stage_runner: str) -> None:
    print("\n=== 1. WALL-VS-VISTA COVERAGE (Stages 01-06, Target <= 30%) ===")
    # Extract all add_tiled_lakhori_walls(self, x0, x1, ...) and add_open_vista_parapet(self, "Name", x0, x1, ...)
    for sid in range(1, 7):
        body = extract_func_body(stage_runner, f"_build_stage_{sid:02d}")
        check(bool(body), f"Found _build_stage_{sid:02d}()")
        wall_spans = []
        for m in re.finditer(
            r'add_tiled_lakhori_walls\(\s*self\s*,\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)',
            body,
        ):
            x0, x1 = float(m.group(1)), float(m.group(2))
            wall_spans.append((min(x0, x1), max(x0, x1)))
        vista_spans = []
        for m in re.finditer(
            r'add_open_vista_parapet\(\s*self\s*,\s*"[^"]+"\s*,\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)',
            body,
        ):
            x0, x1 = float(m.group(1)), float(m.group(2))
            vista_spans.append((min(x0, x1), max(x0, x1)))
        alley_m = 0.0
        for m in re.finditer(
            r'add_z_axis_side_alley\(\s*self\s*,\s*"[^"]+"\s*,\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*,\s*(\d+(?:\.\d+)?)',
            body,
        ):
            alley_m += float(m.group(3))

        def merge_len(spans: list[tuple[float, float]]) -> float:
            if not spans:
                return 0.0
            s = sorted(spans)
            cur0, cur1 = s[0]
            total = 0.0
            for a, b in s[1:]:
                if a <= cur1:
                    cur1 = max(cur1, b)
                else:
                    total += cur1 - cur0
                    cur0, cur1 = a, b
            total += cur1 - cur0
            return total

        wall_m = merge_len(wall_spans)
        vista_m = merge_len(vista_spans) + alley_m
        total_m = wall_m + vista_m
        pct = (wall_m / total_m * 100.0) if total_m > 0 else 100.0
        check(
            pct <= 30.5 and vista_m >= 60.0,
            f"Stage {sid:02d} wall coverage {pct:.1f}% ({wall_m:.1f}m wall / {vista_m:.1f}m open vista+alleys)",
            f"Expected <= 30% wall, got {pct:.1f}% (wall_spans={wall_spans})",
        )
        # Check no overlap between wall_spans and vista_spans
        overlaps = []
        for wa, wb in wall_spans:
            for va, vb in vista_spans:
                ov = min(wb, vb) - max(wa, va)
                if ov > 0.25:
                    overlaps.append(((wa, wb), (va, vb), ov))
        check(
            len(overlaps) == 0,
            f"Stage {sid:02d} zero wall/vista overlaps",
            f"Overlaps: {overlaps}",
        )


def parse_glb(path: Path) -> tuple[dict, bytes]:
    data = path.read_bytes()
    magic, version, length = struct.unpack_from("<4sII", data, 0)
    if magic != b"glTF" or version != 2:
        raise ValueError(f"Invalid GLB header: {magic} v{version}")
    if length != len(data):
        raise ValueError(f"GLB length mismatch: header={length} actual={len(data)}")
    json_len, json_type = struct.unpack_from("<II", data, 12)
    if json_type != 0x4E4F534A:
        raise ValueError("Missing JSON chunk")
    json_raw = data[20 : 20 + json_len]
    gltf = json.loads(json_raw.decode("utf-8"))
    off = 20 + json_len
    bin_len, bin_type = struct.unpack_from("<II", data, off)
    if bin_type != 0x004E4942:
        raise ValueError("Missing BIN chunk")
    bin_data = data[off + 8 : off + 8 + bin_len]
    return gltf, bin_data


def get_glb_tri_count(gltf: dict) -> int:
    total = 0
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            if "indices" in prim:
                acc = gltf["accessors"][prim["indices"]]
                total += acc["count"] // 3
            else:
                acc = gltf["accessors"][prim["attributes"]["POSITION"]]
                total += acc["count"] // 3
    return total


def check_png_valid(png_bytes: bytes) -> tuple[bool, int, int]:
    if png_bytes[:8] != b"\x89PNG\r\n\x1a\n":
        return False, 0, 0
    pos = 8
    w = h = 0
    idat = bytearray()
    seen_end = False
    while pos + 8 <= len(png_bytes):
        clen, ctype = struct.unpack_from(">I4s", png_bytes, pos)
        chunk = png_bytes[pos + 8 : pos + 8 + clen]
        crc_expected = struct.unpack_from(">I", png_bytes, pos + 8 + clen)[0]
        crc_actual = zlib.crc32(ctype + chunk) & 0xFFFFFFFF
        if crc_expected != crc_actual:
            return False, 0, 0
        if ctype == b"IHDR":
            w, h = struct.unpack_from(">II", chunk, 0)
        elif ctype == b"IDAT":
            idat.extend(chunk)
        elif ctype == b"IEND":
            seen_end = True
            break
        pos += 12 + clen
    if not seen_end or not idat:
        return False, w, h
    # Confirm zlib stream decompresses cleanly
    zlib.decompress(bytes(idat))
    return True, w, h


def audit_glbs() -> None:
    print("\n=== 2. REPAIRED GLB INTEGRITY & MARKERS ===")
    targets = [
        (ASSETS_DIR / "parallax" / "px_mughal_cusped_archway_34.glb", "mughal_arch"),
        (ASSETS_DIR / "stage01" / "s01_rat_drain_archway_34.glb", "rat_drain"),
        (ASSETS_DIR / "parallax" / "px_haveli_jharokha_facade_34.glb", "haveli_roof"),
    ]
    for path, kind in targets:
        check(path.exists(), f"{path.name} exists")
        if not path.exists():
            continue
        try:
            gltf, bin_data = parse_glb(path)
            tris = get_glb_tri_count(gltf)
            extras = gltf.get("asset", {}).get("extras", {})
            check(True, f"{path.name} valid GLB2 ({tris} tris, extras={extras})")
            # Verify embedded PNG chunks & CRCs
            for i, img in enumerate(gltf.get("images", [])):
                if "bufferView" in img:
                    bv = gltf["bufferViews"][img["bufferView"]]
                    off = bv.get("byteOffset", 0)
                    blen = bv["byteLength"]
                    ok, w, h = check_png_valid(bin_data[off : off + blen])
                    check(ok, f"{path.name} embedded image[{i}] valid PNG ({w}x{h}, CRC OK)")
            # Verify specific repair expectations
            if kind == "mughal_arch":
                check(tris < 19908 and tris >= 17000, f"mughal archway hollowed (19908 -> {tris} tris)")
                check(bool(extras.get("improvement_v1_hollowed")), "mughal archway marked improvement_v1_hollowed")
            elif kind == "rat_drain":
                check(tris < 20800 and tris >= 20000, f"rat drain archway hollowed (20800 -> {tris} tris)")
                check(bool(extras.get("improvement_v1_hollowed")), "rat drain archway marked improvement_v1_hollowed")
            elif kind == "haveli_roof":
                check(bool(extras.get("improvement_v1_roof_darkened")), "haveli facade marked improvement_v1_roof_darkened")
        except Exception as exc:
            check(False, f"{path.name} parse/verify", str(exc))


def audit_scales() -> None:
    print("\n=== 3. CANONICAL SCALES (Chotu, Enemies & Key Props) ===")
    chotu = read_text(ADDONS_CORE / "actors" / "chotu_controller_25d.gd")
    check(re.search(r"model_target_height\s*:\s*float\s*=\s*0\.90\b", chotu) is not None, "Chotu model_target_height = 0.90")
    check(re.search(r"STAND_HEIGHT\s*:=\s*0\.88\b", chotu) is not None, "Chotu STAND_HEIGHT = 0.88")
    check(re.search(r"CROUCH_HEIGHT\s*:=\s*0\.52\b", chotu) is not None, "Chotu CROUCH_HEIGHT = 0.52")
    check(re.search(r"CAPSULE_RADIUS\s*:=\s*0\.18\b", chotu) is not None, "Chotu CAPSULE_RADIUS = 0.18")
    check(re.search(r"WALK_SPEED\s*:=\s*1\.28\b", chotu) is not None, "Chotu WALK_SPEED = 1.28")
    check(re.search(r"CROUCH_SPEED\s*:=\s*0\.78\b", chotu) is not None, "Chotu CROUCH_SPEED = 0.78")
    check(re.search(r"SPRINT_SPEED\s*:=\s*2\.15\b", chotu) is not None, "Chotu SPRINT_SPEED = 2.15")
    check(re.search(r"JUMP_VELOCITY\s*:=\s*5\.15\b", chotu) is not None, "Chotu JUMP_VELOCITY = 5.15")

    giant = read_text(ADDONS_CORE / "ai" / "giant_brain.gd")
    check(re.search(r"giant_height\s*:\s*float\s*=\s*3\.30\b", giant) is not None, "Giant giant_height = 3.30")

    dog = read_text(ADDONS_CORE / "ai" / "dog_stalker.gd")
    check(re.search(r",\s*0\.80\s*,", dog) is not None and "1.58" not in dog, "Dog rescaled to 0.80m (no 1.58)")

    cat = read_text(ADDONS_CORE / "ai" / "alley_cat.gd")
    check(re.search(r"model_height\s*:\s*float\s*=\s*0\.38\b", cat) is not None, "Alley Cat model_height = 0.38")

    crow = read_text(ADDONS_CORE / "ai" / "crow_sentry.gd")
    check(re.search(r",\s*0\.38\s*,", crow) is not None and "0.94" not in crow, "Crow rescaled to 0.38m (no 0.94)")

    bandar = read_text(ADDONS_CORE / "ai" / "rooftop_bandar.gd")
    check(re.search(r",\s*0\.62\s*,", bandar) is not None and "0.92" not in bandar, "Bandar rescaled to 0.62m (no 0.92)")

    pigeon = strip_comments(read_text(ADDONS_CORE / "ai" / "pigeon_flock.gd"))
    check(re.search(r",\s*0\.26\s*,", pigeon) is not None and "0.58" not in pigeon.replace('"roughness": 0.58', ""), "Pigeon rescaled to 0.26m (no 0.58 height)")

    rat = read_text(ADDONS_CORE / "ai" / "rat_swarm.gd")
    check("0.13" in rat and "0.18" in rat, "Rat Swarm unit_height in 0.13-0.18m")

    sr = read_text(GAME_SCRIPTS / "stage_runner.gd")
    s1 = strip_comments(extract_func_body(sr, "_build_stage_01"))
    s2 = strip_comments(extract_func_body(sr, "_build_stage_02"))
    s3 = strip_comments(extract_func_body(sr, "_build_stage_03"))
    s4 = strip_comments(extract_func_body(sr, "_build_stage_04"))
    s5 = strip_comments(extract_func_body(sr, "_build_stage_05"))
    s6 = strip_comments(extract_func_body(sr, "_build_stage_06"))
    diorama = strip_comments(extract_func_body(sr, "_build_stage01_diorama"))

    check("1.75" in s1 and "2.45" in s1 and "0.36" in s1 and bool(re.search(r"PX_HAVELI_DOOR,\s*2\.28", sr)), "Stage 01 canonical prop heights (Auto 1.75, Paan 2.45, Diya 0.36, Door 2.28)")
    check("3.30" in s1 and "3.35" in s2 and "3.40" in s3, "Giants canonical heights (S1 3.30, S2 3.35, S3 3.40)")
    check("1.75" in s2 and "0.88" in s2 and "1.55" in s2 and "2.45" in s2, "Stage 02 canonical prop heights (Auto 1.75, Tires 0.88, Shell 1.55, Kiosk 2.45)")
    check("0.62" in s3 and "0.75" in s3 and "1.35" in s3 and "1.18" in s3 and "0.78" in s3, "Stage 03 canonical prop heights (Jars 0.62, Angithi 0.75, Samovar 1.35, Alcove 1.18, Tumblers 0.78)")
    check("1.10" in s4 and "0.72" in s4 and "1.05" in s4 and "2.55" in s4 and "0.68" in s4, "Stage 04 canonical prop heights (Sign 1.10, Sack 0.72, Cauldron 1.05, Shelf 2.55, Scale 0.68)")
    check("0.92" in s5 and "1.52" in s5 and "0.72" in s5, "Stage 05 canonical prop heights (Treadle 0.92, Mannequin 1.52, Trunk 0.72)")
    m_bike = re.search(r"bike_climb,\s*S06_BICYCLE_LADDER,\s*(\d+(?:\.\d+)?)", s6)
    check(m_bike is not None and float(m_bike.group(1)) == 1.30, f"Stage 06 RoadsterBicycleLadder rescaled to 1.30m (got {m_bike.group(1) if m_bike else None})")
    check("0.68" in s6 and "0.78" in s6, "Stage 06 JunctionBox 0.68m & ACUnitLedge 0.78m")


def audit_structural_fixes(sr: str, gsf: str) -> None:
    print("\n=== 4. STAGE 01-06 STRUCTURAL FIXES ===")
    s1 = extract_func_body(sr, "_build_stage_01")
    s3 = extract_func_body(sr, "_build_stage_03")
    s4 = extract_func_body(sr, "_build_stage_04")
    s6 = extract_func_body(sr, "_build_stage_06")

    # Stage 01
    for forbidden in ["GutterGap_01", "FloorStormGrate_DiyaLane", "StormGrate_GutterWall", "LeftStormGrate", "RightExitStormGrate"]:
        check(f'"{forbidden}"' not in s1, f"Stage 01 removed {forbidden}")
    check('"skip_doors": true' in s1, "Stage 01 bay [7.4..13.5] skips duplicate RecessedHaveliDoor")
    check("WalkFloor_01A" in s1 and "111.5" in s1, "Stage 01 continuous WalkFloor_01A spans street")
    rickshaw_block = re.search(r'Stage01_RickshawShell[\s\S]{0,320}', s1)
    check(
        rickshaw_block is not None and '"ground_at_floor": true' in rickshaw_block.group(0) and '"add_support_piers": false' in rickshaw_block.group(0),
        "Stage 01 Stage01_RickshawShell grounded with add_support_piers: false",
    )
    check("flooded storm gutter" not in s1, "Stage 01 tutorial copy updated off removed storm gutter")

    # Factory wall door/pipe rules + Z-alley gutter strip removal
    wall_fn = extract_static_func_body(gsf, "add_tiled_lakhori_walls")
    check('opts.get("skip_doors"' in wall_fn and "2.28" in wall_fn and "not s01_hero" in wall_fn, "add_tiled_lakhori_walls honors skip_doors, 2.28m door, skips WallDrainPipe on S01 hero")
    zalley_fn = extract_static_func_body(gsf, "add_z_axis_side_alley")
    check("ZAlleyWetGutterChannel" not in zalley_fn and "ZAlleyGutterCurb" not in zalley_fn, "add_z_axis_side_alley removed ZAlleyWetGutterChannel & curbs")

    # Stage 03 tabletop fix
    deck_fn = extract_static_func_body(gsf, "add_tiled_deck_glb")
    check("s03_chai_stall_counter" in deck_fn and "-0.10" in deck_fn and "-0.235" not in deck_fn, "add_tiled_deck_glb preserves s03_chai_stall_counter tabletop (clip_max_y = -0.10)")
    has_cc = bool(re.search(r'"ChaiCounterDeck"[\s\S]{0,160}-0\.10', s3))
    has_ce = bool(re.search(r'"ChaiExitLanding"[\s\S]{0,160}-0\.10', s3))
    check(has_cc and has_ce, "Stage 03 ChaiCounterDeck & ChaiExitLanding use clip_max_y = -0.10")

    # Stage 04 continuous marble deck (no Kadhai floor cutouts)
    check("KadhaiHearthHazard" not in s4, "Stage 04 removed KadhaiHearthHazard floor cutouts")
    check("SpiceEntryFloor" in s4 and "472" in s4, "Stage 04 continuous SpiceEntryFloor spans stage")

    # Stage 06 grounded facades, continuous WireBaseFloor, support bases
    check("S06_FacadeBasePillar" in s6, "Stage 06 S06_FacadeBasePillar grounds upper facades")
    check("WireBaseFloor" in s6 and "714" in s6, "Stage 06 WireBaseFloor spans entire stage (588..714)")
    check("TinRoofLedge_SupportBase" in s6 and "JharokhaBalcony_SupportBase" in s6, "Stage 06 TinRoofLedge & JharokhaBalcony grounded to floor")

    # Grounded Haveli beacon support
    beacon_fn = extract_static_func_body(gsf, "add_haveli_beacon_landmark")
    check("BeaconSupportHaveli" in beacon_fn or "px_haveli_jharokha_facade_34" in beacon_fn, "add_haveli_beacon_landmark anchored on grounded Haveli facade")
    # Dark stone foundation aprons
    cobble_fn = extract_static_func_body(gsf, "add_tiled_cobble_floor")
    check("3.60" in cobble_fn, "add_tiled_cobble_floor deepened dark stone foundation apron (3.60m)")


def audit_skyline_and_parallax(sr: str, gsf: str) -> None:
    print("\n=== 5. SKYLINE DIVERSITY, LAMPS, MOON, CLOUDS & VFX ===")
    # Check unique stage_seed 1..6 across stages
    seeds = set()
    moon_xs = set()
    clock_xs = set()
    for sid in range(1, 7):
        body = extract_func_body(sr, f"_build_stage_{sid:02d}")
        ms = re.search(r'"stage_seed"\s*:\s*(\d+)', body)
        if ms:
            seeds.add(int(ms.group(1)))
        mm = re.search(r'"moon_x"\s*:\s*(-?\d+(?:\.\d+)?)', body)
        if mm:
            moon_xs.add(float(mm.group(1)))
        mc = re.search(r'"clocktower_x"\s*:\s*(-?\d+(?:\.\d+)?)', body)
        if mc:
            clock_xs.add(float(mc.group(1)))
    check(len(seeds) >= 5, f"Unique skyline stage_seed across Stages 01-06 ({sorted(seeds)})")
    check(len(moon_xs) >= 5, f"Unique moon_x positions across Stages 01-06 ({sorted(moon_xs)})")
    check(len(clock_xs) >= 5, f"Unique clocktower_x positions across Stages 01-06 ({sorted(clock_xs)})")

    sky_fn = extract_static_func_body(gsf, "add_distant_old_delhi_skyline")
    check("FarCityGroundStrip" in sky_fn, "Continuous FarCityGroundStrip present in skyline")
    check("moon_disc.gdshader" in sky_fn, "Skyline wires procedural moon_disc.gdshader")
    check("MonsoonMoonHalo" not in sky_fn, "Bull's-eye MonsoonMoonHalo removed")
    check("MonsoonStormCloud" in sky_fn and "cloud_mode" in sky_fn, "Skyline wires visible drifting MonsoonStormCloud bands")
    check("16.5" in sky_fn, "Clocktower height calibrated to 16.5m")

    # Foreground framing & lamps & exit portal
    fg_fn = extract_static_func_body(gsf, "add_foreground_parallax_framing")
    check("FgUtilityPole" not in fg_fn, "Center-lens-cutting FgUtilityPole removed")
    check("FgLowParapetCurb" in fg_fn, "Grounded FgLowParapetCurb enabled across stages")
    dress_fn = extract_static_func_body(gsf, "add_alley_atmosphere_dressing")
    check("FgArchJamb" not in dress_fn.replace("# Hardcoded FgArchJamb/FgArchEave", "") or "BoxMesh" not in dress_fn, "Hardcoded FgArchJamb/FgArchEave BoxMesh pillars removed")

    lamp_fn = extract_static_func_body(gsf, "add_warm_lantern")
    check(
        "px_mid_colonial_streetlamp_34.glb" in lamp_fn or "PX_COL_STREETLAMP" in lamp_fn or "PX_HANG_LANTERN_HOOK" in lamp_fn,
        "Lampposts KEPT and upgraded to real GLB fixtures in add_warm_lantern()",
    )
    check("pos.y - 0.12" in lamp_fn, "Volumetric lamp cones clamped above floor (pos.y - 0.12)")

    exit_fn = extract_static_func_body(gsf, "add_exit_portal")
    check("px_recessed_wooden_haveli_door_34" in exit_fn or "PX_WOOD_DOOR" in exit_fn, "add_exit_portal uses backlit wooden Haveli doorway GLB")

    # Shaders & rain rig & camera DOF
    moon_shader = VFX_DIR / "moon_disc.gdshader"
    check(moon_shader.exists(), "moon_disc.gdshader exists")
    mist_shader_path = VFX_DIR / "monsoon_mist_layer.gdshader"
    check(mist_shader_path.exists(), "monsoon_mist_layer.gdshader exists")
    if mist_shader_path.exists():
        ms_txt = read_text(mist_shader_path)
        check("cloud_mode" in ms_txt and "0.28, 0.38, 0.56" in ms_txt, "monsoon_mist_layer.gdshader has moonlit silver-blue cloud rim highlights")

    rain_rig = read_text(ADDONS_CORE / "core" / "monsoon_rain_rig.gd")
    check("monsoon_mist.gdshader" not in rain_rig, "monsoon_rain_rig.gd no longer references missing monsoon_mist.gdshader")
    check("monsoon_mist_layer.gdshader" in rain_rig, "monsoon_rain_rig.gd loads existing monsoon_mist_layer.gdshader")
    check(
        "foot_ripple_pos" in rain_rig and "foot_ripple_time" in rain_rig and "foot_ripple_strength" in rain_rig,
        "monsoon_rain_rig.gd pushes foot_ripple_pos/time/strength matching wet_walkway_water.gdshader",
    )
    check("ripple_world_pos" not in rain_rig, "monsoon_rain_rig.gd removed mismatched ripple_world_pos")

    wet_shader = read_text(VFX_DIR / "wet_walkway_water.gdshader")
    check(
        "foot_ripple_pos" in wet_shader and "foot_ripple_time" in wet_shader and "foot_ripple_strength" in wet_shader,
        "wet_walkway_water.gdshader declares foot_ripple_pos/time/strength",
    )

    cam = read_text(ADDONS_CORE / "core" / "camera_director_25d.gd")
    m_dof = re.search(r"dof_blur_amount\s*=\s*(\d+(?:\.\d+)?)", cam)
    m_near = re.search(r"dof_blur_near_distance\s*=\s*(\d+(?:\.\d+)?)", cam)
    check(m_dof is not None and float(m_dof.group(1)) >= 0.06, f"Camera dof_blur_amount >= 0.06 ({m_dof.group(1) if m_dof else None})")
    check(m_near is not None and float(m_near.group(1)) >= 3.2, f"Camera dof_blur_near_distance >= 3.2 ({m_near.group(1) if m_near else None})")


def check_delimiters(path: Path) -> tuple[bool, str]:
    txt = read_text(path)
    stack: list[tuple[str, int]] = []
    pairs = {")": "(", "]": "[", "}": "{"}
    is_gd = path.suffix == ".gd"
    in_str: str | None = None
    in_block_comment = False
    i = 0
    line = 1
    n = len(txt)
    while i < n:
        ch = txt[i]
        nxt = txt[i : i + 2]
        if ch == "\n":
            line += 1
            i += 1
            continue
        if in_block_comment:
            if nxt == "*/":
                in_block_comment = False
                i += 2
                continue
            i += 1
            continue
        if in_str:
            if ch == "\\":
                i += 2
                continue
            if len(in_str) == 3 and txt[i : i + 3] == in_str:
                in_str = None
                i += 3
                continue
            if len(in_str) == 1 and ch == in_str:
                in_str = None
                i += 1
                continue
            i += 1
            continue
        # comments
        if is_gd and ch == "#":
            j = txt.find("\n", i)
            i = n if j < 0 else j
            continue
        if not is_gd and nxt == "//":
            j = txt.find("\n", i)
            i = n if j < 0 else j
            continue
        if not is_gd and nxt == "/*":
            in_block_comment = True
            i += 2
            continue
        # strings
        if is_gd and txt[i : i + 3] in ('"""', "'''"):
            in_str = txt[i : i + 3]
            i += 3
            continue
        if ch in ('"', "'"):
            in_str = ch
            i += 1
            continue
        if ch in "([{":
            stack.append((ch, line))
        elif ch in ")]}":
            if not stack or stack[-1][0] != pairs[ch]:
                return False, f"Unmatched '{ch}' at line {line}"
            stack.pop()
        i += 1
    if in_str:
        return False, f"Unclosed string literal starting quote {in_str}"
    if in_block_comment:
        return False, "Unclosed /* block comment"
    if stack:
        return False, f"Unclosed '{stack[-1][0]}' opened at line {stack[-1][1]}"
    return True, "OK"


def audit_syntax() -> None:
    print("\n=== 6. SYNTAX / DELIMITER INTEGRITY ACROSS ALL EDITED FILES ===")
    files = [
        GAME_SCRIPTS / "stage_runner.gd",
        GAME_SCRIPTS / "graybox_stage_factory.gd",
        ADDONS_CORE / "actors" / "chotu_controller_25d.gd",
        ADDONS_CORE / "actors" / "chotu_procedural_animator.gd",
        ADDONS_CORE / "ai" / "giant_brain.gd",
        ADDONS_CORE / "ai" / "dog_stalker.gd",
        ADDONS_CORE / "ai" / "alley_cat.gd",
        ADDONS_CORE / "ai" / "crow_sentry.gd",
        ADDONS_CORE / "ai" / "rooftop_bandar.gd",
        ADDONS_CORE / "ai" / "pigeon_flock.gd",
        ADDONS_CORE / "ai" / "rat_swarm.gd",
        ADDONS_CORE / "core" / "monsoon_rain_rig.gd",
        ADDONS_CORE / "core" / "camera_director_25d.gd",
        VFX_DIR / "moon_disc.gdshader",
        VFX_DIR / "monsoon_mist_layer.gdshader",
        VFX_DIR / "wet_walkway_water.gdshader",
    ]
    for f in files:
        ok, msg = check_delimiters(f)
        check(ok, f"Delimiter & quote balance: {f.relative_to(ROOT)}", msg)


def main() -> int:
    print("Chotu Gully — Independent QA Audit (improvement_v1.md)")
    sr = read_text(GAME_SCRIPTS / "stage_runner.gd")
    gsf = read_text(GAME_SCRIPTS / "graybox_stage_factory.gd")

    audit_wall_coverage(sr)
    audit_glbs()
    audit_scales()
    audit_structural_fixes(sr, gsf)
    audit_skyline_and_parallax(sr, gsf)
    audit_syntax()

    print("\n============================================================")
    print(f"SUMMARY: {PASS_COUNT} PASSED, {FAIL_COUNT} FAILED, {WARN_COUNT} WARNINGS")
    if FAILURES:
        print("\nFAILED CHECKS:")
        for item in FAILURES:
            print(f"  - {item}")
    if WARNINGS:
        print("\nWARNINGS:")
        for item in WARNINGS:
            print(f"  - {item}")
    print("============================================================")
    return 1 if FAIL_COUNT else 0


if __name__ == "__main__":
    sys.exit(main())
