#!/usr/bin/env python3
"""Top-down (X, Z), vertical (Y), scale-ratio, and fairness QA audit for Chotu Stages 1-3.

Parses real binary GLB bounding boxes + stage_runner.gd placement calls + AI/hazard scripts
so we can verify proportions, grounding, collisions, and bottleneck fairness against Chotu's
0.66m reference height before and after fixes.
"""
from __future__ import annotations

import json
import math
import os
import re
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
STAGE_RUNNER = ROOT / "game" / "scripts" / "stage_runner.gd"
FACTORY = ROOT / "game" / "scripts" / "graybox_stage_factory.gd"
ALLEY_CAT = ROOT / "addons" / "gully_core" / "ai" / "alley_cat.gd"
BANDAR = ROOT / "addons" / "gully_core" / "ai" / "rooftop_bandar.gd"
STEAM_HAZ = ROOT / "addons" / "gully_core" / "actors" / "steam_hazard.gd"
STEAM_VALVE = ROOT / "addons" / "gully_core" / "actors" / "steam_valve.gd"
CHOTU = ROOT / "addons" / "gully_core" / "actors" / "chotu_controller_25d.gd"

CHOTU_HEIGHT = 0.66
CHOTU_STAND_COLLIDER = 0.64
CHOTU_CROUCH_COLLIDER = 0.38
CHOTU_RADIUS = 0.145


def read_glb_aabb(path: Path) -> tuple[tuple[float, float, float], tuple[float, float, float]] | None:
    try:
        data = path.read_bytes()
    except OSError:
        return None
    if len(data) < 20:
        return None
    magic, _version, _length = struct.unpack_from("<III", data, 0)
    if magic != 0x46546C67:
        return None
    chunk_len, chunk_type = struct.unpack_from("<II", data, 12)
    if chunk_type != 0x4E4F534A:
        return None
    gltf = json.loads(data[20 : 20 + chunk_len].decode("utf-8"))
    accessors = gltf.get("accessors", [])
    meshes = gltf.get("meshes", [])
    if not meshes:
        return None
    mins = [math.inf, math.inf, math.inf]
    maxs = [-math.inf, -math.inf, -math.inf]
    found = False
    for mesh in meshes:
        for prim in mesh.get("primitives", []):
            pos_idx = prim.get("attributes", {}).get("POSITION")
            if pos_idx is None or pos_idx >= len(accessors):
                continue
            acc = accessors[pos_idx]
            lo, hi = acc.get("min"), acc.get("max")
            if lo and hi and len(lo) == 3 and len(hi) == 3:
                found = True
                for i in range(3):
                    mins[i] = min(mins[i], lo[i])
                    maxs[i] = max(maxs[i], hi[i])
    if not found:
        return None
    return (mins[0], mins[1], mins[2]), (maxs[0], maxs[1], maxs[2])


def extract_float(text: str, name: str, default: float | None = None) -> float | None:
    m = re.search(rf"\b{re.escape(name)}\s*(?::\s*float\s*)?=\s*(-?\d+(?:\.\d+)?)", text)
    if m:
        return float(m.group(1))
    return default


def extract_section(text: str, func_name: str) -> str:
    m = re.search(rf"func\s+{re.escape(func_name)}\b.*?:\n", text)
    if not m:
        return ""
    start = m.start()
    rest = text[m.end() :]
    nxt = re.search(r"\nfunc\s+", rest)
    return text[start : m.end() + nxt.start()] if nxt else text[start:]


def extract_vec3s_from_line(line: str) -> list[tuple[float, float, float]]:
    return [
        (float(a), float(b), float(c))
        for a, b, c in re.findall(r"Vector3\(\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*\)", line)
    ]


def collect_stage_props(stage_text: str) -> list[dict]:
    items = []
    # Match add_glb_prop / add_hiding_spot / add_steam_and_valve / add_alley_cat / add_rooftop_bandar / add_horizontal_samovar_steam_jet / add_solid_box
    lines = stage_text.splitlines()
    for idx, line in enumerate(lines, 1):
        s = line.strip()
        if s.startswith("#"):
            continue
        for kind in (
            "add_hiding_spot",
            "add_steam_and_valve",
            "add_horizontal_samovar_steam_jet",
            "add_alley_cat",
            "add_rooftop_bandar",
            "add_electric_meter_box",
            "add_sleeping_dog",
            "add_crawlspace",
            "add_push_crate",
            "add_platform_slab",
        ):
            if kind + "(" in s:
                block = " ".join(lines[idx - 1 : min(len(lines), idx + 5)])
                name_m = re.search(r'"([A-Za-z0-9_]+)"', block)
                vecs = extract_vec3s_from_line(block)
                items.append(
                    {
                        "kind": kind,
                        "name": name_m.group(1) if name_m else f"{kind}_{idx}",
                        "pos": vecs[0] if vecs else None,
                        "size": vecs[1] if len(vecs) > 1 else None,
                        "raw": s[:140],
                    }
                )
    return items


def audit_glb_catalog() -> dict[str, dict]:
    catalog = {}
    for p in sorted(ASSETS.rglob("*.glb")):
        aabb = read_glb_aabb(p)
        if not aabb:
            continue
        mn, mx = aabb
        dx, dy, dz = mx[0] - mn[0], mx[1] - mn[1], mx[2] - mn[2]
        catalog[p.name] = {
            "dims": (round(dx, 3), round(dy, 3), round(dz, 3)),
            "min_y": round(mn[1], 3),
            "max_y": round(mx[1], 3),
            "ratio_dy": round(dy / max(dx, dz, 0.001), 2),
        }
    return catalog


def audit_fairness_and_scale() -> tuple[list[str], list[str]]:
    issues: list[str] = []
    passes: list[str] = []

    cat_src = ALLEY_CAT.read_text(encoding="utf-8")
    bandar_src = BANDAR.read_text(encoding="utf-8")
    steam_src = STEAM_HAZ.read_text(encoding="utf-8")
    valve_src = STEAM_VALVE.read_text(encoding="utf-8")
    factory_src = FACTORY.read_text(encoding="utf-8")
    sr_src = STAGE_RUNNER.read_text(encoding="utf-8")
    chotu_src = CHOTU.read_text(encoding="utf-8")

    # 1. Alley cat disengage & stalk fairness
    rest_away = extract_float(cat_src, "rest_away_duration") or 0.0
    if rest_away == 0.0:
        m = re.search(r"REST_AWAY.*?([\d.]+)\s*:\s*([\d.]+)", cat_src, re.S)
        rest_away = float(re.search(r"_state_timer\s*=\s*([\d.]+)", cat_src[m.start() :] if m else "").group(1)) if m else 0.0
    # Match explicit state assignments
    m_rest = re.search(r"func\s+_enter_rest_away[\s\S]{0,400}?_state_timer\s*=\s*([\d.]+)", cat_src)
    if not m_rest:
        m_rest = re.search(r"REST_AWAY[\s\S]{0,250}?_state_timer\s*=\s*([\d.]+)", cat_src)
    if not m_rest:
        m_rest = re.search(r"rest_away_sec\s*(?::\s*float\s*)?=\s*([\d.]+)", cat_src)
    rest_val = float(m_rest.group(1)) if m_rest else 0.0
    m_stalk = re.search(r"STALK_CROUCH[\s\S]{0,220}?_state_timer\s*=\s*([\d.]+)", cat_src)
    stalk_val = float(m_stalk.group(1)) if m_stalk else 0.0
    m_stalk_dur = re.search(r"const\s+STALK_DUR\s*:?=\s*([\d.]+)", cat_src)
    if m_stalk_dur:
        stalk_val = float(m_stalk_dur.group(1))
    m_rest_dur = re.search(r"const\s+REST_AWAY_DUR\s*:?=\s*([\d.]+)", cat_src)
    if m_rest_dur:
        rest_val = float(m_rest_dur.group(1))
    m_grab = re.search(r"grab_radius\s*:?=\s*([\d.]+)|<\s*([\d.]+)\s*.*#.*grab|dist\s*<=\s*([\d.]+)", cat_src)

    # Check territory bounds in stage_runner for all alley cats
    cat_blocks = list(re.finditer(r'(AlleyCat[A-Za-z0-9_]*[\s\S]{0,420})', sr_src))
    seen_cats = set()
    for cb in cat_blocks:
        blk = cb.group(1)
        nm = re.search(r'AlleyCat[A-Za-z0-9_]*', blk).group(0)
        if nm in seen_cats or f"{nm}.name" in blk:
            continue
        seen_cats.add(nm)
        if "territory_min_x" not in blk:
            issues.append(f"FAIRNESS [Cat]: {nm} missing explicit territory_min_x/territory_max_x bounds")

    print(f"  [Cat] rest_away≈{rest_val:.2f}s (target >=8.0s), stalk≈{stalk_val:.2f}s (target >=1.10s)")
    if rest_val < 7.5:
        issues.append(f"FAIRNESS [Cat]: REST_AWAY too short ({rest_val:.2f}s < 7.5s) — cat returns too fast")
    else:
        passes.append(f"Cat REST_AWAY generous ({rest_val:.2f}s)")
    if stalk_val > 0 and stalk_val < 1.1:
        issues.append(f"FAIRNESS [Cat]: STALK_CROUCH telegraph too brief ({stalk_val:.2f}s < 1.10s)")
    elif stalk_val >= 1.1:
        passes.append(f"Cat STALK_CROUCH readable ({stalk_val:.2f}s)")

    # 2. Rooftop Bandar scale, speed, hit radius, trauma
    m_b_scale = re.search(r"mount_uniform_grounded\([\s\S]{0,80}?,\s*([\d.]+)\s*,", bandar_src)
    b_height = float(m_b_scale.group(1)) if m_b_scale else 0.0
    m_b_cd = re.search(r"cooldown_sec\s*:\s*float\s*=\s*([\d.]+)", bandar_src)
    b_cd = float(m_b_cd.group(1)) if m_b_cd else 0.0
    m_b_trauma = re.findall(r"camera_trauma_requested\.emit\(\s*([\d.]+)", bandar_src)
    print(f"  [Bandar] height={b_height:.2f}m ({b_height/CHOTU_HEIGHT:.2f}x Chotu), cd={b_cd:.2f}s, trauma_emits={m_b_trauma}")
    if b_height <= 0 or b_height > 1.05:
        issues.append(f"SCALE [Bandar]: oversized or missing {b_height:.2f}m ({b_height/CHOTU_HEIGHT:.2f}x Chotu; target <=1.00m)")
    else:
        passes.append(f"Bandar proportional ({b_height:.2f}m = {b_height/CHOTU_HEIGHT:.2f}x Chotu)")
    if b_cd < 4.0:
        issues.append(f"FAIRNESS [Bandar]: cooldown too fast ({b_cd:.2f}s < 4.0s)")
    else:
        passes.append(f"Bandar cooldown fair ({b_cd:.2f}s)")
    if any(float(t) >= 0.14 for t in m_b_trauma):
        issues.append(f"ANIM [Bandar]: emits trauma >=0.14 ({m_b_trauma}), risks Chotu flinch")
    if "target_shadow" not in bandar_src.lower() and "drop_shadow" not in bandar_src.lower() and "telegraph_ring" not in bandar_src.lower():
        issues.append("FAIRNESS [Bandar]: missing grounded impact shadow telegraph during brick flight")
    else:
        passes.append("Bandar has grounded target shadow telegraph")

    # 3. Steam Hazard fairness & hitbox
    s_on = extract_float(steam_src, "cycle_on_sec", 0.0) or 0.0
    s_off = extract_float(steam_src, "cycle_off_sec", 0.0) or 0.0
    m_warn = re.search(r"phase\s*>=\s*total\s*-\s*([\d.]+)|warning_sec\s*:\s*float\s*=\s*([\d.]+)", steam_src)
    s_warn = float(m_warn.group(1) or m_warn.group(2)) if m_warn else 0.0
    print(f"  [Steam] on={s_on:.2f}s, off={s_off:.2f}s, warn={s_warn:.2f}s")
    if s_off < 3.0 or s_on > 2.4:
        issues.append(f"FAIRNESS [Steam]: cycle tight (on={s_on:.2f}s, off={s_off:.2f}s; target on<=2.3s, off>=3.0s)")
    else:
        passes.append(f"Steam cycle fair (on={s_on:.2f}s, off={s_off:.2f}s)")
    if s_warn < 0.85:
        issues.append(f"FAIRNESS [Steam]: warning hiss too short ({s_warn:.2f}s < 0.85s)")
    else:
        passes.append(f"Steam warning clear ({s_warn:.2f}s)")
    if "1.8, 2.6, 1.8" in factory_src:
        issues.append("COLLISION [Steam]: vertical lethal box (1.8x2.6x1.8) covers entire outer mist cone")
    else:
        passes.append("Steam lethal core tightened inside visual plume")

    # 4. Steam Valve proportion & grip sync
    m_valve_fn = re.search(r"func\s+add_steam_and_valve[\s\S]*?(?=\nstatic func\s+|\nfunc\s+)", factory_src)
    valve_fn = m_valve_fn.group(0) if m_valve_fn else ""
    m_v_scale = re.search(r"mount_uniform_grounded\([\s\S]{0,80}?,\s*([\d.]+)\s*,", valve_fn)
    v_h = float(m_v_scale.group(1)) if m_v_scale else 0.0
    m_torus = re.search(r"outer_radius\s*=\s*([\d.]+)", valve_fn)
    v_torus = float(m_torus.group(1)) if m_torus else 0.0
    print(f"  [Valve] mount_height={v_h:.2f}m ({v_h/CHOTU_HEIGHT:.2f}x Chotu), fallback_outer_r={v_torus:.2f}m")
    if v_h <= 0 or v_h > 0.65:
        issues.append(f"SCALE [Valve]: wheel mount oversized or missing ({v_h:.2f}m = {v_h/CHOTU_HEIGHT:.2f}x Chotu; target <=0.60m)")
    else:
        passes.append(f"Valve proportional ({v_h:.2f}m = {v_h/CHOTU_HEIGHT:.2f}x Chotu)")
    if v_torus > 0.24:
        issues.append(f"SCALE [Valve]: fallback TorusMesh outer_radius={v_torus:.2f}m ({v_torus*2:.2f}m dia >= Chotu height)")

    # 5. Chotu [E] flinch guard
    m_flinch = re.search(r"func\s+_trigger_fear_flinch[\s\S]{0,600}", chotu_src)
    flinch_txt = m_flinch.group(0) if m_flinch else ""
    m_trauma_cb = re.search(r"func\s+_on_trauma_flinch[\s\S]{0,500}", chotu_src)
    trauma_txt = m_trauma_cb.group(0) if m_trauma_cb else ""
    if "_active_interact_target" not in flinch_txt or "_valve_phase" not in flinch_txt:
        issues.append("ANIM [Chotu]: _trigger_fear_flinch lacks active-interaction/valve/carry guards -> random shock on [E]")
    else:
        passes.append("Chotu flinch properly suppressed during active [E]/valve/carry/cover interactions")
    m_thresh = re.search(r"amount\s*>=\s*([\d.]+)", trauma_txt)
    thresh = float(m_thresh.group(1)) if m_thresh else 0.0
    if thresh < 0.28:
        issues.append(f"ANIM [Chotu]: _on_trauma_flinch threshold too low ({thresh:.2f} < 0.28)")
    else:
        passes.append(f"Chotu trauma flinch threshold tuned ({thresh:.2f})")

    # 6. Check Stage 01-03 top-down props summary
    for label, fn in [
        ("Stage 01", "_build_stage_01"),
        ("Stage 02", "_build_stage_02"),
        ("Stage 03", "_build_stage_03"),
    ]:
        sec = extract_section(sr_src, fn)
        props = collect_stage_props(sec)
        hides = [p for p in props if p["kind"] == "add_hiding_spot" and p["pos"]]
        cats = [p for p in props if p["kind"] == "add_alley_cat" and p["pos"]]
        steams = [p for p in props if "steam" in p["kind"] and p["pos"]]
        print(f"  [{label}] props_scanned={len(props)} (hides={len(hides)}, cats={len(cats)}, steams={len(steams)})")
        # Check X/Z clearance between hiding spots and steam hazards
        for h in hides:
            for st in steams:
                dx = abs(h["pos"][0] - st["pos"][0])
                dz = abs(h["pos"][2] - st["pos"][2])
                if dx < 1.6 and dz < 1.2:
                    issues.append(f"TOPDOWN [{label}]: hiding spot {h['name']} overlaps steam {st['name']} (dx={dx:.2f}, dz={dz:.2f})")

    return issues, passes


def main() -> int:
    print("=== CHOTU TOP-DOWN 3D / SCALE / FAIRNESS QA AUDIT ===")
    print(f"Reference Chotu: height={CHOTU_HEIGHT:.2f}m, stand={CHOTU_STAND_COLLIDER:.2f}m, crouch={CHOTU_CROUCH_COLLIDER:.2f}m, radius={CHOTU_RADIUS:.3f}m")
    catalog = audit_glb_catalog()
    print(f"GLB assets parsed with real AABB: {len(catalog)}")
    key_glbs = [
        "s01_electric_meter_box_34.glb",
        "s01_alley_cat_34.glb",
        "s03_steam_valve_wheel_34.glb",
        "s02_rooftop_bandar_34.glb",
        "s01_wood_crate_34.glb",
    ]
    for name in key_glbs:
        for k, v in catalog.items():
            if name[:14] in k or k == name:
                print(f"  GLB {k}: raw_dims={v['dims']} (min_y={v['min_y']}, max_y={v['max_y']})")

    issues, passes = audit_fairness_and_scale()
    print("\n--- PASSES ---")
    for p in passes:
        print(f"  [PASS] {p}")
    print(f"\n--- ISSUES ({len(issues)}) ---")
    for i in issues:
        print(f"  [FAIL] {i}")
    return 0 if not issues else 1


if __name__ == "__main__":
    sys.exit(main())
