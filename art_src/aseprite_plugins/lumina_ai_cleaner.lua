-- Lumina AI Pixel Cleaner — Skrip Pendamping Aseprite
-- Membersihkan noise, over-shading, dan variasi warna berlebih pada gambar AI
-- baik untuk seluruh layer/cel maupun area yang sedang diseleksi (Cmd+Z undoable).

local WARM_INK = 0x2E1E22

local DESA_COZY_PALETTE = {
	0x2E1E22, 0xDC7A46, 0xBC5632, 0x8E3828, 0x5E2622,
	0xC4885E, 0x9A6642, 0x673827, 0x482A20,
	0xF2E0BC, 0xD4B690, 0xB49687, 0x967A66, 0x6C564A,
	0xF0C668, 0xD49442, 0x8A8482, 0x4A4648,
}

local function pack_rgb(r, g, b)
	return (r << 16) | (g << 8) | b
end

local function unpack_rgb(c)
	return (c >> 16) & 0xFF, (c >> 8) & 0xFF, c & 0xFF
end

local function luma(c)
	local r, g, b = unpack_rgb(c)
	return 0.299 * r + 0.587 * g + 0.114 * b
end

local function pdist2(c1, c2)
	local r1, g1, b1 = unpack_rgb(c1)
	local r2, g2, b2 = unpack_rgb(c2)
	local dr = r1 - r2
	local dg = g1 - g2
	local db = b1 - b2
	return 2.0 * dr * dr + 4.0 * dg * dg + 3.0 * db * db
end

local function most_common(counts)
	local best_k, best_v = nil, -1
	for k, v in pairs(counts) do
		if v > best_v then
			best_v = v
			best_k = k
		end
	end
	return best_k, best_v
end

local function is_nfx_glass(c)
	local r, g, b = unpack_rgb(c)
	local vmax = math.max(r, g, b)
	local blue_pane = (b > r + 10) and (b * 100 >= g * 88) and (vmax >= 36) and (vmax < 220)
	local stained = (r > g + 13) and (b > g + 8) and (vmax >= 30) and (vmax <= 72)
	return blue_pane or stained
end

local function run_kmeans(packed, editable, n_pix, k)
	local raw_counts = {}
	local uniq_cnt = 0
	for i = 1, n_pix do
		if editable[i] then
			local c = packed[i]
			if not raw_counts[c] then
				uniq_cnt = uniq_cnt + 1
				raw_counts[c] = 1
			else
				raw_counts[c] = raw_counts[c] + 1
			end
		end
	end
	if uniq_cnt <= k or k <= 0 then
		return
	end

	-- Pre-binning 5-bit per kanal agar tetap instan untuk puluhan ribu warna AI
	local pts_r, pts_g, pts_b, pts_w = {}, {}, {}, {}
	local n_pts = 0
	if uniq_cnt > 384 then
		local bins = {}
		for c, cnt in pairs(raw_counts) do
			local r, g, b = unpack_rgb(c)
			local bk = ((r >> 3) << 10) | ((g >> 3) << 5) | (b >> 3)
			local acc = bins[bk]
			if not acc then
				acc = {0.0, 0.0, 0.0, 0.0}
				bins[bk] = acc
			end
			acc[1] = acc[1] + r * cnt
			acc[2] = acc[2] + g * cnt
			acc[3] = acc[3] + b * cnt
			acc[4] = acc[4] + cnt
		end
		for _, acc in pairs(bins) do
			n_pts = n_pts + 1
			pts_r[n_pts] = acc[1] / acc[4]
			pts_g[n_pts] = acc[2] / acc[4]
			pts_b[n_pts] = acc[3] / acc[4]
			pts_w[n_pts] = acc[4]
		end
	end
	if n_pts < k then
		pts_r, pts_g, pts_b, pts_w = {}, {}, {}, {}
		n_pts = 0
		for c, cnt in pairs(raw_counts) do
			local r, g, b = unpack_rgb(c)
			n_pts = n_pts + 1
			pts_r[n_pts] = r
			pts_g[n_pts] = g
			pts_b[n_pts] = b
			pts_w[n_pts] = cnt
		end
	end

	local actual_k = math.min(k, n_pts)
	local cr, cg, cb = {}, {}, {}
	local first_j, first_w = 1, -1.0
	for j = 1, n_pts do
		if pts_w[j] > first_w then
			first_w = pts_w[j]
			first_j = j
		end
	end
	cr[1], cg[1], cb[1] = pts_r[first_j], pts_g[first_j], pts_b[first_j]

	local min_d2 = {}
	for j = 1, n_pts do
		min_d2[j] = 1e18
	end
	for ci = 2, actual_k do
		local pr, pg, pb = cr[ci - 1], cg[ci - 1], cb[ci - 1]
		local best_j, best_sc = 1, -1.0
		for j = 1, n_pts do
			local dr, dg, db = pts_r[j] - pr, pts_g[j] - pg, pts_b[j] - pb
			local d2 = 2.0 * dr * dr + 4.0 * dg * dg + 3.0 * db * db
			if d2 < min_d2[j] then
				min_d2[j] = d2
			end
			local sc = math.sqrt(math.max(1.0, pts_w[j])) * min_d2[j]
			if sc > best_sc then
				best_sc = sc
				best_j = j
			end
		end
		cr[ci], cg[ci], cb[ci] = pts_r[best_j], pts_g[best_j], pts_b[best_j]
	end

	local assign = {}
	for _ = 1, 10 do
		local changed = false
		local err = {}
		for j = 1, n_pts do
			local best_ci, best_d2 = 1, 1e18
			for ci = 1, actual_k do
				local dr, dg, db = pts_r[j] - cr[ci], pts_g[j] - cg[ci], pts_b[j] - cb[ci]
				local d2 = 2.0 * dr * dr + 4.0 * dg * dg + 3.0 * db * db
				if d2 < best_d2 then
					best_d2 = d2
					best_ci = ci
				end
			end
			if assign[j] ~= best_ci then
				assign[j] = best_ci
				changed = true
			end
			err[j] = pts_w[j] * best_d2
		end
		local sr, sg, sb, sw = {}, {}, {}, {}
		for ci = 1, actual_k do
			sr[ci], sg[ci], sb[ci], sw[ci] = 0.0, 0.0, 0.0, 0.0
		end
		for j = 1, n_pts do
			local ci = assign[j]
			local wj = pts_w[j]
			sr[ci] = sr[ci] + pts_r[j] * wj
			sg[ci] = sg[ci] + pts_g[j] * wj
			sb[ci] = sb[ci] + pts_b[j] * wj
			sw[ci] = sw[ci] + wj
		end
		for ci = 1, actual_k do
			if sw[ci] > 0.0 then
				cr[ci], cg[ci], cb[ci] = sr[ci] / sw[ci], sg[ci] / sw[ci], sb[ci] / sw[ci]
			else
				local wj, we = 1, -1.0
				for j = 1, n_pts do
					if err[j] > we then
						we = err[j]
						wj = j
					end
				end
				cr[ci], cg[ci], cb[ci] = pts_r[wj], pts_g[wj], pts_b[wj]
				err[wj] = -1.0
			end
		end
		if not changed then
			break
		end
	end

	local pal = {}
	for ci = 1, actual_k do
		local ri = math.max(0, math.min(255, math.floor(cr[ci] + 0.5)))
		local gi = math.max(0, math.min(255, math.floor(cg[ci] + 0.5)))
		local bi = math.max(0, math.min(255, math.floor(cb[ci] + 0.5)))
		pal[#pal + 1] = pack_rgb(ri, gi, bi)
	end

	local remap = {}
	for i = 1, n_pix do
		if editable[i] then
			local c = packed[i]
			local m = remap[c]
			if not m then
				local best_p, best_d2 = pal[1], 1e18
				for pi = 1, #pal do
					local d2 = pdist2(c, pal[pi])
					if d2 < best_d2 then
						best_d2 = d2
						best_p = pal[pi]
					end
				end
				m = best_p
				remap[c] = m
			end
			packed[i] = m
		end
	end
end

local function snap_palette(packed, editable, n_pix, pal)
	if #pal == 0 then
		return
	end
	local remap = {}
	for i = 1, n_pix do
		if editable[i] then
			local c = packed[i]
			local m = remap[c]
			if not m then
				local best_p, best_d2 = pal[1], 1e18
				for pi = 1, #pal do
					local d2 = pdist2(c, pal[pi])
					if d2 < best_d2 then
						best_d2 = d2
						best_p = pal[pi]
					end
				end
				m = best_p
				remap[c] = m
			end
			packed[i] = m
		end
	end
end

local function same_material(c1, c2, chroma_tol, lum_tol)
	local r1, g1, b1 = unpack_rgb(c1)
	local r2, g2, b2 = unpack_rgb(c2)
	local dr, dg, db = r1 - r2, g1 - g2, b1 - b2
	if (2.0 * dr * dr + 4.0 * dg * dg + 3.0 * db * db) <= (95.0 * 95.0) then
		return true
	end
	if math.abs(luma(c1) - luma(c2)) > lum_tol then
		return false
	end
	local dm = (dr + dg + db) / 3.0
	local cr, cg, cb = dr - dm, dg - dm, db - dm
	return (2.0 * cr * cr + 4.0 * cg * cg + 3.0 * cb * cb) <= (chroma_tol * chroma_tol)
end

local function detect_soft_seams(packed, alpha, active, outline_mask, nfx_mask, cw, ch, outline_lum)
	local seam = {}
	if cw < 3 or ch < 3 then
		return seam
	end
	local lums = {}
	for i = 1, cw * ch do
		lums[i] = alpha[i] and luma(packed[i]) or 255.0
	end
	local max_seam_lum = outline_lum + 40.0
	for ly = 1, ch - 2 do
		local row = ly * cw
		for lx = 1, cw - 2 do
			local idx = row + lx + 1
			if active[idx] and alpha[idx] and not outline_mask[idx] and not nfx_mask[idx] then
				local lc = lums[idx]
				if lc <= max_seam_lum then
					local v_flank = (
						alpha[idx - 1] and alpha[idx + 1]
						and lums[idx - 1] >= lc + 15.0 and lums[idx + 1] >= lc + 15.0
					)
					local v_cont = (
						outline_mask[idx - cw] or outline_mask[idx + cw]
						or (alpha[idx - cw] and lums[idx - cw] <= lc + 12.0)
						or (alpha[idx + cw] and lums[idx + cw] <= lc + 12.0)
					)
					local h_flank = (
						alpha[idx - cw] and alpha[idx + cw]
						and lums[idx - cw] >= lc + 15.0 and lums[idx + cw] >= lc + 15.0
					)
					local h_cont = (
						outline_mask[idx - 1] or outline_mask[idx + 1]
						or (alpha[idx - 1] and lums[idx - 1] <= lc + 12.0)
						or (alpha[idx + 1] and lums[idx + 1] <= lc + 12.0)
					)
					if (v_flank and v_cont) or (h_flank and h_cont) then
						seam[idx] = true
					end
				end
			end
		end
	end
	return seam
end

local function flatten_single_cell(packed, cell_open, cell, cw, ch, level, chroma_tol, lum_tol)
	local in_rim, rim, core = {}, {}, {}
	for _, u in ipairs(cell) do
		local ux = (u - 1) % cw
		local uy = math.floor((u - 1) / cw)
		local on_edge = (
			ux == 0 or ux + 1 >= cw or uy == 0 or uy + 1 >= ch
			or not cell_open[u - 1] or not cell_open[u + 1]
			or not cell_open[u - cw] or not cell_open[u + cw]
		)
		if on_edge then
			in_rim[u] = true
			rim[#rim + 1] = u
		else
			core[#core + 1] = u
		end
	end

	local base_cnt = {}
	local src_base = (#core >= 6) and core or cell
	for _, u in ipairs(src_base) do
		local c = packed[u]
		base_cnt[c] = (base_cnt[c] or 0) + 1
	end
	local base_col = most_common(base_cnt)
	if not base_col then
		return
	end
	local base_lum = luma(base_col)

	local coh = 0
	for _, u in ipairs(cell) do
		if same_material(packed[u], base_col, chroma_tol, lum_tol) then
			coh = coh + 1
		end
	end
	if coh < 0.65 * #cell then
		return
	end

	local rim2, in_rim2 = {}, {}
	for _, u in ipairs(core) do
		if in_rim[u - 1] or in_rim[u + 1] or in_rim[u - cw] or in_rim[u + cw] then
			in_rim2[u] = true
			rim2[#rim2 + 1] = u
		end
	end

	local hi_cnt, lo_cnt = {}, {}
	for _, u in ipairs(rim) do
		local c = packed[u]
		if same_material(c, base_col, chroma_tol, lum_tol) then
			local lc = luma(c)
			if lc >= base_lum + 8.0 then
				hi_cnt[c] = (hi_cnt[c] or 0) + 1
			elseif lc <= base_lum - 12.0 then
				lo_cnt[c] = (lo_cnt[c] or 0) + 1
			end
		end
	end
	if level <= 2 then
		for _, u in ipairs(rim2) do
			local c = packed[u]
			if same_material(c, base_col, chroma_tol, lum_tol) and luma(c) >= base_lum + 8.0 then
				hi_cnt[c] = (hi_cnt[c] or 0) + 1
			end
		end
	end

	local hi_col, hi_n = most_common(hi_cnt)
	if not hi_col or hi_n < 2 then
		hi_col = nil
	end
	local lo_col, lo_n = most_common(lo_cnt)
	if not lo_col or lo_n < 2 then
		lo_col = nil
	end

	local keep_rim2_hi = {}
	if level <= 2 and hi_col and #rim2 > 0 then
		local hi_r2 = {}
		for _, u in ipairs(rim2) do
			local c = packed[u]
			if same_material(c, base_col, chroma_tol, lum_tol) and luma(c) >= base_lum + 8.0 then
				hi_r2[u] = true
			end
		end
		local r2_vis = {}
		for s, _ in pairs(hi_r2) do
			if not r2_vis[s] then
				local cq = {s}
				local h2 = 1
				r2_vis[s] = true
				while h2 <= #cq do
					local cu = cq[h2]
					h2 = h2 + 1
					local cx = (cu - 1) % cw
					local cy = math.floor((cu - 1) / cw)
					for _, o in ipairs({{-1, 0}, {1, 0}, {0, -1}, {0, 1}}) do
						local nx, ny = cx + o[1], cy + o[2]
						if nx >= 0 and nx < cw and ny >= 0 and ny < ch then
							local ni = ny * cw + nx + 1
							if hi_r2[ni] and not r2_vis[ni] then
								r2_vis[ni] = true
								cq[#cq + 1] = ni
							end
						end
					end
				end
				if #cq >= 4 then
					for _, ku in ipairs(cq) do
						keep_rim2_hi[ku] = true
					end
				end
			end
		end
	end

	for _, u in ipairs(core) do
		if keep_rim2_hi[u] and hi_col then
			packed[u] = hi_col
		elseif same_material(packed[u], base_col, chroma_tol, lum_tol) then
			packed[u] = base_col
		end
	end

	local rim_class = {}
	for _, u in ipairs(rim) do
		local c = packed[u]
		if not same_material(c, base_col, chroma_tol, lum_tol) then
			rim_class[u] = c
		else
			local lc = luma(c)
			if hi_col and lc >= base_lum + 8.0 then
				rim_class[u] = hi_col
			elseif lo_col and lc <= base_lum - 12.0 and level <= 2 then
				rim_class[u] = lo_col
			else
				rim_class[u] = base_col
			end
		end
	end

	for _, u in ipairs(rim) do
		local rc = rim_class[u]
		if rc ~= base_col and (rc == hi_col or rc == lo_col) then
			local ux = (u - 1) % cw
			local uy = math.floor((u - 1) / cw)
			local orth_partners = 0
			for _, o in ipairs({{-1, 0}, {1, 0}, {0, -1}, {0, 1}}) do
				local nx, ny = ux + o[1], uy + o[2]
				if nx >= 0 and nx < cw and ny >= 0 and ny < ch then
					local ni = ny * cw + nx + 1
					if (in_rim[ni] and rim_class[ni] == rc) or (rc == hi_col and keep_rim2_hi[ni]) then
						orth_partners = orth_partners + 1
					end
				end
			end
			if orth_partners == 0 then
				rc = base_col
			end
		end
		packed[u] = rc
	end
end

local function flatten_cells(packed, editable, seam_mask, cw, ch, level)
	local total = cw * ch
	local cell_open = {}
	for i = 1, total do
		if editable[i] and not seam_mask[i] then
			cell_open[i] = true
		end
	end

	local chroma_tol = (level == 1) and 44.0 or ((level == 2) and 56.0 or 72.0)
	local lum_tol = (level == 1) and 80.0 or ((level == 2) and 105.0 or 135.0)
	local max_cell_area = (level == 1) and 320 or ((level == 2) and 520 or 800)
	local blob_max = (level == 1) and 8 or ((level == 2) and 16 or 28)
	local pre_passes = (level == 1) and 1 or 2

	for _ = 1, pre_passes do
		local upd = {}
		for ly = 0, ch - 1 do
			local row = ly * cw
			for lx = 0, cw - 1 do
				local idx = row + lx + 1
				if cell_open[idx] then
					local cur = packed[idx]
					local nb, same_n = {}, 0
					for dy = -1, 1 do
						local ny = ly + dy
						if ny >= 0 and ny < ch then
							local nrow = ny * cw
							for dx = -1, 1 do
								if not (dy == 0 and dx == 0) then
									local nx = lx + dx
									if nx >= 0 and nx < cw then
										local ni = nrow + nx + 1
										if cell_open[ni] then
											local nc = packed[ni]
											if nc == cur then
												same_n = same_n + 1
											end
											if same_material(cur, nc, chroma_tol, lum_tol) then
												nb[nc] = (nb[nc] or 0) + 1
											end
										end
									end
								end
							end
						end
					end
					if same_n <= 2 then
						local tc, tcnt = most_common(nb)
						if tc and tc ~= cur and tcnt >= 4 then
							upd[idx] = tc
						end
					end
				end
			end
		end
		for idx, nc in pairs(upd) do
			packed[idx] = nc
		end
	end

	local vis = {}
	for s = 1, total do
		if cell_open[s] and not vis[s] then
			local cell = {s}
			local head = 1
			vis[s] = true
			local minx, maxx, miny, maxy = cw, 0, ch, 0
			while head <= #cell do
				local u = cell[head]
				head = head + 1
				local ux = (u - 1) % cw
				local uy = math.floor((u - 1) / cw)
				if ux < minx then minx = ux end
				if ux > maxx then maxx = ux end
				if uy < miny then miny = uy end
				if uy > maxy then maxy = uy end
				if ux > 0 and cell_open[u - 1] and not vis[u - 1] then
					vis[u - 1] = true
					cell[#cell + 1] = u - 1
				end
				if ux + 1 < cw and cell_open[u + 1] and not vis[u + 1] then
					vis[u + 1] = true
					cell[#cell + 1] = u + 1
				end
				if uy > 0 and cell_open[u - cw] and not vis[u - cw] then
					vis[u - cw] = true
					cell[#cell + 1] = u - cw
				end
				if uy + 1 < ch and cell_open[u + cw] and not vis[u + cw] then
					vis[u + cw] = true
					cell[#cell + 1] = u + cw
				end
			end
			local area = #cell
			local bw, bh = maxx - minx + 1, maxy - miny + 1
			local is_compact = (area <= max_cell_area) or (math.min(bw, bh) <= 12 and area <= 1400)
			if is_compact and area >= 4 then
				flatten_single_cell(packed, cell_open, cell, cw, ch, level, chroma_tol, lum_tol)
			end
		end
	end

	local bvis, bupd = {}, {}
	for s = 1, total do
		if cell_open[s] and not bvis[s] then
			local sc = packed[s]
			local comp = {s}
			local head = 1
			local nbr = {}
			bvis[s] = true
			while head <= #comp do
				local u = comp[head]
				head = head + 1
				local ux = (u - 1) % cw
				local uy = math.floor((u - 1) / cw)
				for _, o in ipairs({{-1, 0}, {1, 0}, {0, -1}, {0, 1}}) do
					local nx, ny = ux + o[1], uy + o[2]
					if nx >= 0 and nx < cw and ny >= 0 and ny < ch then
						local ni = ny * cw + nx + 1
						if cell_open[ni] then
							local nc = packed[ni]
							if nc == sc then
								if not bvis[ni] then
									bvis[ni] = true
									comp[#comp + 1] = ni
								end
							elseif same_material(sc, nc, chroma_tol, lum_tol) then
								nbr[nc] = (nbr[nc] or 0) + 1
							end
						end
					end
				end
			end
			if #comp <= blob_max then
				local tc, tcnt = most_common(nbr)
				if tc and tcnt >= math.max(3, #comp) then
					for _, cu in ipairs(comp) do
						bupd[cu] = tc
					end
				end
			end
		end
	end
	for idx, nc in pairs(bupd) do
		packed[idx] = nc
	end
end

local function clean_cel(cel, sprite, cfg)
	local img = Image(cel.image)
	local cw, ch = img.width, img.height
	local cx0, cy0 = cel.position.x, cel.position.y
	local sel = sprite.selection
	local use_sel = sel and not sel.isEmpty

	local n_pix = cw * ch
	local alpha, packed, active = {}, {}, {}
	local outline_mask, nfx_mask, editable = {}, {}, {}

	for ly = 0, ch - 1 do
		for lx = 0, cw - 1 do
			local idx = ly * cw + lx + 1
			local px = img:getPixel(lx, ly)
			local a = app.pixelColor.rgbaA(px)
			local r = app.pixelColor.rgbaR(px)
			local g = app.pixelColor.rgbaG(px)
			local b = app.pixelColor.rgbaB(px)
			local in_sel = (not use_sel) or sel:contains(cx0 + lx, cy0 + ly)
			active[idx] = in_sel
			if a >= 128 then
				alpha[idx] = true
				local pc = pack_rgb(r, g, b)
				if cfg.replace_black and in_sel and pc == 0 then
					pc = WARM_INK
				end
				packed[idx] = pc
			else
				alpha[idx] = false
				packed[idx] = 0
			end
		end
	end

	for i = 1, n_pix do
		if alpha[i] and active[i] then
			if cfg.lock_night_glass and is_nfx_glass(packed[i]) then
				nfx_mask[i] = true
			elseif luma(packed[i]) <= cfg.outline_lum then
				outline_mask[i] = true
			else
				editable[i] = true
			end
		end
	end

	if cfg.absorb_specks then
		local dark_upd = {}
		for ly = 1, ch - 2 do
			for lx = 1, cw - 2 do
				local idx = ly * cw + lx + 1
				if outline_mask[idx] and active[idx] then
					local n_left, n_right = idx - 1, idx + 1
					local n_up, n_down = idx - cw, idx + cw
					if alpha[n_left] and alpha[n_right] and alpha[n_up] and alpha[n_down] then
						local out_nb, fill_cnt = 0, 0
						local fill_cols = {}
						for _, ni in ipairs({n_left, n_right, n_up, n_down}) do
							if outline_mask[ni] then
								out_nb = out_nb + 1
							elseif editable[ni] then
								local nc = packed[ni]
								fill_cols[nc] = (fill_cols[nc] or 0) + 1
								fill_cnt = fill_cnt + 1
							end
						end
						if out_nb == 0 and fill_cnt >= 3 then
							local top_fill = most_common(fill_cols)
							if top_fill then
								dark_upd[idx] = top_fill
							end
						end
					end
				end
			end
		end
		for idx, nc in pairs(dark_upd) do
			packed[idx] = nc
			outline_mask[idx] = nil
			editable[idx] = true
		end
	end

	local flatten_level = cfg.flatten_level or 0
	local seam_mask = {}
	if flatten_level >= 1 then
		seam_mask = detect_soft_seams(packed, alpha, active, outline_mask, nfx_mask, cw, ch, cfg.outline_lum)
	end

	if cfg.unify_grout then
		local gcounts = {}
		for i = 1, n_pix do
			if outline_mask[i] then
				local c = packed[i]
				gcounts[c] = (gcounts[c] or 0) + 1
			end
		end
		local dom = most_common(gcounts)
		if dom then
			if dom == 0 and cfg.replace_black then
				dom = WARM_INK
			end
			for i = 1, n_pix do
				if outline_mask[i] then
					packed[i] = dom
				end
			end
		end
	end

	if cfg.mode == "Auto K-Means++ (N Warna)" then
		local k_target = cfg.k_colors
		if next(outline_mask) ~= nil then
			k_target = math.max(2, cfg.k_colors - 1)
		end
		run_kmeans(packed, editable, n_pix, k_target)
	elseif cfg.mode == "Snap ke Palet Aseprite Aktif" then
		local spal = sprite.palettes[1]
		local list = {}
		for pi = 0, #spal - 1 do
			local pc = spal:getColor(pi)
			if pc.alpha >= 128 then
				list[#list + 1] = pack_rgb(pc.red, pc.green, pc.blue)
			end
		end
		snap_palette(packed, editable, n_pix, list)
	elseif cfg.mode == "Palet Desa Lumina Cozy (18w)" then
		snap_palette(packed, editable, n_pix, DESA_COZY_PALETTE)
	end

	if flatten_level >= 1 then
		flatten_cells(packed, editable, seam_mask, cw, ch, flatten_level)
	end

	if cfg.majority_filter then
		local upd = {}
		for ly = 0, ch - 1 do
			for lx = 0, cw - 1 do
				local idx = ly * cw + lx + 1
				if editable[idx] and not seam_mask[idx] then
					local cur = packed[idx]
					local counts, cur_nb, valid_n = {}, 0, 0
					for dy = -1, 1 do
						local ny = ly + dy
						if ny >= 0 and ny < ch then
							for dx = -1, 1 do
								if not (dy == 0 and dx == 0) then
									local nx = lx + dx
									if nx >= 0 and nx < cw then
										local ni = ny * cw + nx + 1
										if alpha[ni] and not outline_mask[ni] and not nfx_mask[ni] and not seam_mask[ni] then
											local nc = packed[ni]
											if nc == cur then
												cur_nb = cur_nb + 1
											end
											counts[nc] = (counts[nc] or 0) + 1
											valid_n = valid_n + 1
										end
									end
								end
							end
						end
					end
					if valid_n >= 5 and cur_nb <= 1 then
						local tc, tcnt = most_common(counts)
						if tc and tc ~= cur and tcnt >= 5 then
							upd[idx] = tc
						end
					end
				end
			end
		end
		for idx, nc in pairs(upd) do
			packed[idx] = nc
		end
	end

	if cfg.absorb_specks then
		for _ = 1, 2 do
			local upd = {}
			for ly = 0, ch - 1 do
				for lx = 0, cw - 1 do
					local idx = ly * cw + lx + 1
					if editable[idx] and not seam_mask[idx] then
						local cur = packed[idx]
						local has_same = false
						local nbr4 = {}
						local offs = {{0, -1}, {0, 1}, {-1, 0}, {1, 0}}
						for _, o in ipairs(offs) do
							local nx, ny = lx + o[1], ly + o[2]
							if nx >= 0 and nx < cw and ny >= 0 and ny < ch then
								local ni = ny * cw + nx + 1
								if alpha[ni] then
									local nc = packed[ni]
									if nc == cur then
										has_same = true
										break
									elseif not outline_mask[ni] and not nfx_mask[ni] and not seam_mask[ni] then
										nbr4[nc] = (nbr4[nc] or 0) + 1
									end
								end
							end
						end
						if not has_same then
							local tc, tcnt = most_common(nbr4)
							if tc and (tcnt >= 3 or pdist2(cur, tc) <= 135.0 * 135.0) then
								upd[idx] = tc
							end
						end
					end
				end
			end
			for idx, nc in pairs(upd) do
				packed[idx] = nc
			end
		end
	end

	for ly = 0, ch - 1 do
		for lx = 0, cw - 1 do
			local idx = ly * cw + lx + 1
			if active[idx] then
				if alpha[idx] then
					local r, g, b = unpack_rgb(packed[idx])
					img:putPixel(lx, ly, app.pixelColor.rgba(r, g, b, 255))
				else
					img:putPixel(lx, ly, app.pixelColor.rgba(0, 0, 0, 0))
				end
			end
		end
	end
	cel.image = img
end

local sprite = app.activeSprite
if not sprite then
	app.alert("Buka gambar/sprite dulu di Aseprite sebelum menjalankan Lumina AI Pixel Cleaner.")
	return
end
if sprite.colorMode ~= ColorMode.RGB then
	app.alert("Mohon ubah Color Mode sprite menjadi RGB dulu (Sprite -> Color Mode -> RGB).")
	return
end
local cel = app.activeCel
if not cel then
	app.alert("Pilih layer/cel aktif terlebih dahulu.")
	return
end

local dlg = Dialog("Lumina AI Pixel Cleaner")
dlg:combobox({
	id = "mode",
	label = "Mode Palet:",
	option = "Auto K-Means++ (N Warna)",
	options = {
		"Auto K-Means++ (N Warna)",
		"Snap ke Palet Aseprite Aktif",
		"Palet Desa Lumina Cozy (18w)",
	},
})
dlg:combobox({
	id = "cell_flatten",
	label = "Ratakan Bidang:",
	option = "2 - Rapi Blok (Rekomendasi)",
	options = {
		"0 - Mati",
		"1 - Halus (Jaga Bevel)",
		"2 - Rapi Blok (Rekomendasi)",
		"3 - Super Rata (Cel Flat)",
	},
})
dlg:slider({id = "k_colors", label = "Jumlah Warna (K-Means):", min = 3, max = 32, value = 12})
dlg:slider({id = "outline_lum", label = "Batas Gelap Sela (L):", min = 20, max = 70, value = 46})
dlg:check({id = "unify_grout", text = "Satukan Sela/Outline Gelap jadi 1 Warna", selected = true})
dlg:check({id = "majority_filter", text = "Filter Mayoritas 3x3 (Ratakan Bercak)", selected = true})
dlg:check({id = "absorb_specks", text = "Serap Bintik 1px Kontras Tinggi", selected = true})
dlg:check({id = "lock_night_glass", text = "Kunci Kaca Biru NightLightFx", selected = false})
dlg:check({id = "replace_black", text = "Ganti #000000 -> Tinta Hangat #2E1E22", selected = true})
dlg:separator()
dlg:button({
	id = "run",
	text = "Bersihkan (Area Seleksi / Layer)",
	focus = true,
	onclick = function()
		local cur_sp = app.activeSprite
		local cur_cel = app.activeCel
		if not cur_sp or not cur_cel then
			app.alert("Pilih sprite/layer aktif terlebih dahulu.")
			return
		end
		if cur_sp.colorMode ~= ColorMode.RGB then
			app.alert("Mohon ubah Color Mode sprite menjadi RGB dulu.")
			return
		end
		local d = dlg.data
		local f_str = d.cell_flatten or "2 - Rapi Blok (Rekomendasi)"
		local flatten_level = 2
		if f_str:sub(1, 1) == "0" then
			flatten_level = 0
		elseif f_str:sub(1, 1) == "1" then
			flatten_level = 1
		elseif f_str:sub(1, 1) == "3" then
			flatten_level = 3
		end
		local cfg = {
			mode = d.mode,
			flatten_level = flatten_level,
			k_colors = d.k_colors,
			outline_lum = d.outline_lum,
			unify_grout = d.unify_grout,
			majority_filter = d.majority_filter,
			absorb_specks = d.absorb_specks,
			lock_night_glass = d.lock_night_glass,
			replace_black = d.replace_black,
		}
		app.transaction("Lumina AI Pixel Cleaner", function()
			clean_cel(cur_cel, cur_sp, cfg)
		end)
		app.refresh()
	end,
})
dlg:button({id = "close", text = "Tutup"})
dlg:show({wait = false})
