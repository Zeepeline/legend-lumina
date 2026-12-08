@tool
class_name LuminaPixelPaletteQuantizer
extends RefCounted
## Kuantisasi palet cepat (K-Means++ perseptual & snap palet referensi/kurasi)
## untuk menyatukan ribuan variasi warna hasil generate AI ke palet pixel art rapi.

const CURATED_PALETTES: Array[Dictionary] = [
	{
		"id": "desa_cozy",
		"label": "Desa Lumina Cozy (18 Warna)",
		"colors": [
			0x2E1E22, 0xDC7A46, 0xBC5632, 0x8E3828, 0x5E2622,
			0xC4885E, 0x9A6642, 0x673827, 0x482A20,
			0xF2E0BC, 0xD4B690, 0xB49687, 0x967A66, 0x6C564A,
			0xF0C668, 0xD49442, 0x8A8482, 0x4A4648,
		],
	},
	{
		"id": "atap_terakota",
		"label": "Atap Genteng Terakota (4 Warna)",
		"colors": [0x500D03, 0x843720, 0xB65C38, 0xC87455],
	},
	{
		"id": "kayu_batu",
		"label": "Kayu & Batu Desa (8 Warna)",
		"colors": [
			0x2E1E22, 0x482A20, 0x673827, 0x9A6642,
			0xC4885E, 0x6C564A, 0x967A66, 0xB49687,
		],
	},
	{
		"id": "kota_batu",
		"label": "Kota Lumina Batu & Atap Biru (16 Warna)",
		"colors": [
			0x2E1E22, 0xE4DEC8, 0xC8BFA8, 0x9E9682, 0x6E685C,
			0x88A6CA, 0x5C7CA4, 0x3D577A, 0x2B3B54,
			0xC4885E, 0x9A6642, 0x5C3826,
			0xE8BE5E, 0xB68834, 0x9A9CA4, 0x585A62,
		],
	},
]

const MAX_FINE_UNIQUE_COLORS: int = 384


static func get_curated_palette_list() -> Array[Dictionary]:
	return CURATED_PALETTES


static func get_curated_palette_colors(palette_id: String) -> PackedInt32Array:
	for item: Dictionary in CURATED_PALETTES:
		if str(item["id"]) == palette_id:
			var out: PackedInt32Array = PackedInt32Array()
			for cv: Variant in item["colors"] as Array:
				out.append(int(cv) & 0xFFFFFF)
			return sort_palette_by_luma(out)
	return PackedInt32Array()


static func extract_palette_from_image(
	img: Image,
	max_colors: int = 32
) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	if img == null or img.is_empty():
		return out
	var work: Image = img.duplicate() as Image
	if work.is_compressed():
		work.decompress()
	if work.get_format() != Image.FORMAT_RGBA8:
		work.convert(Image.FORMAT_RGBA8)

	var w: int = work.get_width()
	var h: int = work.get_height()
	var total: int = w * h
	var bytes: PackedByteArray = work.get_data()
	var packed: PackedInt32Array = PackedInt32Array()
	var editable: PackedByteArray = PackedByteArray()
	packed.resize(total)
	editable.resize(total)

	var uniq: Dictionary = {}
	for i: int in total:
		var bi: int = i << 2
		if bytes[bi + 3] < 128:
			continue
		var pcol: int = (bytes[bi] << 16) | (bytes[bi + 1] << 8) | bytes[bi + 2]
		packed[i] = pcol
		editable[i] = 1
		uniq[pcol] = true

	if uniq.is_empty():
		return out
	if max_colors <= 0 or uniq.size() <= max_colors:
		for kv: Variant in uniq.keys():
			out.append(int(kv))
		return sort_palette_by_luma(out)

	return quantize_kmeans(packed, editable, max_colors, 10)


static func quantize_kmeans(
	packed: PackedInt32Array,
	editable: PackedByteArray,
	k: int,
	iterations: int = 10
) -> PackedInt32Array:
	var raw_counts: Dictionary = {}
	for i: int in packed.size():
		if editable[i] != 0:
			var c: int = packed[i]
			raw_counts[c] = int(raw_counts.get(c, 0)) + 1

	if raw_counts.is_empty() or k <= 0:
		return PackedInt32Array()
	if raw_counts.size() <= k:
		var direct: PackedInt32Array = PackedInt32Array()
		for kv: Variant in raw_counts.keys():
			direct.append(int(kv))
		return sort_palette_by_luma(direct)

	var pts: Dictionary = _build_weighted_points(raw_counts, k)
	var pts_r: PackedFloat32Array = pts["r"] as PackedFloat32Array
	var pts_g: PackedFloat32Array = pts["g"] as PackedFloat32Array
	var pts_b: PackedFloat32Array = pts["b"] as PackedFloat32Array
	var pts_w: PackedFloat32Array = pts["w"] as PackedFloat32Array
	var n_pts: int = pts_w.size()
	var actual_k: int = mini(k, n_pts)
	if actual_k <= 0:
		return PackedInt32Array()

	var cents: Dictionary = _init_kmeans_pp(pts_r, pts_g, pts_b, pts_w, actual_k)
	var cr: PackedFloat32Array = cents["r"] as PackedFloat32Array
	var cg: PackedFloat32Array = cents["g"] as PackedFloat32Array
	var cb: PackedFloat32Array = cents["b"] as PackedFloat32Array

	var assign: PackedInt32Array = PackedInt32Array()
	assign.resize(n_pts)
	assign.fill(-1)

	for _it: int in maxi(1, iterations):
		var changed: bool = false
		var err_score: PackedFloat32Array = PackedFloat32Array()
		err_score.resize(n_pts)

		for j: int in n_pts:
			var pr: float = pts_r[j]
			var pg: float = pts_g[j]
			var pb: float = pts_b[j]
			var best_ci: int = 0
			var best_d2: float = 1e18
			for ci: int in actual_k:
				var dr: float = pr - cr[ci]
				var dg: float = pg - cg[ci]
				var db: float = pb - cb[ci]
				var d2: float = 2.0 * dr * dr + 4.0 * dg * dg + 3.0 * db * db
				if d2 < best_d2:
					best_d2 = d2
					best_ci = ci
			if assign[j] != best_ci:
				assign[j] = best_ci
				changed = true
			err_score[j] = pts_w[j] * best_d2

		var sr: PackedFloat32Array = PackedFloat32Array()
		var sg: PackedFloat32Array = PackedFloat32Array()
		var sb: PackedFloat32Array = PackedFloat32Array()
		var sw: PackedFloat32Array = PackedFloat32Array()
		sr.resize(actual_k)
		sg.resize(actual_k)
		sb.resize(actual_k)
		sw.resize(actual_k)

		for j: int in n_pts:
			var ci: int = assign[j]
			var wj: float = pts_w[j]
			sr[ci] += pts_r[j] * wj
			sg[ci] += pts_g[j] * wj
			sb[ci] += pts_b[j] * wj
			sw[ci] += wj

		for ci: int in actual_k:
			if sw[ci] > 0.0:
				cr[ci] = sr[ci] / sw[ci]
				cg[ci] = sg[ci] / sw[ci]
				cb[ci] = sb[ci] / sw[ci]
			else:
				var worst_j: int = _argmax_float(err_score)
				cr[ci] = pts_r[worst_j]
				cg[ci] = pts_g[worst_j]
				cb[ci] = pts_b[worst_j]
				err_score[worst_j] = -1.0

		if not changed:
			break

	var palette: PackedInt32Array = PackedInt32Array()
	var seen_cent: Dictionary = {}
	for ci: int in actual_k:
		var r_i: int = clampi(int(roundf(cr[ci])), 0, 255)
		var g_i: int = clampi(int(roundf(cg[ci])), 0, 255)
		var b_i: int = clampi(int(roundf(cb[ci])), 0, 255)
		var c_packed: int = (r_i << 16) | (g_i << 8) | b_i
		if not seen_cent.has(c_packed):
			seen_cent[c_packed] = true
			palette.append(c_packed)

	return snap_to_palette(packed, editable, palette)


static func snap_to_palette(
	packed: PackedInt32Array,
	editable: PackedByteArray,
	palette: PackedInt32Array
) -> PackedInt32Array:
	if palette.is_empty():
		return PackedInt32Array()

	var pal_r: PackedFloat32Array = PackedFloat32Array()
	var pal_g: PackedFloat32Array = PackedFloat32Array()
	var pal_b: PackedFloat32Array = PackedFloat32Array()
	var pal_sz: int = palette.size()
	pal_r.resize(pal_sz)
	pal_g.resize(pal_sz)
	pal_b.resize(pal_sz)
	for pi: int in pal_sz:
		var pc: int = palette[pi]
		pal_r[pi] = float((pc >> 16) & 0xFF)
		pal_g[pi] = float((pc >> 8) & 0xFF)
		pal_b[pi] = float(pc & 0xFF)

	var remap: Dictionary = {}
	var used_set: Dictionary = {}
	for i: int in packed.size():
		if editable[i] == 0:
			continue
		var c: int = packed[i]
		var mapped: int = 0
		if remap.has(c):
			mapped = int(remap[c])
		else:
			var r: float = float((c >> 16) & 0xFF)
			var g: float = float((c >> 8) & 0xFF)
			var b: float = float(c & 0xFF)
			var best_idx: int = 0
			var best_d2: float = 1e18
			for pi: int in pal_sz:
				var dr: float = r - pal_r[pi]
				var dg: float = g - pal_g[pi]
				var db: float = b - pal_b[pi]
				var d2: float = 2.0 * dr * dr + 4.0 * dg * dg + 3.0 * db * db
				if d2 < best_d2:
					best_d2 = d2
					best_idx = pi
			mapped = palette[best_idx]
			remap[c] = mapped
		packed[i] = mapped
		used_set[mapped] = true

	var used_out: PackedInt32Array = PackedInt32Array()
	for kv: Variant in used_set.keys():
		used_out.append(int(kv))
	return sort_palette_by_luma(used_out)


static func sort_palette_by_luma(colors: PackedInt32Array) -> PackedInt32Array:
	var arr: Array[int] = []
	var seen: Dictionary = {}
	for c: int in colors:
		var clean_c: int = c & 0xFFFFFF
		if not seen.has(clean_c):
			seen[clean_c] = true
			arr.append(clean_c)
	arr.sort_custom(
		func(a: int, b: int) -> bool:
			var la: float = _luma(a)
			var lb: float = _luma(b)
			if not is_equal_approx(la, lb):
				return la < lb
			return a < b
	)
	var out: PackedInt32Array = PackedInt32Array()
	for v: int in arr:
		out.append(v)
	return out


static func build_palette_swatch_image(
	colors: PackedInt32Array,
	swatch_px: int = 14
) -> Image:
	var sorted: PackedInt32Array = sort_palette_by_luma(colors)
	var count: int = maxi(1, sorted.size())
	var cell: int = maxi(6, swatch_px)
	var gap: int = 2
	var cols: int = mini(count, 20)
	var rows: int = maxi(1, int(ceilf(float(count) / float(cols))))
	var w: int = cols * (cell + gap) + gap
	var h: int = rows * (cell + gap) + gap
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.08, 0.09, 0.11, 1.0))

	if sorted.is_empty():
		return img

	for i: int in sorted.size():
		@warning_ignore("integer_division")
		var r_idx: int = i / cols
		var c_idx: int = i % cols
		var x0: int = gap + c_idx * (cell + gap)
		var y0: int = gap + r_idx * (cell + gap)
		var pc: int = sorted[i]
		var col: Color = Color8((pc >> 16) & 0xFF, (pc >> 8) & 0xFF, pc & 0xFF, 255)
		img.fill_rect(Rect2i(x0, y0, cell, cell), col)
	return img


static func _build_weighted_points(raw_counts: Dictionary, k: int) -> Dictionary:
	var sr: Array[float] = []
	var sg: Array[float] = []
	var sb: Array[float] = []
	var sw: Array[float] = []

	if raw_counts.size() > MAX_FINE_UNIQUE_COLORS:
		var bins: Dictionary = {}
		for cv: Variant in raw_counts.keys():
			var c: int = int(cv)
			var cnt: int = int(raw_counts[cv])
			var r: int = (c >> 16) & 0xFF
			var g: int = (c >> 8) & 0xFF
			var b: int = c & 0xFF
			var bkey: int = ((r >> 3) << 10) | ((g >> 3) << 5) | (b >> 3)
			var acc: Array = bins.get(bkey, [0.0, 0.0, 0.0, 0.0]) as Array
			var wf: float = float(cnt)
			acc[0] = float(acc[0]) + float(r) * wf
			acc[1] = float(acc[1]) + float(g) * wf
			acc[2] = float(acc[2]) + float(b) * wf
			acc[3] = float(acc[3]) + wf
			bins[bkey] = acc

		if bins.size() >= k:
			for bv: Variant in bins.keys():
				var acc: Array = bins[bv] as Array
				var tot_w: float = maxf(1.0, float(acc[3]))
				sr.append(float(acc[0]) / tot_w)
				sg.append(float(acc[1]) / tot_w)
				sb.append(float(acc[2]) / tot_w)
				sw.append(tot_w)
			return _pack_point_arrays(sr, sg, sb, sw)

	var order: Array[int] = []
	for cv: Variant in raw_counts.keys():
		order.append(int(cv))
	if order.size() > MAX_FINE_UNIQUE_COLORS:
		order.sort_custom(
			func(a: int, b: int) -> bool: return int(raw_counts[a]) > int(raw_counts[b])
		)
		order.resize(MAX_FINE_UNIQUE_COLORS)

	for c: int in order:
		sr.append(float((c >> 16) & 0xFF))
		sg.append(float((c >> 8) & 0xFF))
		sb.append(float(c & 0xFF))
		sw.append(float(raw_counts[c]))
	return _pack_point_arrays(sr, sg, sb, sw)


static func _pack_point_arrays(
	ar: Array[float],
	ag: Array[float],
	ab: Array[float],
	aw: Array[float]
) -> Dictionary:
	var pr: PackedFloat32Array = PackedFloat32Array(ar)
	var pg: PackedFloat32Array = PackedFloat32Array(ag)
	var pb: PackedFloat32Array = PackedFloat32Array(ab)
	var pw: PackedFloat32Array = PackedFloat32Array(aw)
	return {"r": pr, "g": pg, "b": pb, "w": pw}


static func _init_kmeans_pp(
	pr: PackedFloat32Array,
	pg: PackedFloat32Array,
	pb: PackedFloat32Array,
	pw: PackedFloat32Array,
	k: int
) -> Dictionary:
	var cr: PackedFloat32Array = PackedFloat32Array()
	var cg: PackedFloat32Array = PackedFloat32Array()
	var cb: PackedFloat32Array = PackedFloat32Array()
	cr.resize(k)
	cg.resize(k)
	cb.resize(k)

	var n: int = pw.size()
	var first_idx: int = _argmax_float(pw)
	cr[0] = pr[first_idx]
	cg[0] = pg[first_idx]
	cb[0] = pb[first_idx]

	var min_d2: PackedFloat32Array = PackedFloat32Array()
	min_d2.resize(n)
	min_d2.fill(1e18)

	for ci: int in range(1, k):
		var prev_r: float = cr[ci - 1]
		var prev_g: float = cg[ci - 1]
		var prev_b: float = cb[ci - 1]
		var best_j: int = 0
		var best_score: float = -1.0
		for j: int in n:
			var dr: float = pr[j] - prev_r
			var dg: float = pg[j] - prev_g
			var db: float = pb[j] - prev_b
			var d2: float = 2.0 * dr * dr + 4.0 * dg * dg + 3.0 * db * db
			if d2 < min_d2[j]:
				min_d2[j] = d2
			var score: float = pow(maxf(1.0, pw[j]), 0.5) * min_d2[j]
			if score > best_score:
				best_score = score
				best_j = j
		cr[ci] = pr[best_j]
		cg[ci] = pg[best_j]
		cb[ci] = pb[best_j]

	return {"r": cr, "g": cg, "b": cb}


static func _argmax_float(arr: PackedFloat32Array) -> int:
	var best_i: int = 0
	var best_v: float = -1e18
	for i: int in arr.size():
		if arr[i] > best_v:
			best_v = arr[i]
			best_i = i
	return best_i


static func _luma(c: int) -> float:
	return (
		0.299 * float((c >> 16) & 0xFF)
		+ 0.587 * float((c >> 8) & 0xFF)
		+ 0.114 * float(c & 0xFF)
	)
