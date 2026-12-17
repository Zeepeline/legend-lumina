-- Native Aseprite Lua Builder: Batch 1 — 6 Redesign Bangunan 50° Ortogonal Gaya Village
-- Patokan: house_arka (294x277) & house_cottage (200x235)
-- Menghasilkan 6 berkas .aseprite 4-layer (PorchFloor, Body, FrontRailing, Roof),
-- ekspor PNG per layer ke godot/assets/art/buildings/layered/, serta lembar 3 bukti wajib!

local REPO = "/Users/herlambang/Documents/legend-lumina"
local SRC_DIR = REPO .. "/tools/art/buildings_50deg"
local OUT_DIR = REPO .. "/godot/assets/art/buildings/layered"
local PROOF_DIR = REPO .. "/docs/previews/buildings_50deg_batch1"

-- Pastikan direktori ada
app.fs.makeAllDirectories(SRC_DIR)
app.fs.makeAllDirectories(OUT_DIR)
app.fs.makeAllDirectories(PROOF_DIR)

-- Palet Eksak Village (diekstrak dari analyze_colors house_arka_body & house_arka_roof)
local function hex(s)
  local r = tonumber(s:sub(2, 3), 16)
  local g = tonumber(s:sub(4, 5), 16)
  local b = tonumber(s:sub(6, 7), 16)
  return Color{ r = r, g = g, b = b, a = 255 }
end

local C = {
  CLEAR    = Color{ r = 0, g = 0, b = 0, a = 0 },
  OUT      = hex("#360501"),
  DARK_OUT = hex("#2e1e22"),
  MORTAR   = hex("#570200"),
  WALL     = hex("#e6cca7"),
  WALL_SH  = hex("#d6b892"),
  WALL_HI  = hex("#feeed8"),
  WOOD_D2  = hex("#5d2214"),
  WOOD_D1  = hex("#673827"),
  WOOD_M1  = hex("#70462e"),
  WOOD_M2  = hex("#9d5532"),
  WOOD_L1  = hex("#a06a51"),
  WOOD_HI  = hex("#b28a6b"),
  TILE_D2  = hex("#8f3015"),
  TILE_D1  = hex("#a94322"),
  TILE_M   = hex("#c4552c"),
  TILE_L1  = hex("#d56f4d"),
  TILE_HI  = hex("#e39163"),
  STONE_D  = hex("#4a4648"),
  STONE_G  = hex("#6e686a"),
  STONE_B  = hex("#74574a"),
  GLASS_D  = hex("#2c556e"),
  GLASS_M  = hex("#4286a6"),
  GLASS_L  = hex("#68b4cc"),
  GLASS_HI = hex("#92ccd8"),
  LEAF_D   = hex("#3d5b1e"),
  LEAF_L   = hex("#7d9255"),
  FLW_P    = hex("#ffb2c4"),
  SLATE_D2 = hex("#1f3548"),
  SLATE_D1 = hex("#2c556e"),
  SLATE_M  = hex("#4286a6"),
  SLATE_L1 = hex("#68b4cc"),
  SLATE_HI = hex("#92ccd8"),
  GOLD_M   = hex("#d58f3a"),
}

-- Helpers dasar piksel
local function px(img, x, y, col)
  x = math.floor(x)
  y = math.floor(y)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then
    img:drawPixel(x, y, col)
  end
end

local function rect(img, x, y, w, h, col)
  local x0 = math.max(0, math.floor(x))
  local y0 = math.max(0, math.floor(y))
  local x1 = math.min(img.width - 1, math.floor(x + w) - 1)
  local y1 = math.min(img.height - 1, math.floor(y + h) - 1)
  for py = y0, y1 do
    for px_i = x0, x1 do
      img:drawPixel(px_i, py, col)
    end
  end
end

local function box(img, x, y, w, h, fill, border)
  rect(img, x, y, w, h, fill)
  local b = border or C.OUT
  rect(img, x, y, w, 1, b)
  rect(img, x, y + h - 1, w, 1, b)
  rect(img, x, y, 1, h, b)
  rect(img, x + w - 1, y, 1, h, b)
end

local function hline(img, x, y, len, col)
  rect(img, x, y, len, 1, col)
end

local function vline(img, x, y, len, col)
  rect(img, x, y, 1, len, col)
end

local function hash2(a, b)
  local n = (a * 374761393 + b * 668265263) % 2147483647
  n = ((n * 1274126177) % 2147483647)
  return math.abs(n)
end

-- Tiang kayu vertikal gaya Village (7px lebar, highlight kiri, bayangan kanan)
local function draw_post(img, x, y, h, w)
  w = w or 7
  box(img, x, y, w, h, C.WOOD_M2, C.OUT)
  vline(img, x + 1, y + 1, h - 2, C.WOOD_HI)
  vline(img, x + 2, y + 1, h - 2, C.WOOD_L1)
  vline(img, x + w - 2, y + 1, h - 2, C.WOOD_D2)
  for py = y + 6, y + h - 4, 9 do
    px(img, x + 3, py, C.WOOD_D1)
    px(img, x + 3, py + 1, C.WOOD_D1)
  end
end

-- Balok kayu horizontal gaya Village
local function draw_beam(img, x, y, w, h)
  h = h or 6
  box(img, x, y, w, h, C.WOOD_M2, C.OUT)
  hline(img, x + 1, y + 1, w - 2, C.WOOD_HI)
  hline(img, x + 1, y + h - 2, w - 2, C.WOOD_D2)
  for px_i = x + 10, x + w - 8, 16 do
    px(img, px_i, y + 2, C.WOOD_D1)
    px(img, px_i + 1, y + 2, C.WOOD_D1)
  end
end

-- Penopang kayu diagonal (knee brace 45°) gaya house_arka
local function draw_brace(img, x0, y0, dir, len)
  -- dir = 1 ke kanan-bawah, -1 ke kiri-bawah
  for i = 0, len - 1 do
    local bx = x0 + dir * i
    local by = y0 + i
    for t = 0, 4 do
      local ox = bx + (dir > 0 and 0 or -4) + t
      local col = C.WOOD_M2
      if t == 0 or t == 4 then col = C.OUT
      elseif t == 1 then col = C.WOOD_HI
      elseif t == 3 then col = C.WOOD_D2
      end
      px(img, ox, by, col)
    end
  end
end

-- Fondasi / dinding batu bata gaya Village (staggered bricks + sedikit lumut)
local function draw_stone_wall(img, x, y, w, h, brick_h, warm_mode)
  brick_h = brick_h or 6
  local rows = math.ceil(h / brick_h)
  rect(img, x, y, w, h, warm_mode and C.WOOD_D1 or C.OUT)
  for r = 0, rows - 1 do
    local ry = y + r * brick_h
    local rh = math.min(brick_h, y + h - ry)
    if rh < 2 then break end
    local bw = warm_mode and 15 or 13
    local off = (r % 2 == 1) and -math.floor(bw / 2) or 0
    local cx = x + off
    local cidx = 0
    while cx < x + w do
      local bx0 = math.max(x, cx)
      local bx1 = math.min(x + w - 1, cx + bw - 1)
      local bw_eff = bx1 - bx0 + 1
      if bw_eff >= 3 then
        local hv = hash2(cidx + x, r * 17 + y) % 10
        local fill = C.STONE_G
        if warm_mode then
          -- Batu kapur krem hangat tenang (tidak belang-belang!)
          fill = (hv < 5) and C.WALL or ((hv < 9) and C.WALL_SH or C.WOOD_HI)
        else
          fill = (hv < 4) and C.STONE_G or ((hv < 8) and C.STONE_B or C.STONE_D)
        end
        local hi = warm_mode and C.WALL_HI or ((fill == C.STONE_B) and C.WOOD_HI or C.WALL_SH)
        local sh = warm_mode and C.WOOD_HI or C.STONE_D
        rect(img, bx0 + 1, ry + 1, bw_eff - 2, rh - 1, fill)
        if rh >= 4 then
          hline(img, bx0 + 1, ry + 1, bw_eff - 2, hi)
          hline(img, bx0 + 1, ry + rh - 1, bw_eff - 2, sh)
        end
        if (not warm_mode) and hv == 9 and rh >= 4 and bw_eff >= 6 then
          px(img, bx0 + 3, ry + rh - 2, C.LEAF_L)
          px(img, bx0 + 4, ry + rh - 2, C.LEAF_D)
        end
      end
      cx = cx + bw
      cidx = cidx + 1
    end
  end
  -- Garis tepi luar tajam
  rect(img, x, y, w, 1, C.OUT)
  rect(img, x, y + h - 1, w, 1, C.OUT)
  rect(img, x, y, 1, h, C.OUT)
  rect(img, x + w - 1, y, 1, h, C.OUT)
end

-- Dinding plester krem gaya Village + sedikit aksen sorotan horizontal
local function draw_plaster(img, x, y, w, h, seed)
  seed = seed or 1
  rect(img, x, y, w, h, C.WALL)
  -- Bayangan lembut di bawah balok atas & tepi kiri/kanan
  rect(img, x, y, w, 3, C.WALL_SH)
  rect(img, x, y, 2, h, C.WALL_SH)
  rect(img, x + w - 2, y, 2, h, C.WALL_SH)
  -- Goresan plester tipis (#feeed8) ala house_arka
  for i = 0, math.floor((w * h) / 420) do
    local hx = x + 4 + (hash2(i * 13, seed * 7) % math.max(1, w - 12))
    local hy = y + 5 + (hash2(i * 29, seed * 11) % math.max(1, h - 10))
    hline(img, hx, hy, 5, C.WALL_HI)
    hline(img, hx, hy + 1, 5, C.WALL_SH)
  end
end

-- Jendela biru langit gaya Village dengan kilau diagonal + daun jendela opsional + pot bunga opsional
local function draw_window(img, x, y, w, h, opts)
  opts = opts or {}
  local arched = opts.arched or false
  local shutters = opts.shutters or false
  local flowerbox = opts.flowerbox or false

  -- Daun jendela kiri & kanan
  if shutters then
    local sw = 10
    for _, sx in ipairs({ x - sw, x + w }) do
      box(img, sx, y + 3, sw, h - 4, C.WOOD_M2, C.OUT)
      vline(img, sx + 1, y + 4, h - 6, C.WOOD_L1)
      vline(img, sx + math.floor(sw / 2), y + 4, h - 6, C.WOOD_D2)
      -- Engsel besi
      hline(img, sx + 2, y + 8, sw - 4, C.DARK_OUT)
      hline(img, sx + 2, y + h - 8, sw - 4, C.DARK_OUT)
    end
  end

  -- Kusen & kaca
  box(img, x, y, w, h, C.WOOD_M1, C.OUT)
  -- Ambang atas & bawah
  box(img, x - 2, y - 2, w + 4, 4, C.WOOD_M2, C.OUT)
  hline(img, x - 1, y - 1, w + 2, C.WOOD_HI)
  box(img, x - 1, y + h - 2, w + 2, 4, C.WOOD_M2, C.OUT)
  hline(img, x, y + h - 1, w, C.WOOD_D2)

  local gx, gy, gw, gh = x + 3, y + 3, w - 6, h - 6
  rect(img, gx, gy, gw, gh, C.GLASS_M)
  -- Bayangan tepi atas & kiri dalam kaca
  hline(img, gx, gy, gw, C.GLASS_D)
  hline(img, gx, gy + 1, gw, C.GLASS_D)
  vline(img, gx, gy, gh, C.GLASS_D)

  -- Kilau diagonal khas Village
  for py = 0, gh - 1 do
    for px_i = 0, gw - 1 do
      local d = px_i + py
      if d == math.floor(gw * 0.45) or d == math.floor(gw * 0.45) + 1 then
        px(img, gx + px_i, gy + py, C.GLASS_L)
      elseif d == math.floor(gw * 0.45) + 2 then
        px(img, gx + px_i, gy + py, C.GLASS_HI)
      elseif d == math.floor(gw * 0.85) then
        px(img, gx + px_i, gy + py, C.GLASS_L)
      end
    end
  end

  -- Lengkung atas bila arched
  if arched then
    local cut = 3
    for i = 0, cut - 1 do
      for j = 0, cut - 1 - i do
        px(img, x + i, y + j, C.WALL)
        px(img, x + w - 1 - i, y + j, C.WALL)
      end
      px(img, x + i, y + cut - i, C.OUT)
      px(img, x + w - 1 - i, y + cut - i, C.OUT)
    end
  end

  -- Palang muntin salib
  local mx = gx + math.floor(gw / 2)
  local my = gy + math.floor(gh / 2)
  rect(img, mx - 1, gy, 2, gh, C.WOOD_D2)
  vline(img, mx - 1, gy, gh, C.OUT)
  rect(img, gx, my - 1, gw, 2, C.WOOD_D2)
  hline(img, gx, my - 1, gw, C.OUT)

  -- Kotak bunga khas house_arka
  if flowerbox then
    local fy = y + h - 4
    box(img, x - 2, fy + 4, w + 4, 8, C.WOOD_M2, C.OUT)
    hline(img, x - 1, fy + 5, w + 2, C.WOOD_HI)
    hline(img, x - 1, fy + 10, w + 2, C.WOOD_D2)
    -- Daun rimbun + titik bunga merah muda
    for fx = x - 1, x + w do
      local fh = 5 + (hash2(fx, fy) % 3)
      for dy = 0, fh do
        local col = (dy < 2) and C.LEAF_L or C.LEAF_D
        px(img, fx, fy + 4 - dy, col)
      end
      px(img, fx, fy + 4 - fh - 1, C.OUT)
      if (fx - x) % 6 == 2 then
        px(img, fx, fy + 2, C.FLW_P)
        px(img, fx + 1, fy + 2, C.WALL_HI)
      end
    end
  end
end

-- Pintu kayu ganda / tunggal gaya Village (dengan engsel & pegangan cincin besi)
local function draw_door(img, x, y, w, h, double_door, arched)
  -- Kusen kayu
  box(img, x, y, w, h, C.WOOD_M1, C.OUT)
  if not arched then
    box(img, x - 2, y - 2, w + 4, 5, C.WOOD_M2, C.OUT)
    hline(img, x - 1, y - 1, w + 2, C.WOOD_HI)
  end

  local ix, iy, iw, ih = x + 3, y + 3, w - 6, h - 4
  rect(img, ix, iy, iw, ih, C.WOOD_M2)
  -- Papan vertikal
  local pw = 6
  for px_i = ix, ix + iw - 1, pw do
    vline(img, px_i, iy, ih, C.WOOD_D2)
    if px_i + 1 < ix + iw then vline(img, px_i + 1, iy, ih, C.WOOD_L1) end
  end

  if double_door then
    local mid = ix + math.floor(iw / 2)
    vline(img, mid, iy, ih, C.OUT)
    -- Panel atas & bawah tiap daun
    local half_w = math.floor(iw / 2) - 4
    for _, px0 in ipairs({ ix + 2, mid + 2 }) do
      box(img, px0, iy + 5, half_w, math.floor(ih * 0.34), C.WOOD_M1, C.WOOD_D2)
      box(img, px0, iy + math.floor(ih * 0.52), half_w, math.floor(ih * 0.34), C.WOOD_M1, C.WOOD_D2)
    end
    -- Engsel besi
    for _, hy in ipairs({ iy + 9, iy + ih - 11 }) do
      rect(img, ix + 1, hy, 8, 3, C.DARK_OUT)
      hline(img, ix + 2, hy + 1, 6, C.STONE_G)
      rect(img, ix + iw - 9, hy, 8, 3, C.DARK_OUT)
      hline(img, ix + iw - 8, hy + 1, 6, C.STONE_G)
    end
    -- Pegangan cincin besi kembar
    local ry = iy + math.floor(ih * 0.48)
    for _, rx in ipairs({ mid - 6, mid + 2 }) do
      box(img, rx, ry, 5, 6, C.WOOD_M2, C.DARK_OUT)
      px(img, rx + 2, ry + 1, C.STONE_G)
    end
  else
    -- Pintu tunggal (engsel kiri, cincin kanan)
    for _, hy in ipairs({ iy + 8, iy + ih - 10 }) do
      rect(img, ix + 1, hy, 10, 3, C.DARK_OUT)
      hline(img, ix + 2, hy + 1, 8, C.STONE_G)
    end
    local ry = iy + math.floor(ih * 0.5)
    box(img, ix + iw - 8, ry, 5, 6, C.WOOD_M2, C.DARK_OUT)
    px(img, ix + iw - 6, ry + 1, C.STONE_G)
  end

  -- Lengkung kusen atas bila arched
  if arched then
    local r = 5
    for dy = 0, r do
      for dx = 0, r - dy do
        px(img, x + dx, y + dy, C.STONE_G)
        px(img, x + w - 1 - dx, y + dy, C.STONE_G)
      end
      px(img, x + r - dy, y + dy, C.OUT)
      px(img, x + w - 1 - (r - dy), y + dy, C.OUT)
    end
    hline(img, x + r, y, w - 2 * r, C.OUT)
  end
  hline(img, x, y + h - 1, w, C.OUT)
end

-- Atap Genteng 50° Ortogonal (terakota atau slate biru, gaya house_cottage / house_arka)
local function draw_shingle_roof(img, x, y, w, h, palette_mode)
  local td2 = (palette_mode == "slate") and C.SLATE_D2 or C.TILE_D2
  local td1 = (palette_mode == "slate") and C.SLATE_D1 or C.TILE_D1
  local tm  = (palette_mode == "slate") and C.SLATE_M  or C.TILE_M
  local tl1 = (palette_mode == "slate") and C.SLATE_L1 or C.TILE_L1
  local thi = (palette_mode == "slate") and C.SLATE_HI or C.TILE_HI
  local mort = (palette_mode == "slate") and C.DARK_OUT or C.MORTAR

  -- Balok bubungan horizontal atas (10px)
  local ridge_h = 10
  box(img, x - 3, y, w + 6, ridge_h, C.WOOD_M2, C.OUT)
  hline(img, x - 2, y + 1, w + 4, C.WOOD_HI)
  hline(img, x - 2, y + 2, w + 4, C.WOOD_L1)
  hline(img, x - 2, y + ridge_h - 3, w + 4, C.WOOD_D1)
  hline(img, x - 2, y + ridge_h - 2, w + 4, C.WOOD_D2)

  -- Bidang genteng persegi bertingkat (50° ortogonal)
  local ty0 = y + ridge_h
  local th_area = h - ridge_h - 5
  local tile_w = 11
  local tile_h = 13
  local sx0 = x + 6
  local sw = w - 12

  rect(img, sx0, ty0, sw, th_area, mort)
  local rows = math.ceil(th_area / tile_h)
  for r = 0, rows - 1 do
    local ry = ty0 + r * tile_h
    local rh = math.min(tile_h, ty0 + th_area - ry)
    if rh < 3 then break end
    local off = (r % 2 == 1) and -math.floor(tile_w / 2) or 0
    local cx = sx0 + off
    local cidx = 0
    while cx < sx0 + sw do
      local bx0 = math.max(sx0, cx)
      local bx1 = math.min(sx0 + sw - 1, cx + tile_w - 1)
      local bw_eff = bx1 - bx0 + 1
      if bw_eff >= 3 then
        local hv = hash2(cidx * 19 + x, r * 31 + y) % 12
        local col = tm
        if hv <= 2 then col = td1
        elseif hv == 3 then col = td2
        elseif hv >= 9 then col = tl1
        end
        rect(img, bx0 + 1, ry + 1, bw_eff - 1, rh - 1, col)
        hline(img, bx0 + 1, ry + 1, bw_eff - 1, thi)
        if rh >= 5 then
          hline(img, bx0 + 1, ry + rh - 1, bw_eff - 1, td2)
        end
        vline(img, bx0, ry, rh, mort)
      end
      cx = cx + tile_w
      cidx = cidx + 1
    end
    hline(img, sx0, ry, sw, C.OUT)
  end

  -- Lis cucuran atap bawah (5px)
  local eave_y = ty0 + th_area
  box(img, x, eave_y, w, 6, C.WOOD_D1, C.OUT)
  hline(img, x + 1, eave_y + 1, w - 2, C.WOOD_M2)
  hline(img, x + 1, eave_y + 4, w - 2, C.WOOD_D2)

  -- Lis kayu tepi kiri & kanan (6px)
  draw_post(img, x, ty0 - 1, th_area + 7, 6)
  draw_post(img, x + w - 6, ty0 - 1, th_area + 7, 6)
end

-- Pelana depan / Dormer 50° di atas atap (gaya house_arka / house_cottage)
local function draw_roof_gable(img, cx, top_y, half_w, slope_h, wall_h, palette_mode, has_window, has_louver)
  local td2 = (palette_mode == "slate") and C.SLATE_D2 or C.TILE_D2
  local td1 = (palette_mode == "slate") and C.SLATE_D1 or C.TILE_D1
  local tm  = (palette_mode == "slate") and C.SLATE_M  or C.TILE_M
  local thi = (palette_mode == "slate") and C.SLATE_HI or C.TILE_HI
  local mort = (palette_mode == "slate") and C.DARK_OUT or C.MORTAR

  -- Lereng atap pelana 50° segitiga (atas-mundur)
  local ridge_depth = math.floor(slope_h * 0.85)
  for dy = 0, slope_h do
    local span = math.floor((dy / slope_h) * half_w)
    local y_bot = top_y + ridge_depth + dy
    local y_top = top_y + dy
    -- Isi genteng pada lereng kiri & kanan
    for sy = y_top, y_bot do
      local col_l = ((sy - top_y) % 10 == 0) and thi or (((sy - top_y) % 10 == 9) and mort or tm)
      local col_r = ((sy - top_y) % 10 == 0) and tm or (((sy - top_y) % 10 == 9) and mort or td1)
      if span >= 2 then
        -- Garis vertikal genteng tiap 9px
        local x_l = cx - span
        local x_r = cx + span
        px(img, x_l, sy, ((span % 9 == 0) and mort or col_l))
        px(img, x_r, sy, ((span % 9 == 0) and mort or col_r))
      end
    end
  end
  -- Isi rapi segitiga pelana depan (kiri terang, kanan sedikit teduh)
  for y_off = 0, slope_h + ridge_depth do
    local w_top = (y_off <= slope_h) and math.floor((y_off / slope_h) * half_w) or half_w
    local w_bot = (y_off >= ridge_depth) and math.floor(((y_off - ridge_depth) / slope_h) * half_w) or 0
    local py = top_y + y_off
    for dx = -w_top, w_top do
      if math.abs(dx) >= w_bot then
        local is_left = dx < 0
        local row_m = (y_off + math.floor(math.abs(dx) * 0.4)) % 10
        local col_m = math.abs(dx) % 8
        local col = is_left and tm or td1
        if row_m == 0 then col = is_left and thi or tm
        elseif row_m == 9 or col_m == 0 then col = mort
        elseif not is_left and row_m >= 7 then col = td2
        end
        px(img, cx + dx, py, col)
      end
    end
  end

  -- Dinding segitiga pelana di bawah atap (hanya bagian segitiga atau dormer di atas eave)
  local apex_y = top_y + ridge_depth
  if wall_h > 0 or has_louver then
    for dy = 0, slope_h do
      local span = math.floor((dy / slope_h) * (half_w - 5))
      if span > 0 then
        hline(img, cx - span, apex_y + dy, span * 2, C.WALL)
      end
    end
    hline(img, cx - half_w + 5, apex_y + slope_h, (half_w - 5) * 2, C.OUT)
    if wall_h > 0 then
      box(img, cx - half_w + 5, apex_y + slope_h, (half_w - 5) * 2, wall_h, C.WALL, C.OUT)
      if has_window then
        local ww = math.min(24, (half_w - 10) * 2)
        local wh = math.min(22, wall_h - 4)
        if ww >= 14 and wh >= 14 then
          draw_window(img, cx - math.floor(ww / 2), apex_y + slope_h + 2, ww, wh, {})
        end
      end
    end
    if has_louver then
      local lw = math.min(30, (half_w - 14) * 2)
      local lh = math.min(18, math.max(12, slope_h - 10))
      if lw >= 14 and lh >= 10 then
        local lx = cx - math.floor(lw / 2)
        local ly = apex_y + slope_h - lh - 2
        box(img, lx, ly, lw, lh, C.WOOD_M1, C.OUT)
        for slat = ly + 3, ly + lh - 3, 3 do
          hline(img, lx + 2, slat, lw - 4, C.WOOD_D2)
        end
      end
    end
  end

  -- Lis miring kayu fascia kiri & kanan + balok puncak tengah
  for dy = 0, slope_h do
    local span = math.floor((dy / slope_h) * half_w)
    for t = 0, 4 do
      local col = (t == 0 or t == 4) and C.OUT or ((t == 1) and C.WOOD_HI or C.WOOD_M2)
      px(img, cx - span, top_y + ridge_depth + dy - 2 + t, col)
      px(img, cx + span, top_y + ridge_depth + dy - 2 + t, col)
      px(img, cx - span - 1, top_y + ridge_depth + dy - 2 + t, C.OUT)
      px(img, cx + span + 1, top_y + ridge_depth + dy - 2 + t, C.OUT)
    end
    px(img, cx - span, top_y + dy, C.OUT)
    px(img, cx + span, top_y + dy, C.OUT)
  end
  draw_post(img, cx - 3, top_y - 1, ridge_depth + 4, 6)
end

-- Cerobong batu gaya Village (identik house_arka & house_cottage)
local function draw_chimney(img, x, y, w, h)
  w = w or 24
  h = h or 32
  -- Badan bata
  draw_stone_wall(img, x + 2, y + 10, w - 4, h - 10, 5, false)
  -- Topi batu krem lebar
  box(img, x, y, w, 12, C.WALL, C.OUT)
  hline(img, x + 1, y + 1, w - 2, C.WALL_HI)
  hline(img, x + 1, y + 10, w - 2, C.WALL_SH)
  -- Lubang asap gelap di tengah topi
  box(img, x + 5, y + 3, w - 10, 5, C.WOOD_D2, C.OUT)
end

-- Serambi kayu + tangga depan gaya Village (PorchFloor layer)
local function draw_porch_floor(img, x, y, w, depth, stairs_x, stairs_w, stone_deck)
  local skirt_h = 8
  local deck_h = depth - skirt_h
  if stone_deck then
    draw_stone_wall(img, x, y, w, deck_h, 8, true)
  else
    -- Papan kayu vertikal gaya house_arka_porch_floor
    box(img, x, y, w, deck_h, C.WOOD_M2, C.OUT)
    local pw = 8
    for px_i = x + pw, x + w - 2, pw do
      vline(img, px_i, y + 1, deck_h - 2, C.OUT)
      if px_i + 1 < x + w - 1 then vline(img, px_i + 1, y + 1, deck_h - 2, C.WOOD_L1) end
      -- Sambungan papan & paku
      local jy = y + 5 + (hash2(px_i, y) % math.max(1, deck_h - 10))
      hline(img, px_i - pw + 1, jy, pw - 1, C.WOOD_D2)
      px(img, px_i - pw + 2, jy - 2, C.WOOD_D2)
      px(img, px_i - 2, jy - 2, C.WOOD_D2)
    end
    hline(img, x + 1, y + 1, w - 2, C.WOOD_D2)
    hline(img, x + 1, y + deck_h - 2, w - 2, C.WOOD_D1)
  end
  -- Alas batu di bawah pinggir serambi
  draw_stone_wall(img, x + 2, y + deck_h, w - 4, skirt_h, 7, false)

  -- 3 anak tangga depan (kalau diminta)
  if stairs_x and stairs_w then
    local sy = y + deck_h - 1
    for s = 0, 2 do
      local ty = sy + s * 6
      box(img, stairs_x, ty, stairs_w, 7, stone_deck and C.WALL_SH or C.TILE_M, C.OUT)
      hline(img, stairs_x + 1, ty + 1, stairs_w - 2, stone_deck and C.WALL_HI or C.TILE_HI)
      hline(img, stairs_x + 1, ty + 5, stairs_w - 2, stone_deck and C.STONE_B or C.WOOD_D2)
    end
  end
end

-- Pagar depan serambi (FrontRailing layer)
local function draw_front_railing(img, x, y, w, post_h, gap_x, gap_w)
  local rail_y = y + post_h - 16
  local bot_y = y + post_h - 5
  -- Kiri dari celah tangga
  local lx0 = x
  local lx1 = gap_x
  if lx1 - lx0 >= 14 then
    for bx = lx0 + 10, lx1 - 10, 12 do
      box(img, bx, rail_y + 4, 5, bot_y - rail_y - 3, C.WOOD_M2, C.OUT)
      vline(img, bx + 1, rail_y + 5, bot_y - rail_y - 5, C.WOOD_HI)
    end
    draw_beam(img, lx0 + 2, rail_y, lx1 - lx0 - 2, 5)
    draw_beam(img, lx0 + 2, bot_y, lx1 - lx0 - 2, 4)
    draw_post(img, lx0, y, post_h, 7)
    draw_post(img, lx1 - 6, rail_y - 5, post_h - (rail_y - 5 - y), 6)
  end
  -- Kanan dari celah tangga
  local rx0 = gap_x + gap_w
  local rx1 = x + w
  if rx1 - rx0 >= 14 then
    for bx = rx0 + 8, rx1 - 12, 12 do
      box(img, bx, rail_y + 4, 5, bot_y - rail_y - 3, C.WOOD_M2, C.OUT)
      vline(img, bx + 1, rail_y + 5, bot_y - rail_y - 5, C.WOOD_HI)
    end
    draw_beam(img, rx0, rail_y, rx1 - rx0 - 2, 5)
    draw_beam(img, rx0, bot_y, rx1 - rx0 - 2, 4)
    draw_post(img, rx0, rail_y - 5, post_h - (rail_y - 5 - y), 6)
    draw_post(img, rx1 - 7, y, post_h, 7)
  end
end

-- Panji Garnisun / Kerajaan kecil (biru slate & merah terakota + titik emas)
local function draw_banner(img, x, y, w, h, primary_col, accent_col)
  rect(img, x, y, w, h - 3, primary_col)
  for dx = 0, w - 1 do
    px(img, x + dx, y, C.OUT)
  end
  vline(img, x, y, h - 3, C.OUT)
  vline(img, x + w - 1, y, h - 3, C.OUT)
  -- Ujung bawah V
  local mid = math.floor(w / 2)
  for dy = 0, 3 do
    for dx = dy, w - 1 - dy do
      px(img, x + dx, y + h - 4 + dy, (dx == dy or dx == w - 1 - dy) and C.OUT or primary_col)
    end
  end
  -- Lambang kecil tengah
  rect(img, x + mid - 1, y + math.floor(h * 0.35), 3, 3, accent_col)
  px(img, x + mid, y + math.floor(h * 0.35) - 1, accent_col)
  px(img, x + mid, y + math.floor(h * 0.35) + 3, accent_col)
end

-- Rak senjata / peti kayu / tong kayu aksen garnisun
local function draw_barrel(img, x, y)
  box(img, x, y, 14, 18, C.WOOD_M2, C.OUT)
  vline(img, x + 2, y + 1, 16, C.WOOD_L1)
  vline(img, x + 6, y + 1, 16, C.WOOD_D1)
  vline(img, x + 10, y + 1, 16, C.WOOD_D2)
  hline(img, x + 1, y + 4, 12, C.DARK_OUT)
  hline(img, x + 1, y + 5, 12, C.STONE_G)
  hline(img, x + 1, y + 13, 12, C.DARK_OUT)
  hline(img, x + 1, y + 14, 12, C.STONE_G)
end

local function draw_crate(img, x, y, w, h)
  w = w or 18
  h = h or 16
  box(img, x, y, w, h, C.WOOD_M2, C.OUT)
  hline(img, x + 1, y + 1, w - 2, C.WOOD_HI)
  box(img, x + 3, y + 3, w - 6, h - 6, C.WOOD_L1, C.WOOD_D2)
  for i = 0, math.min(w, h) - 8 do
    px(img, x + 4 + i, y + 4 + i, C.WOOD_D1)
    px(img, x + 5 + i, y + 4 + i, C.WOOD_M2)
  end
end

-- Helper buat sprite 4-layer & ekspor PNG
local function make_4layer_building(name, w, h, build_fn)
  local spr = Sprite(w, h, ColorMode.RGB)
  local l_porch = spr.layers[1]
  l_porch.name = "PorchFloor"
  local l_body = spr:newLayer()
  l_body.name = "Body"
  local l_rail = spr:newLayer()
  l_rail.name = "FrontRailing"
  local l_roof = spr:newLayer()
  l_roof.name = "Roof"

  local imgs = {}
  for _, lyr in ipairs({ l_porch, l_body, l_rail, l_roof }) do
    local im = Image(w, h, ColorMode.RGB)
    im:clear(C.CLEAR)
    imgs[lyr.name] = im
  end

  build_fn(imgs.PorchFloor, imgs.Body, imgs.FrontRailing, imgs.Roof, w, h)

  for _, lyr in ipairs({ l_porch, l_body, l_rail, l_roof }) do
    spr:newCel(lyr, 1, imgs[lyr.name], Point(0, 0))
  end

  local ase_path = SRC_DIR .. "/" .. name .. ".aseprite"
  spr:saveAs(ase_path)

  -- Ekspor 4 PNG layer terpisah ke godot/assets/art/buildings/layered/
  local suffix_map = {
    PorchFloor = "_porch_floor.png",
    Body = "_body.png",
    FrontRailing = "_front_railing.png",
    Roof = "_roof.png",
  }
  for _, lyr in ipairs({ l_porch, l_body, l_rail, l_roof }) do
    local out_png = OUT_DIR .. "/" .. name .. suffix_map[lyr.name]
    imgs[lyr.name]:saveAs(out_png)
  end

  -- Simpan juga komposit pratinjau untuk bukti 1:1
  local comp = Image(w, h, ColorMode.RGB)
  comp:clear(C.CLEAR)
  for _, lyr in ipairs({ l_porch, l_body, l_rail, l_roof }) do
    comp:drawImage(imgs[lyr.name], Point(0, 0))
  end
  comp:saveAs(PROOF_DIR .. "/" .. name .. "_composite.png")

  -- Lembar 4 layer terpisah untuk bukti wajib #2
  local sheet = Image(w * 4 + 30, h + 20, ColorMode.RGB)
  sheet:clear(Color{ r = 240, g = 235, b = 224, a = 255 })
  local order = { "PorchFloor", "Body", "FrontRailing", "Roof" }
  for idx, k in ipairs(order) do
    local ox = 6 + (idx - 1) * (w + 6)
    rect(sheet, ox - 1, 9, w + 2, h + 2, C.WALL_SH)
    rect(sheet, ox, 10, w, h, Color{ r = 228, g = 222, b = 210, a = 255 })
    sheet:drawImage(imgs[k], Point(ox, 10))
  end
  sheet:saveAs(PROOF_DIR .. "/" .. name .. "_4layers.png")

  spr:close()
  return comp
end

-- Atap Menara Persegi Limas 50° Ortogonal (bersih 4 sisi, tanpa tabrakan atap ganda!)
local function draw_tower_hip_roof(img, x, y, w, h, palette_mode)
  local td2 = (palette_mode == "slate") and C.SLATE_D2 or C.TILE_D2
  local td1 = (palette_mode == "slate") and C.SLATE_D1 or C.TILE_D1
  local tm  = (palette_mode == "slate") and C.SLATE_M  or C.TILE_M
  local tl1 = (palette_mode == "slate") and C.SLATE_L1 or C.TILE_L1
  local thi = (palette_mode == "slate") and C.SLATE_HI or C.TILE_HI
  local mort = (palette_mode == "slate") and C.DARK_OUT or C.MORTAR

  local cx = x + math.floor(w / 2)
  local peak_h = math.floor(h * 0.52)
  local front_h = h - peak_h - 6
  local top_w = math.floor(w * 0.24)

  -- Bidang trapesium depan miring 50° + bahu kiri/kanan simetris
  for dy = 0, peak_h + front_h - 1 do
    local py = y + dy
    local half_span
    if dy < peak_h then
      local t = dy / math.max(1, peak_h)
      half_span = math.floor((top_w * 0.5) + t * (w * 0.5 - top_w * 0.5))
    else
      half_span = math.floor(w * 0.5)
    end
    local row_idx = math.floor(dy / 10)
    local row_m = dy % 10
    local tile_w = 11
    local off = (row_idx % 2 == 1) and 5 or 0
    for dx = -half_span, half_span do
      local is_edge = (dx == -half_span or dx == half_span or dy == 0)
      if is_edge then
        px(img, cx + dx, py, C.OUT)
      else
        local hip_l = -math.floor(top_w * 0.5 + (dy / math.max(1, peak_h + front_h)) * (w * 0.5 - top_w * 0.5))
        local hip_r = -hip_l
        local is_right_side = dx > hip_r
        local is_left_side = dx < hip_l
        local col_m = (dx + off + 100) % tile_w
        local hv = hash2(math.floor((dx + off + 100) / tile_w) + x, row_idx * 13 + y) % 8
        local col = tm
        if is_right_side then
          col = (hv < 3) and td2 or td1
        elseif is_left_side then
          col = (hv < 3) and tl1 or tm
        else
          col = (hv < 2) and td1 or ((hv >= 6) and tl1 or tm)
        end
        if row_m == 0 then
          col = is_right_side and tm or thi
        elseif row_m == 9 or col_m == 0 then
          col = mort
        end
        if dx == hip_l or dx == hip_r then
          col = C.WOOD_M2
        elseif dx == hip_l - 1 or dx == hip_r + 1 then
          col = C.OUT
        end
        px(img, cx + dx, py, col)
      end
    end
  end

  -- Puncak balok atas & cucuran kayu bawah
  box(img, cx - math.floor(top_w / 2) - 2, y, top_w + 4, 6, C.WOOD_M2, C.OUT)
  hline(img, cx - math.floor(top_w / 2) - 1, y + 1, top_w + 2, C.WOOD_HI)
  local eave_y = y + peak_h + front_h
  box(img, x - 2, eave_y, w + 4, 6, C.WOOD_D1, C.OUT)
  hline(img, x - 1, eave_y + 1, w + 2, C.WOOD_M2)
  hline(img, x - 1, eave_y + 4, w + 2, C.WOOD_D2)
end

-- =========================================================================
-- 1. GAR_HALL (Aula Garnisun 228x220 — 50° Ortogonal Gaya Village)
-- =========================================================================
local comp_gar_hall = make_4layer_building("gar_hall", 228, 220, function(porch, body, rail, roof, w, h)
  draw_porch_floor(porch, 16, 174, 196, 30, 88, 52, false)
  draw_front_railing(rail, 16, 152, 196, 46, 88, 52)

  local bx, bw = 18, 192
  draw_stone_wall(body, bx, 134, bw, 46, 7, false)
  draw_plaster(body, bx, 96, bw, 40, 11)
  draw_beam(body, bx - 1, 132, bw + 2, 6)
  draw_beam(body, bx - 1, 94, bw + 2, 6)

  for _, px_i in ipairs({ bx, 72, 149, bx + bw - 7 }) do
    draw_post(body, px_i, 96, 84, 7)
  end
  draw_brace(body, bx + 7, 100, 1, 12)
  draw_brace(body, 71, 100, -1, 12)
  draw_brace(body, 156, 100, 1, 12)
  draw_brace(body, bx + bw - 8, 100, -1, 12)

  -- Gerbang kayu ganda lengkung di tengah
  draw_door(body, 90, 136, 48, 44, true, true)
  -- Jendela biru langit persegi rapi (tanpa sudut krem di atas batu!)
  draw_window(body, 32, 104, 28, 24, {})
  draw_window(body, 168, 104, 28, 24, {})
  draw_window(body, 34, 144, 24, 22, {})
  draw_window(body, 170, 144, 24, 22, {})
  -- Jendela tengah atas + panji garnisun biru & merah (100% terlihat bersih!)
  draw_window(body, 100, 104, 28, 24, { arched = true })
  draw_banner(body, 82, 104, 11, 22, C.SLATE_M, C.GOLD_M)
  draw_banner(body, 135, 104, 11, 22, C.TILE_M, C.GOLD_M)

  draw_barrel(body, 22, 162)
  draw_crate(body, 188, 164, 18, 16)

  -- Atap genteng terakota 50° ortogonal penuh
  draw_shingle_roof(roof, 10, 26, 208, 72, "terracotta")
  draw_chimney(roof, 172, 2, 24, 28)
  -- Menara lonceng kecil 50° ortogonal rapi di kiri atap (atap limas 50° + finial emas)
  draw_plaster(roof, 24, 28, 34, 22, 17)
  box(roof, 24, 28, 34, 22, C.WALL, C.OUT)
  draw_post(roof, 24, 28, 22, 5)
  draw_post(roof, 53, 28, 22, 5)
  box(roof, 33, 32, 16, 14, C.WOOD_D2, C.OUT)
  box(roof, 38, 35, 6, 8, C.GOLD_M, C.OUT)
  hline(roof, 37, 42, 8, C.WALL_HI)
  draw_tower_hip_roof(roof, 20, 6, 42, 24, "terracotta")
  -- Pelana depan tengah 50° berhenti tepat di garis cucuran y=94 (tidak menutupi jendela!)
  draw_roof_gable(roof, 114, 26, 40, 36, 0, "terracotta", false, true)
end)

-- =========================================================================
-- 2. GAR_BARRACKS (Barak Garnisun 208x204 — 50° Ortogonal Gaya Village)
-- =========================================================================
local comp_gar_barracks = make_4layer_building("gar_barracks", 208, 204, function(porch, body, rail, roof, w, h)
  draw_porch_floor(porch, 14, 160, 180, 28, 80, 48, false)
  draw_front_railing(rail, 14, 140, 180, 44, 80, 48)

  local bx, bw = 16, 176
  draw_stone_wall(body, bx, 134, bw, 32, 6, false)
  draw_plaster(body, bx, 94, bw, 42, 23)
  draw_beam(body, bx - 1, 132, bw + 2, 6)
  draw_beam(body, bx - 1, 92, bw + 2, 6)

  for _, px_i in ipairs({ bx, 72, 130, bx + bw - 7 }) do
    draw_post(body, px_i, 94, 72, 7)
  end
  draw_brace(body, bx + 7, 98, 1, 11)
  draw_brace(body, bx + bw - 8, 98, -1, 11)

  draw_door(body, 84, 126, 40, 40, true, true)
  draw_window(body, 32, 102, 26, 24, { shutters = true })
  draw_window(body, 150, 102, 26, 24, { shutters = true })
  draw_banner(body, 98, 100, 12, 20, C.SLATE_M, C.GOLD_M)
  draw_barrel(body, 24, 148)
  draw_crate(body, 166, 150, 18, 16)

  draw_shingle_roof(roof, 8, 26, 192, 70, "terracotta")
  draw_chimney(roof, 154, 2, 24, 28)
  -- Dormer jendela duduk rapi sepenuhnya di atas bidang atap (di atas y=92) ala house_cottage!
  draw_roof_gable(roof, 104, 28, 28, 22, 20, "terracotta", true, false)
end)

-- =========================================================================
-- 3. GAR_BARRACKS2 (Barak Logistik Garnisun 208x204 — 50° Ortogonal Village)
-- =========================================================================
local comp_gar_barracks2 = make_4layer_building("gar_barracks2", 208, 204, function(porch, body, rail, roof, w, h)
  draw_porch_floor(porch, 14, 160, 180, 28, 108, 48, true)
  draw_front_railing(rail, 14, 140, 180, 44, 108, 48)

  local bx, bw = 16, 176
  draw_stone_wall(body, bx, 128, bw, 38, 6, false)
  draw_plaster(body, bx, 94, bw, 36, 37)
  draw_beam(body, bx - 1, 126, bw + 2, 6)
  draw_beam(body, bx - 1, 92, bw + 2, 6)

  for _, px_i in ipairs({ bx, 96, bx + bw - 7 }) do
    draw_post(body, px_i, 94, 72, 7)
  end
  draw_brace(body, bx + 7, 98, 1, 10)
  draw_brace(body, 95, 98, -1, 10)
  draw_brace(body, 103, 98, 1, 10)
  draw_brace(body, bx + bw - 8, 98, -1, 10)

  draw_door(body, 112, 126, 40, 40, true, false)
  draw_window(body, 28, 100, 24, 22, {})
  draw_window(body, 62, 100, 24, 22, {})
  draw_window(body, 160, 100, 22, 22, {})
  draw_crate(body, 24, 148, 20, 18)
  draw_crate(body, 46, 150, 18, 16)
  draw_barrel(body, 68, 148)
  draw_banner(body, 112, 100, 11, 20, C.TILE_M, C.GOLD_M)
  draw_banner(body, 141, 100, 11, 20, C.SLATE_M, C.GOLD_M)

  draw_shingle_roof(roof, 8, 26, 192, 70, "terracotta")
  draw_chimney(roof, 34, 2, 24, 28)
  -- Pelana loteng berhenti bersih di garis cucuran y=92 (tanpa menutupi panji!)
  draw_roof_gable(roof, 132, 26, 36, 34, 0, "terracotta", false, true)
end)

-- =========================================================================
-- 4. BARAK_BAYARAN (Pos Balai Pemburu / Barak Bayaran 156x188 — 50° Village)
-- =========================================================================
local comp_barak_bayaran = make_4layer_building("barak_bayaran", 156, 188, function(porch, body, rail, roof, w, h)
  draw_porch_floor(porch, 14, 146, 128, 26, 56, 44, false)
  draw_front_railing(rail, 14, 126, 128, 42, 56, 44)

  local bx, bw = 18, 120
  draw_stone_wall(body, bx, 120, bw, 32, 6, false)
  draw_plaster(body, bx, 86, bw, 36, 53)
  draw_beam(body, bx - 1, 118, bw + 2, 6)
  draw_beam(body, bx - 1, 84, bw + 2, 6)

  draw_post(body, bx, 86, 66, 7)
  draw_post(body, bx + bw - 7, 86, 66, 7)
  draw_brace(body, bx + 7, 90, 1, 10)
  draw_brace(body, bx + bw - 8, 90, -1, 10)

  draw_door(body, 58, 114, 40, 38, true, true)
  box(body, 71, 95, 14, 15, C.WOOD_M1, C.OUT)
  rect(body, 73, 97, 10, 11, C.GOLD_M)
  rect(body, 76, 99, 4, 7, C.WOOD_D2)

  draw_window(body, 28, 92, 22, 22, {})
  draw_window(body, 106, 92, 22, 22, {})
  draw_barrel(body, 26, 134)

  draw_shingle_roof(roof, 10, 24, 136, 64, "terracotta")
  draw_chimney(roof, 104, 2, 22, 26)
  -- Pelana depan berhenti tepat di garis cucuran y=84
  draw_roof_gable(roof, 78, 26, 30, 30, 0, "terracotta", false, true)
end)

-- =========================================================================
-- 5. GATEHOUSE (Gerbang Kota Lumina 264x240 — 2 Menara Persegi 50° Ortogonal!)
-- =========================================================================
local comp_gatehouse = make_4layer_building("gatehouse", 264, 240, function(porch, body, rail, roof, w, h)
  -- PorchFloor: lantai jalan batu datar di lorong gerbang (bukan tembok vertikal!)
  rect(porch, 86, 198, 92, 34, C.WALL_SH)
  for ry = 198, 226, 8 do
    hline(porch, 86, ry, 92, C.STONE_B)
    for rx = 88 + ((ry / 8) % 2) * 8, 172, 16 do
      vline(porch, rx, ry, 8, C.STONE_B)
      local hl_w = math.min(8, 176 - (rx + 2))
      if hl_w > 0 then
        hline(porch, rx + 2, ry + 2, hl_w, C.WALL)
      end
    end
  end
  vline(porch, 86, 198, 34, C.OUT)
  vline(porch, 177, 198, 34, C.OUT)
  hline(porch, 86, 231, 92, C.OUT)

  -- Body: Dua menara persegi 100% ortogonal batu kapur hangat tenang
  for _, tx in ipairs({ 18, 178 }) do
    draw_stone_wall(body, tx, 102, 68, 120, 7, true)
    -- Fondasi batu kelabu gelap kokoh di bagian paling bawah
    draw_stone_wall(body, tx - 2, 202, 72, 22, 7, false)
    draw_beam(body, tx - 4, 152, 76, 6)
    draw_beam(body, tx - 2, 100, 72, 6)
    -- Jendela lengkung biru langit di tiap menara
    draw_window(body, tx + 21, 116, 26, 28, { arched = true })
    -- Celah pengintai sempit di bawah
    box(body, tx + 30, 172, 8, 16, C.DARK_OUT, C.OUT)
    vline(body, tx + 33, 173, 14, C.STONE_D)
  end

  -- FrontRailing: pagar kayu balkon menara kiri & kanan (lorong tengah terbuka 100%!)
  for _, tx in ipairs({ 14, 174 }) do
    for bx = tx + 6, tx + 68, 11 do
      box(rail, bx, 140, 5, 13, C.WOOD_M2, C.OUT)
      vline(rail, bx + 1, 141, 11, C.WOOD_HI)
    end
    draw_beam(rail, tx, 137, 76, 5)
    draw_beam(rail, tx, 151, 76, 4)
    draw_post(rail, tx, 135, 22, 6)
    draw_post(rail, tx + 70, 135, 22, 6)
  end

  -- Roof: Tembok atas penghubung gerbang + lengkung portcullis + lambang surya + 2 atap limas 50° biru-slate!
  draw_stone_wall(roof, 84, 78, 96, 86, 7, true)
  for cx = 86, 164, 18 do
    box(roof, cx, 66, 12, 14, C.WALL, C.OUT)
    hline(roof, cx + 1, 67, 10, C.WALL_HI)
    hline(roof, cx + 1, 78, 10, C.WALL_SH)
  end
  draw_beam(roof, 84, 96, 96, 6)

  -- Bukaan lengkung gerbang bawah pada jembatan tengah
  local arch_x0, arch_x1 = 94, 170
  local arch_top = 132
  for py = arch_top, 163 do
    for px_i = arch_x0, arch_x1 do
      local dx = (px_i - 132) / 38.0
      local dy = math.max(0, (arch_top + 18 - py) / 18.0)
      if dx * dx + dy * dy <= 1.0 then
        px(roof, px_i, py, C.CLEAR)
      end
    end
  end
  for px_i = arch_x0 - 3, arch_x1 + 3 do
    local dx = (px_i - 132) / 41.0
    if math.abs(dx) <= 1.0 then
      local ay = math.floor(arch_top + 18 - math.sqrt(1.0 - dx * dx) * 18.0)
      box(roof, px_i - 1, ay - 3, 4, 5, C.STONE_G, C.OUT)
    end
  end
  hline(roof, 100, arch_top + 6, 64, C.DARK_OUT)
  hline(roof, 100, arch_top + 7, 64, C.STONE_G)
  for gx = 104, 160, 8 do
    rect(roof, gx, arch_top + 6, 3, 10, C.DARK_OUT)
    px(roof, gx + 1, arch_top + 16, C.OUT)
    vline(roof, gx + 1, arch_top + 7, 8, C.STONE_G)
  end

  -- Perisai Surya Kota Lumina di atas gapura
  box(roof, 120, 104, 24, 24, C.TILE_M, C.OUT)
  box(roof, 122, 106, 20, 20, C.TILE_D1, C.WALL_HI)
  rect(roof, 129, 113, 6, 6, C.GOLD_M)
  hline(roof, 126, 115, 12, C.WALL_HI)
  vline(roof, 131, 110, 12, C.WALL_HI)

  -- Dua atap limas menara 50° ortogonal biru-slate murni (tanpa atap ganda!) + finial emas
  for _, tx in ipairs({ 14, 174 }) do
    draw_tower_hip_roof(roof, tx, 24, 76, 78, "slate")
    local fx = tx + 38
    box(roof, fx - 5, 18, 10, 6, C.GOLD_M, C.OUT)
    vline(roof, fx, 6, 13, C.OUT)
    vline(roof, fx - 1, 6, 13, C.GOLD_M)
    box(roof, fx + 1, 7, 10, 6, C.GOLD_M, C.OUT)
    hline(roof, fx + 2, 8, 8, C.WALL_HI)
  end
end)

-- =========================================================================
-- 6. GARDEN_SHED (Gudang Kebun 124x148 — 50° Ortogonal Gaya Village, tanpa pagar tambahan)
-- =========================================================================
local comp_garden_shed = make_4layer_building("garden_shed", 124, 148, function(porch, body, rail, roof, w, h)
  -- Undakan pintu kayu sederhana saja (sesuai siluet asli gudang kebun, tanpa serambi/pagar berlebih!)
  draw_stone_wall(porch, 16, 118, 96, 10, 6, false)
  for s = 0, 1 do
    local ty = 122 + s * 6
    box(porch, 26, ty, 30, 7, C.TILE_M, C.OUT)
    hline(porch, 27, ty + 1, 28, C.TILE_HI)
    hline(porch, 27, ty + 5, 28, C.WOOD_D2)
  end

  draw_stone_wall(body, 16, 104, 74, 18, 6, false)
  draw_plaster(body, 16, 70, 74, 36, 71)
  draw_beam(body, 15, 68, 76, 6)
  draw_post(body, 16, 70, 52, 6)
  draw_post(body, 84, 70, 52, 6)

  draw_door(body, 28, 80, 26, 40, false, false)
  draw_window(body, 60, 82, 20, 18, { flowerbox = false })

  -- Rak kayu bakar kanan menyambung rapat ke bawah kanopi (sesuai siluet asli gudang kebun!)
  draw_beam(body, 88, 84, 24, 5)
  draw_post(body, 107, 86, 36, 5)
  for ry = 0, 4 do
    for rx = 0, 2 do
      local lx = 90 + rx * 5 + (ry % 2) * 2
      local ly = 112 - ry * 5
      box(body, lx, ly, 6, 6, C.WOOD_HI, C.OUT)
      px(body, lx + 2, ly + 2, C.WOOD_D1)
    end
  end

  draw_shingle_roof(roof, 10, 18, 86, 56, "terracotta")
  draw_shingle_roof(roof, 88, 50, 28, 38, "terracotta")
end)

-- =========================================================================
-- BUKTI WAJIB #1: Perbandingan 1:1 Berdampingan dengan house_arka & house_cottage
-- =========================================================================
local function load_layered_composite(prefix, dir_path)
  local parts = { "_porch_floor.png", "_body.png", "_front_railing.png", "_roof.png" }
  local first = Image{ fromFile = dir_path .. "/" .. prefix .. parts[1] }
  local out = Image(first.width, first.height, ColorMode.RGB)
  out:clear(C.CLEAR)
  for _, suf in ipairs(parts) do
    local im = Image{ fromFile = dir_path .. "/" .. prefix .. suf }
    out:drawImage(im, Point(0, 0))
  end
  return out
end

local ref_arka = load_layered_composite("house_arka", OUT_DIR)
local ref_cottage = load_layered_composite("house_cottage", OUT_DIR)

-- Baris 1: Patokan Village (house_arka, house_cottage) + gar_hall + gatehouse
-- Baris 2: gar_barracks + gar_barracks2 + barak_bayaran + garden_shed
local pad = 16
local row1_items = { ref_arka, ref_cottage, comp_gar_hall, comp_gatehouse }
local row2_items = { comp_gar_barracks, comp_gar_barracks2, comp_barak_bayaran, comp_garden_shed }

local function row_metrics(items)
  local tw, mh = pad, 0
  for _, im in ipairs(items) do
    tw = tw + im.width + pad
    if im.height > mh then mh = im.height end
  end
  return tw, mh
end

local w1, h1 = row_metrics(row1_items)
local w2, h2 = row_metrics(row2_items)
local cmp_w = math.max(w1, w2)
local cmp_h = pad + h1 + pad + h2 + pad
local cmp = Image(cmp_w, cmp_h, ColorMode.RGB)
-- Latar rumput desa hangat lembut agar kontras outline & skala langsung terbaca 1:1
cmp:clear(Color{ r = 122, g = 152, b = 88, a = 255 })

local cx = pad
for _, im in ipairs(row1_items) do
  cmp:drawImage(im, Point(cx, pad + h1 - im.height))
  cx = cx + im.width + pad
end
cx = pad
for _, im in ipairs(row2_items) do
  cmp:drawImage(im, Point(cx, pad + h1 + pad + h2 - im.height))
  cx = cx + im.width + pad
end
cmp:saveAs(PROOF_DIR .. "/comparison_1to1_vs_village.png")
print("BATCH1_BUILD_OK")
