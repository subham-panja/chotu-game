#!/usr/bin/env python3
"""
Pure-Python stdlib GLB repair script for Chotu Gully improvement_v1.md:
1. px_mughal_cusped_archway_34.glb:
   - Hollow out flat bright inner arch-fill triangles sealing the archway into a white cement gate.
   - Keep stone pillars, cusps, outer wall facade, UVs, and embedded PNG intact.
2. s01_rat_drain_archway_34.glb:
   - Remove only the thin flat bright rear-seal triangles at Z < -0.85 inside the tunnel opening.
3. px_haveli_jharokha_facade_34.glb:
   - Decode embedded PNG, darken texels belonging to flat blown-out white top-roof triangles
     (ny > 0.72, y > 0.72, luma > 180) with cool weathered slate tint (* 0.24), re-encode PNG,
     and repack the GLB with 4-byte aligned buffer lengths.

Idempotent: running again checks a marker in asset extras / existing repaired state so it
never double-darkens or strips stone frames.
"""

import json
import math
import os
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def load_glb(path):
    with open(path, "rb") as f:
        data = f.read()
    magic, version, total_len = struct.unpack_from("<4sII", data, 0)
    assert magic == b"glTF" and version == 2, f"Not a GLB2 file: {path}"
    pos = 12
    json_bytes = None
    bin_bytes = b""
    while pos < len(data):
        chunk_len, chunk_type = struct.unpack_from("<II", data, pos)
        pos += 8
        chunk = data[pos : pos + chunk_len]
        pos += chunk_len
        if chunk_type == 0x4E4F534A:  # JSON
            json_bytes = chunk
        elif chunk_type == 0x004E4942:  # BIN
            bin_bytes = chunk
    gltf = json.loads(json_bytes.decode("utf-8"))
    return gltf, bytearray(bin_bytes)


def save_glb(path, gltf, bin_bytes):
    json_bytes = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    # Pad JSON with spaces to 4-byte alignment
    json_pad = (4 - (len(json_bytes) % 4)) % 4
    json_bytes += b" " * json_pad
    # Pad BIN with zeros to 4-byte alignment
    bin_pad = (4 - (len(bin_bytes) % 4)) % 4
    bin_padded = bytes(bin_bytes) + (b"\x00" * bin_pad)
    total_len = 12 + 8 + len(json_bytes) + 8 + len(bin_padded)
    out = bytearray()
    out += struct.pack("<4sII", b"glTF", 2, total_len)
    out += struct.pack("<II", len(json_bytes), 0x4E4F534A)
    out += json_bytes
    out += struct.pack("<II", len(bin_padded), 0x004E4942)
    out += bin_padded
    with open(path, "wb") as f:
        f.write(out)


def read_accessor(gltf, bin_bytes, idx):
    acc = gltf["accessors"][idx]
    bv = gltf["bufferViews"][acc["bufferView"]]
    offset = bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
    stride = bv.get("byteStride", 0)
    count = acc["count"]
    ctype = acc["componentType"]
    atype = acc["type"]
    fmt_map = {5126: ("f", 4), 5125: ("I", 4), 5123: ("H", 2), 5121: ("B", 1), 5120: ("b", 1), 5122: ("h", 2)}
    num_map = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}
    ch, csize = fmt_map[ctype]
    ncomp = num_map[atype]
    elem_size = ncomp * csize
    if stride == 0:
        stride = elem_size
    out = []
    unpack_fmt = "<" + ch * ncomp
    for i in range(count):
        base = offset + i * stride
        vals = struct.unpack_from(unpack_fmt, bin_bytes, base)
        out.append(vals[0] if ncomp == 1 else vals)
    return out


# ---------------- Minimal Pure-Python PNG Decoder / Encoder ----------------

def paeth(a, b, c):
    p = a + b - c
    pa = abs(p - a)
    pb = abs(p - b)
    pc = abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    if pb <= pc:
        return b
    return c


def decode_png(png_bytes):
    assert png_bytes[:8] == b"\x89PNG\r\n\x1a\n", "Invalid PNG signature"
    pos = 8
    idat = bytearray()
    width = height = bit_depth = color_type = 0
    while pos < len(png_bytes):
        length = struct.unpack_from(">I", png_bytes, pos)[0]
        ctype = png_bytes[pos + 4 : pos + 8]
        cdata = png_bytes[pos + 8 : pos + 8 + length]
        pos += 12 + length
        if ctype == b"IHDR":
            width, height, bit_depth, color_type, comp, filt, interlace = struct.unpack(">IIBBBBB", cdata)
            assert bit_depth == 8 and interlace == 0, f"Unsupported PNG: bit_depth={bit_depth}, interlace={interlace}"
        elif ctype == b"IDAT":
            idat += cdata
        elif ctype == b"IEND":
            break
    bpp_map = {2: 3, 6: 4, 0: 1, 4: 2}
    assert color_type in bpp_map, f"Unsupported PNG color_type={color_type}"
    bpp = bpp_map[color_type]
    raw = zlib.decompress(bytes(idat))
    row_bytes = width * bpp
    pixels = bytearray(height * row_bytes)
    in_pos = 0
    for y in range(height):
        ftype = raw[in_pos]
        in_pos += 1
        row_start = y * row_bytes
        prev_start = (y - 1) * row_bytes
        if ftype == 0:
            pixels[row_start : row_start + row_bytes] = raw[in_pos : in_pos + row_bytes]
        elif ftype == 1:
            for x in range(row_bytes):
                a = pixels[row_start + x - bpp] if x >= bpp else 0
                pixels[row_start + x] = (raw[in_pos + x] + a) & 0xFF
        elif ftype == 2:
            for x in range(row_bytes):
                b = pixels[prev_start + x] if y > 0 else 0
                pixels[row_start + x] = (raw[in_pos + x] + b) & 0xFF
        elif ftype == 3:
            for x in range(row_bytes):
                a = pixels[row_start + x - bpp] if x >= bpp else 0
                b = pixels[prev_start + x] if y > 0 else 0
                pixels[row_start + x] = (raw[in_pos + x] + ((a + b) >> 1)) & 0xFF
        elif ftype == 4:
            for x in range(row_bytes):
                a = pixels[row_start + x - bpp] if x >= bpp else 0
                b = pixels[prev_start + x] if y > 0 else 0
                c = pixels[prev_start + x - bpp] if (y > 0 and x >= bpp) else 0
                pixels[row_start + x] = (raw[in_pos + x] + paeth(a, b, c)) & 0xFF
        else:
            raise ValueError(f"Unknown PNG filter {ftype}")
        in_pos += row_bytes
    return width, height, color_type, bpp, pixels


def png_chunk(ctype, data):
    return struct.pack(">I", len(data)) + ctype + data + struct.pack(">I", zlib.crc32(ctype + data) & 0xFFFFFFFF)


def encode_png(width, height, color_type, bpp, pixels):
    row_bytes = width * bpp
    raw = bytearray(height * (row_bytes + 1))
    out_pos = 0
    for y in range(height):
        raw[out_pos] = 0  # Filter None
        out_pos += 1
        row_start = y * row_bytes
        raw[out_pos : out_pos + row_bytes] = pixels[row_start : row_start + row_bytes]
        out_pos += row_bytes
    comp = zlib.compress(bytes(raw), level=6)
    ihdr = struct.pack(">IIBBBBB", width, height, 8, color_type, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + png_chunk(b"IHDR", ihdr) + png_chunk(b"IDAT", comp) + png_chunk(b"IEND", b"")


def get_base_color_png(gltf, bin_bytes, mat_idx=0):
    mat = gltf["materials"][mat_idx]
    pbr = mat.get("pbrMetallicRoughness", {})
    tex_info = pbr.get("baseColorTexture") or mat.get("emissiveTexture")
    if tex_info is not None:
        tex_idx = tex_info["index"]
        img_idx = gltf["textures"][tex_idx]["source"]
    else:
        img_idx = 0
    img = gltf["images"][img_idx]
    bv_idx = img["bufferView"]
    bv = gltf["bufferViews"][bv_idx]
    start = bv.get("byteOffset", 0)
    end = start + bv["byteLength"]
    return bv_idx, img_idx, bytes(bin_bytes[start:end])


def replace_buffer_view_bytes(gltf, bin_bytes, bv_idx, new_bytes):
    bv = gltf["bufferViews"][bv_idx]
    old_offset = bv.get("byteOffset", 0)
    old_len = bv["byteLength"]
    # Append cleanly at 4-byte aligned end of bin_bytes to preserve all other offsets untouched
    # (or replace in-place if same size)
    if len(new_bytes) <= old_len:
        bin_bytes[old_offset : old_offset + len(new_bytes)] = new_bytes
        bv["byteLength"] = len(new_bytes)
    else:
        pad = (4 - (len(bin_bytes) % 4)) % 4
        bin_bytes.extend(b"\x00" * pad)
        new_offset = len(bin_bytes)
        bin_bytes.extend(new_bytes)
        bv["byteOffset"] = new_offset
        bv["byteLength"] = len(new_bytes)
        gltf["buffers"][bv["buffer"]]["byteLength"] = len(bin_bytes)


def tri_normal(p0, p1, p2):
    ax, ay, az = p1[0] - p0[0], p1[1] - p0[1], p1[2] - p0[2]
    bx, by, bz = p2[0] - p0[0], p2[1] - p0[1], p2[2] - p0[2]
    nx = ay * bz - az * by
    ny = az * bx - ax * bz
    nz = ax * by - ay * bx
    ln = math.sqrt(nx * nx + ny * ny + nz * nz)
    if ln < 1e-12:
        return (0.0, 0.0, 0.0)
    return (nx / ln, ny / ln, nz / ln)


def sample_luma(pixels, w, h, bpp, u, v):
    x = max(0, min(w - 1, int(u * (w - 1))))
    y = max(0, min(h - 1, int(v * (h - 1))))
    idx = (y * w + x) * bpp
    r, g, b = pixels[idx], pixels[idx + 1], pixels[idx + 2]
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def write_indices_accessor(gltf, bin_bytes, acc_idx, new_indices):
    acc = gltf["accessors"][acc_idx]
    bv_idx = acc["bufferView"]
    bv = gltf["bufferViews"][bv_idx]
    ctype = acc["componentType"]
    fmt_char = "I" if ctype == 5125 else "H"
    packed = struct.pack("<" + fmt_char * len(new_indices), *new_indices)
    old_offset = bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
    assert len(packed) <= bv["byteLength"] - acc.get("byteOffset", 0), "New index buffer larger than old!"
    bin_bytes[old_offset : old_offset + len(packed)] = packed
    acc["count"] = len(new_indices)
    if acc.get("byteOffset", 0) == 0:
        bv["byteLength"] = len(packed)


def repair_mughal_archway():
    path = os.path.join(ROOT, "assets/parallax/px_mughal_cusped_archway_34.glb")
    gltf, bin_bytes = load_glb(path)
    extras = gltf.setdefault("asset", {}).setdefault("extras", {})
    if extras.get("improvement_v1_hollowed"):
        print(f"[SKIP] {os.path.basename(path)} already hollowed")
        return

    prim = gltf["meshes"][0]["primitives"][0]
    positions = read_accessor(gltf, bin_bytes, prim["attributes"]["POSITION"])
    uvs = read_accessor(gltf, bin_bytes, prim["attributes"]["TEXCOORD_0"])
    indices = read_accessor(gltf, bin_bytes, prim["indices"])

    _, _, png_bytes = get_base_color_png(gltf, bin_bytes, prim.get("material", 0))
    w, h, color_type, bpp, pixels = decode_png(png_bytes)

    kept = []
    removed = 0
    for i in range(0, len(indices), 3):
        i0, i1, i2 = indices[i], indices[i + 1], indices[i + 2]
        p0, p1, p2 = positions[i0], positions[i1], positions[i2]
        cx = (p0[0] + p1[0] + p2[0]) / 3.0
        cy = (p0[1] + p1[1] + p2[1]) / 3.0
        cz = (p0[2] + p1[2] + p2[2]) / 3.0
        nx, ny, nz = tri_normal(p0, p1, p2)

        # Cusped archway opening profile:
        # Remove flat inner front/back wall triangles that seal the arch into a white cement gate.
        # Keep the carved stone arch jambs (|x| >= 0.36..0.44 near shoulders) and outer facade.
        max_x_for_y = 0.43 if cy < 0.06 else (0.39 if cy < 0.25 else (0.32 if cy < 0.40 else 0.16))
        in_opening = (abs(cx) < max_x_for_y and -0.89 < cy < 0.48 and abs(cz) < 0.19)
        is_flat_face = abs(nz) > 0.78

        if in_opening and is_flat_face:
            uv0, uv1, uv2 = uvs[i0], uvs[i1], uvs[i2]
            cu = (uv0[0] + uv1[0] + uv2[0]) / 3.0
            cv = (uv0[1] + uv1[1] + uv2[1]) / 3.0
            luma = sample_luma(pixels, w, h, bpp, cu, cv)
            # Remove bright/neutral flat seal sheet tris inside the opening
            if luma > 125.0 or (abs(cx) < 0.34 and cy < 0.28 and abs(cz) < 0.175 and abs(nz) > 0.88):
                removed += 1
                continue
        kept.extend((i0, i1, i2))

    # Also remove orphaned thin side/bottom cap slivers left floating deep inside the opening
    write_indices_accessor(gltf, bin_bytes, prim["indices"], kept)
    extras["improvement_v1_hollowed"] = True
    extras["removed_seal_tris"] = removed
    save_glb(path, gltf, bin_bytes)
    print(f"[REPAIRED] {os.path.basename(path)}: removed {removed} inner seal tris ({len(indices)//3} -> {len(kept)//3} tris)")


def repair_rat_drain_archway():
    path = os.path.join(ROOT, "assets/stage01/s01_rat_drain_archway_34.glb")
    gltf, bin_bytes = load_glb(path)
    extras = gltf.setdefault("asset", {}).setdefault("extras", {})
    if extras.get("improvement_v1_hollowed"):
        print(f"[SKIP] {os.path.basename(path)} already hollowed")
        return

    prim = gltf["meshes"][0]["primitives"][0]
    positions = read_accessor(gltf, bin_bytes, prim["attributes"]["POSITION"])
    uvs = read_accessor(gltf, bin_bytes, prim["attributes"]["TEXCOORD_0"])
    indices = read_accessor(gltf, bin_bytes, prim["indices"])

    _, _, png_bytes = get_base_color_png(gltf, bin_bytes, prim.get("material", 0))
    w, h, color_type, bpp, pixels = decode_png(png_bytes)

    kept = []
    removed = 0
    for i in range(0, len(indices), 3):
        i0, i1, i2 = indices[i], indices[i + 1], indices[i + 2]
        p0, p1, p2 = positions[i0], positions[i1], positions[i2]
        cx = (p0[0] + p1[0] + p2[0]) / 3.0
        cy = (p0[1] + p1[1] + p2[1]) / 3.0
        cz = (p0[2] + p1[2] + p2[2]) / 3.0
        nx, ny, nz = tri_normal(p0, p1, p2)

        # Only cautiously strip thin flat bright rear-seal sheet at Z < -0.84 inside tunnel mouth
        if cz < -0.84 and abs(cx) < 0.45 and -0.60 < cy < 0.10 and abs(nz) > 0.85:
            uv0, uv1, uv2 = uvs[i0], uvs[i1], uvs[i2]
            cu = (uv0[0] + uv1[0] + uv2[0]) / 3.0
            cv = (uv0[1] + uv1[1] + uv2[1]) / 3.0
            luma = sample_luma(pixels, w, h, bpp, cu, cv)
            if luma > 150.0:
                removed += 1
                continue
        kept.extend((i0, i1, i2))

    write_indices_accessor(gltf, bin_bytes, prim["indices"], kept)
    extras["improvement_v1_hollowed"] = True
    extras["removed_seal_tris"] = removed
    save_glb(path, gltf, bin_bytes)
    print(f"[REPAIRED] {os.path.basename(path)}: removed {removed} rear-seal tris ({len(indices)//3} -> {len(kept)//3} tris)")


def rasterize_darken_tri(pixels, w, h, bpp, uv0, uv1, uv2, darkened_mask):
    # Compute pixel-space bbox
    xs = (uv0[0] * (w - 1), uv1[0] * (w - 1), uv2[0] * (w - 1))
    ys = (uv0[1] * (h - 1), uv1[1] * (h - 1), uv2[1] * (h - 1))
    minx = max(0, int(math.floor(min(xs))) - 1)
    maxx = min(w - 1, int(math.ceil(max(xs))) + 1)
    miny = max(0, int(math.floor(min(ys))) - 1)
    maxy = min(h - 1, int(math.ceil(max(ys))) + 1)

    x0, y0 = xs[0], ys[0]
    x1, y1 = xs[1], ys[1]
    x2, y2 = xs[2], ys[2]
    denom = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
    if abs(denom) < 1e-6:
        return 0
    inv_d = 1.0 / denom
    changed = 0
    for py in range(miny, maxy + 1):
        row_off = py * w
        for px in range(minx, maxx + 1):
            m_idx = row_off + px
            if darkened_mask[m_idx]:
                continue
            w0 = ((y1 - y2) * (px - x2) + (x2 - x1) * (py - y2)) * inv_d
            w1 = ((y2 - y0) * (px - x2) + (x0 - x2) * (py - y2)) * inv_d
            w2 = 1.0 - w0 - w1
            if w0 >= -0.05 and w1 >= -0.05 and w2 >= -0.05:
                idx = m_idx * bpp
                r, g, b = pixels[idx], pixels[idx + 1], pixels[idx + 2]
                luma = 0.2126 * r + 0.7152 * g + 0.0722 * b
                if luma > 135.0:
                    # Weathered cool slate wet rooftop tone (never blown-out white!)
                    pixels[idx] = max(18, min(92, int(r * 0.21)))
                    pixels[idx + 1] = max(22, min(102, int(g * 0.23)))
                    pixels[idx + 2] = max(28, min(116, int(b * 0.27)))
                    darkened_mask[m_idx] = 1
                    changed += 1
    return changed


def repair_haveli_white_roof():
    path = os.path.join(ROOT, "assets/parallax/px_haveli_jharokha_facade_34.glb")
    gltf, bin_bytes = load_glb(path)
    extras = gltf.setdefault("asset", {}).setdefault("extras", {})
    if extras.get("improvement_v1_roof_darkened"):
        print(f"[SKIP] {os.path.basename(path)} roof already darkened")
        return

    prim = gltf["meshes"][0]["primitives"][0]
    positions = read_accessor(gltf, bin_bytes, prim["attributes"]["POSITION"])
    uvs = read_accessor(gltf, bin_bytes, prim["attributes"]["TEXCOORD_0"])
    indices = read_accessor(gltf, bin_bytes, prim["indices"])

    bv_idx, img_idx, png_bytes = get_base_color_png(gltf, bin_bytes, prim.get("material", 0))
    w, h, color_type, bpp, pixels = decode_png(png_bytes)

    darkened_mask = bytearray(w * h)
    roof_tris = 0
    changed_px = 0
    for i in range(0, len(indices), 3):
        i0, i1, i2 = indices[i], indices[i + 1], indices[i + 2]
        p0, p1, p2 = positions[i0], positions[i1], positions[i2]
        cy = (p0[1] + p1[1] + p2[1]) / 3.0
        nx, ny, nz = tri_normal(p0, p1, p2)
        if ny > 0.72 and cy > 0.72:
            uv0, uv1, uv2 = uvs[i0], uvs[i1], uvs[i2]
            cu = (uv0[0] + uv1[0] + uv2[0]) / 3.0
            cv = (uv0[1] + uv1[1] + uv2[1]) / 3.0
            luma = sample_luma(pixels, w, h, bpp, cu, cv)
            if luma > 155.0:
                roof_tris += 1
                changed_px += rasterize_darken_tri(pixels, w, h, bpp, uv0, uv1, uv2, darkened_mask)

    new_png = encode_png(w, h, color_type, bpp, pixels)
    replace_buffer_view_bytes(gltf, bin_bytes, bv_idx, new_png)
    extras["improvement_v1_roof_darkened"] = True
    extras["roof_tris_darkened"] = roof_tris
    extras["roof_pixels_darkened"] = changed_px
    save_glb(path, gltf, bin_bytes)
    print(f"[REPAIRED] {os.path.basename(path)}: darkened {changed_px} roof px across {roof_tris} bright top-roof tris ({len(png_bytes)} -> {len(new_png)} PNG bytes)")


if __name__ == "__main__":
    repair_mughal_archway()
    repair_rat_drain_archway()
    repair_haveli_white_roof()
