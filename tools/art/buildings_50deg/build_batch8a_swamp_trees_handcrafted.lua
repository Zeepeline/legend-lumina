-- ============================================================================
-- Legenda Lumina — Batch 8A: 5 Sheet Pohon Rawa Gaya Village Tajam (<= 24 warna)
-- Sumber anatomi: tree_tall{,_v2,_v3,_v4,_young}_sheet.png (18 warna, klaster daun tajam).
-- Teknik: PALET-SWAP 1:1 berbasis peringkat luminans (daun) & peringkat luminans (batang)
--         ke ramp zaitun-teal Rawa Senja (tanpa resize/blur) + sulur lumut gantung 2-px
--         per frame yang mengikuti goyangan kanopi.
-- Kanvas & grid frame wind-sway IDENTIK dengan sheet rawa lama (512x124 / 384x92, 8 frame).
-- 0 .py, 0 #000000, 0 semi-alpha.
-- ============================================================================

local BASE      = "/Users/herlambang/Documents/legend-lumina"
local NAT_DIR   = BASE .. "/godot/assets/art/nature"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch8a"

local function hex(h)
  h = h:gsub("#", "")
  return { tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) }
end

-- Ramp daun Rawa Senja (13 nada, gelap-murky -> sorotan sage-teal)
local LEAF_RAMP = {}
for _, h in ipairs({
  "#0f1f19", "#15281f", "#1b3125", "#213b2c", "#294733", "#31543a", "#3b6243",
  "#46704b", "#527f55", "#609060", "#72a26f", "#88b584", "#a3c99b",
}) do LEAF_RAMP[#LEAF_RAMP + 1] = hex(h) end

-- Ramp batang basah keabuan (4 nada, termasuk garis tepi batang)
local BARK_RAMP = {}
for _, h in ipairs({ "#1a1612", "#2e2622", "#47392f", "#66564a" }) do BARK_RAMP[#BARK_RAMP + 1] = hex(h) end

local MOSS_BODY = hex("#7f9b6c")
local MOSS_TIP  = hex("#b4c99c")
local MOSS_EDGE = hex("#15281f") -- sama dengan nada ramp daun ke-2 (tidak menambah warna baru)

local function lum(c) return 0.299 * c[1] + 0.587 * c[2] + 0.114 * c[3] end

local function hash(a, b, seed)
  local n = (a * 374761393 + b * 668265263 + seed * 1442695041) % 2147483647
  n = (n * 1103515245 + 12345) % 2147483647
  return (n % 10000) / 10000.0
end

local function count_colors(img)
  local seen, n = {}, 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 0 then
        local k = app.pixelColor.rgbaR(p)*65536 + app.pixelColor.rgbaG(p)*256 + app.pixelColor.rgbaB(p)
        if not seen[k] then seen[k] = true; n = n + 1 end
      end
    end
  end
  return n
end

-- Bangun peta warna sumber -> warna rawa untuk satu sheet (peringkat luminans per kelas)
local function build_color_map(src)
  local stats = {}
  for y = 0, src.height - 1 do
    for x = 0, src.width - 1 do
      local p = src:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 0 then
        local r, g, b = app.pixelColor.rgbaR(p), app.pixelColor.rgbaG(p), app.pixelColor.rgbaB(p)
        local k = r * 65536 + g * 256 + b
        local s = stats[k]
        if not s then s = { c = { r, g, b }, n = 0, ys = 0 }; stats[k] = s end
        s.n = s.n + 1; s.ys = s.ys + y
      end
    end
  end
  local leaf, bark = {}, {}
  for k, s in pairs(stats) do
    local my = s.ys / s.n
    local r, g, b = s.c[1], s.c[2], s.c[3]
    s.key = k
    if my >= src.height * 0.55 and r >= g - 8 then bark[#bark + 1] = s else leaf[#leaf + 1] = s end
  end
  table.sort(leaf, function(a, b) return lum(a.c) < lum(b.c) end)
  table.sort(bark, function(a, b) return lum(a.c) < lum(b.c) end)
  local map, is_bark = {}, {}
  for i, s in ipairs(leaf) do
    local t = (#leaf > 1) and ((i - 1) / (#leaf - 1)) or 0
    local idx = math.floor(t * (#LEAF_RAMP - 1) + 0.5) + 1
    map[s.key] = LEAF_RAMP[idx]
  end
  for i, s in ipairs(bark) do
    local t = (#bark > 1) and ((i - 1) / (#bark - 1)) or 0
    local idx = math.floor(t * (#BARK_RAMP - 1) + 0.5) + 1
    map[s.key] = BARK_RAMP[idx]
    is_bark[s.key] = true
  end
  return map, is_bark
end

local function build_swamp_sheet(src_name, out_name, seed, density, len_min, len_max)
  local src = Image{ fromFile = NAT_DIR .. "/" .. src_name .. ".png" }
  local W, H = src.width, src.height
  local frames = 8
  local fw = W // frames
  local dst = Image(W, H, ColorMode.RGB)
  dst:clear(Color{ r = 0, g = 0, b = 0, a = 0 })
  local cmap, barkset = build_color_map(src)

  local leafpx = {}
  for f = 0, frames - 1 do
    leafpx[f] = {}
    local ox = f * fw
    for x = 0, fw - 1 do
      leafpx[f][x] = {}
      for y = 0, H - 1 do
        local p = src:getPixel(ox + x, y)
        if app.pixelColor.rgbaA(p) > 0 then
          local k = app.pixelColor.rgbaR(p) * 65536 + app.pixelColor.rgbaG(p) * 256 + app.pixelColor.rgbaB(p)
          local c = cmap[k]
          dst:drawPixel(ox + x, y, Color{ r = c[1], g = c[2], b = c[3], a = 255 })
          leafpx[f][x][y] = not barkset[k]
        end
      end
    end
  end

  local limit_y = math.floor(H * 0.70)
  local function centroid(f)
    local sx, n = 0, 0
    for x = 0, fw - 1 do
      for y = 0, math.floor(H * 0.55) do
        if leafpx[f][x][y] then sx = sx + x; n = n + 1 end
      end
    end
    return n > 0 and (sx / n) or (fw / 2)
  end
  local c0 = centroid(0)

  -- Tepi bawah kanopi: piksel daun terendah pada kolom x (<= limit_y) yang di bawahnya transparan
  local function underside(f, x)
    local best = nil
    for y = 0, limit_y do
      if leafpx[f][x] and leafpx[f][x][y] then
        if y + 1 < H and app.pixelColor.rgbaA(src:getPixel(f * fw + x, y + 1)) == 0 then best = y end
      end
    end
    return best
  end

  local anchors = {}
  local x = 4
  while x < fw - 4 do
    if hash(x, 17, seed) < density then
      local ln = len_min + math.floor(hash(x, 29, seed) * (len_max - len_min + 1))
      anchors[#anchors + 1] = { x = x, len = ln }
      x = x + 4
    else
      x = x + 1
    end
  end

  local function put(ox, x, y, col)
    dst:drawPixel(ox + x, y, Color{ r = col[1], g = col[2], b = col[3], a = 255 })
  end
  local function free(ox, x, y)
    return x >= 0 and x < fw and y < H and app.pixelColor.rgbaA(src:getPixel(ox + x, y)) == 0
      and app.pixelColor.rgbaA(dst:getPixel(ox + x, y)) == 0
  end

  for f = 0, frames - 1 do
    local ox = f * fw
    local shift = math.floor(centroid(f) - c0 + 0.5)
    for _, a in ipairs(anchors) do
      local ax = a.x + shift
      local fx, fy = nil, nil
      for _, d in ipairs({ 0, 1, -1, 2, -2 }) do
        local cx = ax + d
        if cx >= 2 and cx < fw - 2 and not fx then
          local uy = underside(f, cx)
          if uy then fx, fy = cx, uy end
        end
      end
      if fx then
        for i = 1, a.len do
          local py = fy + i
          if not free(ox, fx, py) then break end
          local col = (i >= a.len) and MOSS_TIP or MOSS_BODY
          put(ox, fx, py, col)
          -- tepi gelap di kiri sulur agar terbaca di atas latar terang maupun gelap
          if free(ox, fx - 1, py) then put(ox, fx - 1, py, MOSS_EDGE) end
        end
        -- ujung bawah sulur diberi 1 piksel tepi gelap
        local ty = fy + a.len + 1
        if free(ox, fx, ty) then put(ox, fx, ty, MOSS_EDGE) end
      end
    end
  end

  local spr = Sprite(W, H, ColorMode.RGB)
  spr.layers[1].name = "SwampTreeSheet"
  spr:newCel(spr.layers[1], 1, dst, Point(0, 0))
  spr:saveAs(SRC_DIR .. "/" .. out_name .. ".aseprite")
  dst:saveAs(NAT_DIR .. "/" .. out_name .. ".png")
  dst:saveAs(PROOF_DIR .. "/" .. out_name .. "_after.png")
  spr:close()
  return dst, fw
end

local JOBS = {
  { "tree_tall_sheet",       "tree_tall_swamp_sheet",       11, 0.45, 5, 10 },
  { "tree_tall_v2_sheet",    "tree_tall_swamp_v2_sheet",    23, 0.52, 5, 11 },
  { "tree_tall_v3_sheet",    "tree_tall_swamp_v3_sheet",    37, 0.40, 4, 8 },
  { "tree_tall_v4_sheet",    "tree_tall_swamp_v4_sheet",    53, 0.48, 5, 11 },
  { "tree_tall_young_sheet", "tree_tall_swamp_young_sheet", 71, 0.32, 3, 6 },
}

local report, after, before = {}, {}, {}
for _, j in ipairs(JOBS) do
  before[j[2]] = Image{ fromFile = "/tmp/batch8a_before/" .. j[2] .. ".png" }
  local img, fw = build_swamp_sheet(j[1], j[2], j[3], j[4], j[5], j[6])
  after[j[2]] = { img = img, fw = fw }
  local line = string.format("%-30s %dx%d | BEFORE=%3d colors -> AFTER=%2d colors (8 frame @ %d px)",
    j[2], img.width, img.height, count_colors(before[j[2]]), count_colors(img), fw)
  report[#report + 1] = line
  print(line)
end

-- Bukti: Before / After (frame 1 & 5), + referensi tree_tall_sheet, diperbesar 2x (nearest)
local function blit_scaled(dst, src, sx, sy, sw, sh, dx, dy, k)
  for y = 0, sh - 1 do
    for x = 0, sw - 1 do
      local p = src:getPixel(sx + x, sy + y)
      if app.pixelColor.rgbaA(p) > 0 then
        for j = 0, k - 1 do for i = 0, k - 1 do dst:drawPixel(dx + x * k + i, dy + y * k + j, p) end end
      end
    end
  end
end

local K = 2
local cellw, cellh, pad = 70 * K, 128 * K, 10
local names = { "tree_tall_swamp_sheet", "tree_tall_swamp_v2_sheet", "tree_tall_swamp_v3_sheet", "tree_tall_swamp_v4_sheet", "tree_tall_swamp_young_sheet" }
local cols = #names + 1
local cmp = Image(pad + cols * (cellw + pad), pad * 4 + cellh * 3, ColorMode.RGB)
cmp:clear(Color{ r = 150, g = 150, b = 142, a = 255 })
local ref = Image{ fromFile = NAT_DIR .. "/tree_tall_sheet.png" }
for ci, nm in ipairs(names) do
  local cx = pad + (ci - 1) * (cellw + pad)
  local fw = after[nm].fw
  local fh = after[nm].img.height
  blit_scaled(cmp, before[nm], 0, 0, fw, fh, cx, pad + cellh - fh * K, K)
  blit_scaled(cmp, after[nm].img, 0, 0, fw, fh, cx, pad * 2 + cellh * 2 - fh * K, K)
  blit_scaled(cmp, after[nm].img, 4 * fw, 0, fw, fh, cx, pad * 3 + cellh * 3 - fh * K, K)
end
local rx = pad + (cols - 1) * (cellw + pad)
blit_scaled(cmp, ref, 0, 0, 64, 124, rx, pad * 2 + cellh * 2 - 124 * K, K)
cmp:saveAs(PROOF_DIR .. "/comparison_before_after_batch8a.png")

local full = Image(512, 124 * 2 + 8, ColorMode.RGB)
full:clear(Color{ r = 150, g = 150, b = 142, a = 255 })
full:drawImage(after["tree_tall_swamp_sheet"].img, Point(0, 0))
full:drawImage(after["tree_tall_swamp_v2_sheet"].img, Point(0, 132))
full:saveAs(PROOF_DIR .. "/swamp_sheets_full_1x.png")

local f = io.open(PROOF_DIR .. "/color_analysis.txt", "w")
if f then
  f:write("Legenda Lumina — Batch 8A Swamp Tree Sheets Color Analysis (Before vs After)\n")
  f:write("============================================================================\n")
  for _, l in ipairs(report) do f:write(l .. "\n") end
  f:close()
end
print("BATCH8A_SWAMP_TREES_OK")
