-- Native Aseprite Lua Builder: Batch 2 — 9 Gedung Distrik Akademi Cahaya (50° Ortogonal Gaya Village)
-- Patokan: house_arka & house_cottage (palet Village + atap biru-slate Akademi, 0 bagian aneh/tambahan)
-- Menghasilkan 9 .aseprite 4-layer di tools/art/buildings_50deg/academy/,
-- ekspor 1:1 PNG ke godot/assets/art/academy/bld_*.png + 4 layer di godot/assets/art/buildings/layered/acad_*,
-- serta 3 bukti wajib (perbandingan 1:1 vs Village, lembar 4 layer, & analyze_colors).

local REPO = "/Users/herlambang/Documents/legend-lumina"
local SRC_DIR = REPO .. "/tools/art/buildings_50deg/academy"
local ACAD_DIR = REPO .. "/godot/assets/art/academy"
local LAYER_DIR = REPO .. "/godot/assets/art/buildings/layered"
local PROOF_DIR = REPO .. "/docs/previews/buildings_50deg_batch2_academy"

app.fs.makeAllDirectories(SRC_DIR)
app.fs.makeAllDirectories(PROOF_DIR)

local function hex(s)
  return Color{
    r = tonumber(s:sub(2, 3), 16),
    g = tonumber(s:sub(4, 5), 16),
    b = tonumber(s:sub(6, 7), 16),
    a = 255
  }
end

-- Palet Eksak Village + Ramp Atap Biru-Slate Akademi (<= 28 warna tajam!)
local C = {
  CLEAR    = Color{ r = 0, g = 0, b = 0, a = 0 },
  OUT      = hex("#360501"),
  DARK_OUT = hex("#2e1e22"),
  WALL     = hex("#e6cca7"),
  WALL_SH  = hex("#d6b892"),
  WALL_HI  = hex("#feeed8"),
  WOOD_D2  = hex("#5d2214"),
  WOOD_D1  = hex("#673827"),
  WOOD_M1  = hex("#70462e"),
  WOOD_M2  = hex("#9d5532"),
  WOOD_L1  = hex("#a06a51"),
  WOOD_HI  = hex("#b28a6b"),
  STONE_D  = hex("#4a4648"),
  STONE_G  = hex("#6e686a"),
  STONE_B  = hex("#74574a"),
  GLASS_D  = hex("#2c556e"),
  GLASS_M  = hex("#4286a6"),
  GLASS_L  = hex("#68b4cc"),
  GLASS_HI = hex("#92ccd8"),
  SLATE_D2 = hex("#1f3548"),
  SLATE_D1 = hex("#2c556e"),
  SLATE_M  = hex("#3c6e91"),
  SLATE_L1 = hex("#5794b8"),
  SLATE_HI = hex("#7ebbd6"),
  LEAF_D   = hex("#3d5b1e"),
  LEAF_L   = hex("#7d9255"),
  RED_M    = hex("#c4552c"),
  RED_HI   = hex("#e39163"),
  GOLD_M   = hex("#d58f3a"),
}

local function px(img, x, y, col)
  x = math.floor(x); y = math.floor(y)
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

local function hline(img, x, y, len, col) rect(img, x, y, len, 1, col) end
local function vline(img, x, y, len, col) rect(img, x, y, 1, len, col) end

local function hash2(a, b)
  local n = (a * 374761393 + b * 668265263) % 2147483647
  n = (n * 1274126177) % 2147483647
  return math.abs(n)
end

local function draw_post(img, x, y, h, w)
  w = w or 6
  box(img, x, y, w, h, C.WOOD_M2, C.OUT)
  vline(img, x + 1, y + 1, h - 2, C.WOOD_HI)
  if w >= 6 then vline(img, x + 2, y + 1, h - 2, C.WOOD_L1) end
  vline(img, x + w - 2, y + 1, h - 2, C.WOOD_D2)
end

local function draw_beam(img, x, y, w, h)
  h = h or 6
  box(img, x, y, w, h, C.WOOD_M2, C.OUT)
  hline(img, x + 1, y + 1, w - 2, C.WOOD_HI)
  hline(img, x + 1, y + h - 2, w - 2, C.WOOD_D2)
end

local function draw_brace(img, x0, y0, dir, len)
  for i = 0, len - 1 do
    local bx = x0 + dir * i
    local by = y0 + i
    for t = 0, 3 do
      local ox = bx + (dir > 0 and 0 or -3) + t
      local col = (t == 0 or t == 3) and C.OUT or ((t == 1) and C.WOOD_HI or C.WOOD_M2)
      px(img, ox, by, col)
    end
  end
end

local function draw_stone_wall(img, x, y, w, h, brick_h)
  brick_h = brick_h or 6
  local rows = math.ceil(h / brick_h)
  rect(img, x, y, w, h, C.OUT)
  for r = 0, rows - 1 do
    local ry = y + r * brick_h
    local rh = math.min(brick_h, y + h - ry)
    if rh < 2 then break end
    local bw = 13
    local off = (r % 2 == 1) and -6 or 0
    local cx = x + off
    local cidx = 0
    while cx < x + w do
      local bx0 = math.max(x, cx)
      local bx1 = math.min(x + w - 1, cx + bw - 1)
      local bw_eff = bx1 - bx0 + 1
      if bw_eff >= 3 then
        local hv = hash2(cidx + x, r * 17 + y) % 10
        local fill = (hv < 4) and C.STONE_G or ((hv < 8) and C.STONE_B or C.STONE_D)
        local hi = (fill == C.STONE_B) and C.WOOD_HI or C.WALL_SH
        rect(img, bx0 + 1, ry + 1, bw_eff - 2, rh - 1, fill)
        if rh >= 4 then
          hline(img, bx0 + 1, ry + 1, bw_eff - 2, hi)
          hline(img, bx0 + 1, ry + rh - 1, bw_eff - 2, C.STONE_D)
        end
      end
      cx = cx + bw; cidx = cidx + 1
    end
  end
  rect(img, x, y, w, 1, C.OUT); rect(img, x, y + h - 1, w, 1, C.OUT)
  rect(img, x, y, 1, h, C.OUT); rect(img, x + w - 1, y, 1, h, C.OUT)
end

local function draw_plaster(img, x, y, w, h, seed)
  seed = seed or 1
  rect(img, x, y, w, h, C.WALL)
  rect(img, x, y, w, 3, C.WALL_SH)
  rect(img, x, y, 2, h, C.WALL_SH)
  rect(img, x + w - 2, y, 2, h, C.WALL_SH)
  for i = 0, math.floor((w * h) / 450) do
    local hx = x + 4 + (hash2(i * 13, seed * 7) % math.max(1, w - 12))
    local hy = y + 5 + (hash2(i * 29, seed * 11) % math.max(1, h - 10))
    hline(img, hx, hy, 5, C.WALL_HI)
    hline(img, hx, hy + 1, 5, C.WALL_SH)
  end
end

local function draw_window(img, x, y, w, h, opts)
  opts = opts or {}
  if opts.shutters then
    local sw = 8
    for _, sx in ipairs({ x - sw, x + w }) do
      box(img, sx, y + 2, sw, h - 3, C.WOOD_M2, C.OUT)
      vline(img, sx + 1, y + 3, h - 5, C.WOOD_L1)
      vline(img, sx + 4, y + 3, h - 5, C.WOOD_D2)
      hline(img, sx + 2, y + 6, sw - 4, C.DARK_OUT)
      hline(img, sx + 2, y + h - 7, sw - 4, C.DARK_OUT)
    end
  end
  box(img, x, y, w, h, C.WOOD_M1, C.OUT)
  box(img, x - 2, y - 2, w + 4, 4, C.WOOD_M2, C.OUT)
  hline(img, x - 1, y - 1, w + 2, C.WOOD_HI)
  box(img, x - 1, y + h - 2, w + 2, 4, C.WOOD_M2, C.OUT)

  local gx, gy, gw, gh = x + 3, y + 3, w - 6, h - 6
  rect(img, gx, gy, gw, gh, C.GLASS_M)
  hline(img, gx, gy, gw, C.GLASS_D)
  vline(img, gx, gy, gh, C.GLASS_D)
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
  local mx = gx + math.floor(gw / 2)
  local my = gy + math.floor(gh / 2)
  rect(img, mx - 1, gy, 2, gh, C.WOOD_D2); vline(img, mx - 1, gy, gh, C.OUT)
  rect(img, gx, my - 1, gw, 2, C.WOOD_D2); hline(img, gx, my - 1, gw, C.OUT)

  if opts.flowerbox then
    local fy = y + h - 3
    box(img, x - 1, fy + 3, w + 2, 7, C.WOOD_M2, C.OUT)
    hline(img, x, fy + 4, w, C.WOOD_HI)
    for fx = x, x + w - 1 do
      local fh = 4 + (hash2(fx, fy) % 2)
      for dy = 0, fh do px(img, fx, fy + 3 - dy, (dy < 2) and C.LEAF_L or C.LEAF_D) end
      px(img, fx, fy + 3 - fh - 1, C.OUT)
    end
  end
end

local function draw_door(img, x, y, w, h, double_door, arched)
  box(img, x, y, w, h, C.WOOD_M1, C.OUT)
  if not arched then
    box(img, x - 2, y - 2, w + 4, 4, C.WOOD_M2, C.OUT)
    hline(img, x - 1, y - 1, w + 2, C.WOOD_HI)
  end
  local ix, iy, iw, ih = x + 3, y + 3, w - 6, h - 4
  rect(img, ix, iy, iw, ih, C.WOOD_M2)
  for px_i = ix, ix + iw - 1, 6 do
    vline(img, px_i, iy, ih, C.WOOD_D2)
    if px_i + 1 < ix + iw then vline(img, px_i + 1, iy, ih, C.WOOD_L1) end
  end
  if double_door then
    local mid = ix + math.floor(iw / 2)
    vline(img, mid, iy, ih, C.OUT)
    for _, hy in ipairs({ iy + 8, iy + ih - 10 }) do
      rect(img, ix + 1, hy, 7, 3, C.DARK_OUT); hline(img, ix + 2, hy + 1, 5, C.STONE_G)
      rect(img, ix + iw - 8, hy, 7, 3, C.DARK_OUT); hline(img, ix + iw - 7, hy + 1, 5, C.STONE_G)
    end
    local ry = iy + math.floor(ih * 0.48)
    for _, rx in ipairs({ mid - 6, mid + 2 }) do
      box(img, rx, ry, 5, 6, C.WOOD_M2, C.DARK_OUT); px(img, rx + 2, ry + 1, C.STONE_G)
    end
  else
    for _, hy in ipairs({ iy + 7, iy + ih - 9 }) do
      rect(img, ix + 1, hy, 8, 3, C.DARK_OUT); hline(img, ix + 2, hy + 1, 6, C.STONE_G)
    end
    local ry = iy + math.floor(ih * 0.5)
    box(img, ix + iw - 7, ry, 5, 6, C.WOOD_M2, C.DARK_OUT)
  end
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

local function draw_slate_roof(img, x, y, w, h)
  local ridge_h = 9
  box(img, x - 3, y, w + 6, ridge_h, C.WOOD_M2, C.OUT)
  hline(img, x - 2, y + 1, w + 4, C.WOOD_HI)
  hline(img, x - 2, y + ridge_h - 2, w + 4, C.WOOD_D2)

  local ty0 = y + ridge_h
  local th_area = h - ridge_h - 5
  local tile_w, tile_h = 11, 12
  local sx0, sw = x + 6, w - 12
  rect(img, sx0, ty0, sw, th_area, C.DARK_OUT)
  local rows = math.ceil(th_area / tile_h)
  for r = 0, rows - 1 do
    local ry = ty0 + r * tile_h
    local rh = math.min(tile_h, ty0 + th_area - ry)
    if rh < 3 then break end
    local off = (r % 2 == 1) and -5 or 0
    local cx, cidx = sx0 + off, 0
    while cx < sx0 + sw do
      local bx0 = math.max(sx0, cx)
      local bx1 = math.min(sx0 + sw - 1, cx + tile_w - 1)
      local bw_eff = bx1 - bx0 + 1
      if bw_eff >= 3 then
        local hv = hash2(cidx * 19 + x, r * 31 + y) % 12
        local col = C.SLATE_M
        if hv <= 2 then col = C.SLATE_D1
        elseif hv == 3 then col = C.SLATE_D2
        elseif hv >= 9 then col = C.SLATE_L1
        end
        rect(img, bx0 + 1, ry + 1, bw_eff - 1, rh - 1, col)
        hline(img, bx0 + 1, ry + 1, bw_eff - 1, C.SLATE_HI)
        if rh >= 5 then hline(img, bx0 + 1, ry + rh - 1, bw_eff - 1, C.SLATE_D2) end
        vline(img, bx0, ry, rh, C.DARK_OUT)
      end
      cx = cx + tile_w; cidx = cidx + 1
    end
    hline(img, sx0, ry, sw, C.OUT)
  end
  local eave_y = ty0 + th_area
  box(img, x, eave_y, w, 6, C.WOOD_D1, C.OUT)
  hline(img, x + 1, eave_y + 1, w - 2, C.WOOD_M2)
  draw_post(img, x, ty0 - 1, th_area + 7, 6)
  draw_post(img, x + w - 6, ty0 - 1, th_area + 7, 6)
end

local function draw_slate_gable(img, cx, top_y, half_w, slope_h, wall_h, emblem)
  local ridge_depth = math.floor(slope_h * 0.8)
  for y_off = 0, slope_h + ridge_depth do
    local w_top = (y_off <= slope_h) and math.floor((y_off / slope_h) * half_w) or half_w
    local w_bot = (y_off >= ridge_depth) and math.floor(((y_off - ridge_depth) / slope_h) * half_w) or 0
    local py = top_y + y_off
    for dx = -w_top, w_top do
      if math.abs(dx) >= w_bot then
        local is_left = dx < 0
        local row_m = (y_off + math.floor(math.abs(dx) * 0.4)) % 10
        local col_m = math.abs(dx) % 8
        local col = is_left and C.SLATE_M or C.SLATE_D1
        if row_m == 0 then col = is_left and C.SLATE_HI or C.SLATE_M
        elseif row_m == 9 or col_m == 0 then col = C.DARK_OUT
        elseif not is_left and row_m >= 7 then col = C.SLATE_D2
        end
        px(img, cx + dx, py, col)
      end
    end
  end
  local apex_y = top_y + ridge_depth
  for dy = 0, slope_h do
    local span = math.floor((dy / slope_h) * (half_w - 5))
    if span > 0 then hline(img, cx - span, apex_y + dy, span * 2, C.WALL) end
  end
  hline(img, cx - half_w + 5, apex_y + slope_h, (half_w - 5) * 2, C.OUT)

  if wall_h > 0 then
    box(img, cx - half_w + 5, apex_y + slope_h, (half_w - 5) * 2, wall_h, C.WALL, C.OUT)
    if emblem == "window" then
      local ww = math.min(20, (half_w - 8) * 2)
      local wh = math.min(18, wall_h - 4)
      if ww >= 12 and wh >= 12 then
        draw_window(img, cx - math.floor(ww / 2), apex_y + slope_h + 2, ww, wh, {})
      end
    end
  end

  -- Emblem kecil rapi di segitiga pelana (buku / palang / botol / mawar kaca)
  local ey = apex_y + math.floor(slope_h * 0.55)
  if emblem == "rose" then
    box(img, cx - 8, ey - 8, 16, 16, C.GLASS_M, C.OUT)
    rect(img, cx - 6, ey - 6, 12, 12, C.GLASS_L)
    hline(img, cx - 7, ey, 14, C.WOOD_M1)
    vline(img, cx, ey - 7, 14, C.WOOD_M1)
    rect(img, cx - 2, ey - 2, 4, 4, C.GOLD_M)
  elseif emblem == "book" then
    box(img, cx - 9, ey - 6, 18, 12, C.GOLD_M, C.OUT)
    box(img, cx - 7, ey - 4, 6, 8, C.WALL_HI, C.OUT)
    box(img, cx + 1, ey - 4, 6, 8, C.WALL_HI, C.OUT)
  elseif emblem == "cutlery" then
    box(img, cx - 8, ey - 6, 16, 12, C.GOLD_M, C.OUT)
    vline(img, cx - 3, ey - 4, 8, C.WALL_HI)
    vline(img, cx + 3, ey - 4, 8, C.WALL_HI)
    rect(img, cx + 2, ey - 4, 3, 3, C.WALL_HI)
  elseif emblem == "cross" then
    box(img, cx - 8, ey - 7, 16, 14, C.WALL_HI, C.OUT)
    rect(img, cx - 2, ey - 5, 4, 10, C.RED_M)
    rect(img, cx - 5, ey - 2, 10, 4, C.RED_M)
  elseif emblem == "potion" then
    box(img, cx - 8, ey - 7, 16, 14, C.GOLD_M, C.OUT)
    rect(img, cx - 5, ey - 1, 10, 6, C.GLASS_L)
    rect(img, cx - 2, ey - 5, 4, 4, C.WALL_HI)
  elseif emblem == "anvil" then
    box(img, cx - 8, ey - 6, 16, 12, C.GOLD_M, C.OUT)
    rect(img, cx - 5, ey - 2, 10, 4, C.DARK_OUT)
    rect(img, cx - 3, ey + 2, 6, 2, C.STONE_G)
  end

  for dy = 0, slope_h do
    local span = math.floor((dy / slope_h) * half_w)
    for t = 0, 3 do
      local col = (t == 0 or t == 3) and C.OUT or ((t == 1) and C.WOOD_HI or C.WOOD_M2)
      px(img, cx - span, top_y + ridge_depth + dy - 1 + t, col)
      px(img, cx + span, top_y + ridge_depth + dy - 1 + t, col)
      px(img, cx - span - 1, top_y + ridge_depth + dy - 1 + t, C.OUT)
      px(img, cx + span + 1, top_y + ridge_depth + dy - 1 + t, C.OUT)
    end
    px(img, cx - span, top_y + dy, C.OUT)
    px(img, cx + span, top_y + dy, C.OUT)
  end
  draw_post(img, cx - 3, top_y - 1, ridge_depth + 4, 6)
end

local function draw_chimney(img, x, y, w, h)
  w = w or 22; h = h or 28
  draw_stone_wall(img, x + 2, y + 10, w - 4, h - 10, 5)
  box(img, x, y, w, 11, C.WALL, C.OUT)
  hline(img, x + 1, y + 1, w - 2, C.WALL_HI)
  box(img, x + 5, y + 3, w - 10, 5, C.WOOD_D2, C.OUT)
end

local function draw_step_porch(img, x, y, w, depth, sx, sw)
  local skirt = 6
  local deck = depth - skirt
  box(img, x, y, w, deck, C.WALL_SH, C.OUT)
  for rx = x + 12, x + w - 4, 14 do vline(img, rx, y + 1, deck - 2, C.STONE_B) end
  hline(img, x + 1, y + 1, w - 2, C.WALL)
  draw_stone_wall(img, x + 2, y + deck, w - 4, skirt, 5)
  if sx and sw then
    for s = 0, 1 do
      local ty = y + deck - 1 + s * 6
      box(img, sx, ty, sw, 7, C.WALL_SH, C.OUT)
      hline(img, sx + 1, ty + 1, sw - 2, C.WALL_HI)
      hline(img, sx + 1, ty + 5, sw - 2, C.STONE_B)
    end
  end
end

local function draw_railing(img, x, y, w, post_h, gap_x, gap_w)
  local ry = y + post_h - 14
  local by = y + post_h - 4
  if gap_x - x >= 14 then
    for bx = x + 9, gap_x - 9, 11 do
      box(img, bx, ry + 3, 4, by - ry - 2, C.WOOD_M2, C.OUT)
    end
    draw_beam(img, x + 2, ry, gap_x - x - 2, 4)
    draw_beam(img, x + 2, by, gap_x - x - 2, 4)
    draw_post(img, x, y, post_h, 6)
    draw_post(img, gap_x - 5, ry - 4, post_h - (ry - 4 - y), 5)
  end
  local rx0 = gap_x + gap_w
  if x + w - rx0 >= 14 then
    for bx = rx0 + 7, x + w - 11, 11 do
      box(img, bx, ry + 3, 4, by - ry - 2, C.WOOD_M2, C.OUT)
    end
    draw_beam(img, rx0, ry, x + w - rx0 - 2, 4)
    draw_beam(img, rx0, by, x + w - rx0 - 2, 4)
    draw_post(img, rx0, ry - 4, post_h - (ry - 4 - y), 5)
    draw_post(img, x + w - 6, y, post_h, 6)
  end
end

local function draw_banner(img, x, y, w, h, col)
  rect(img, x, y, w, h - 3, col)
  hline(img, x, y, w, C.OUT); vline(img, x, y, h - 3, C.OUT); vline(img, x + w - 1, y, h - 3, C.OUT)
  for dy = 0, 3 do
    for dx = dy, w - 1 - dy do
      px(img, x + dx, y + h - 4 + dy, (dx == dy or dx == w - 1 - dy) and C.OUT or col)
    end
  end
  rect(img, x + math.floor(w / 2) - 1, y + math.floor(h * 0.35), 3, 3, C.GOLD_M)
end

local function make_acad_building(name, w, h, build_fn)
  local spr = Sprite(w, h, ColorMode.RGB)
  local l_porch = spr.layers[1]; l_porch.name = "PorchFloor"
  local l_body = spr:newLayer(); l_body.name = "Body"
  local l_rail = spr:newLayer(); l_rail.name = "FrontRailing"
  local l_roof = spr:newLayer(); l_roof.name = "Roof"

  local imgs = {}
  for _, lyr in ipairs({ l_porch, l_body, l_rail, l_roof }) do
    local im = Image(w, h, ColorMode.RGB); im:clear(C.CLEAR)
    imgs[lyr.name] = im
  end
  build_fn(imgs.PorchFloor, imgs.Body, imgs.FrontRailing, imgs.Roof, w, h)
  for _, lyr in ipairs({ l_porch, l_body, l_rail, l_roof }) do
    spr:newCel(lyr, 1, imgs[lyr.name], Point(0, 0))
  end

  spr:saveAs(SRC_DIR .. "/" .. name .. ".aseprite")

  local comp = Image(w, h, ColorMode.RGB); comp:clear(C.CLEAR)
  for _, lyr in ipairs({ l_porch, l_body, l_rail, l_roof }) do
    comp:drawImage(imgs[lyr.name], Point(0, 0))
  end
  -- Ekspor 1:1 langsung ke godot/assets/art/academy/bld_*.png
  comp:saveAs(ACAD_DIR .. "/" .. name .. ".png")
  comp:saveAs(PROOF_DIR .. "/" .. name .. "_composite.png")

  -- Lembar 4 layer terpisah untuk bukti wajib #2
  local sheet = Image(w * 4 + 30, h + 20, ColorMode.RGB)
  sheet:clear(Color{ r = 240, g = 235, b = 224, a = 255 })
  for idx, k in ipairs({ "PorchFloor", "Body", "FrontRailing", "Roof" }) do
    local ox = 6 + (idx - 1) * (w + 6)
    rect(sheet, ox - 1, 9, w + 2, h + 2, C.WALL_SH)
    rect(sheet, ox, 10, w, h, Color{ r = 228, g = 222, b = 210, a = 255 })
    sheet:drawImage(imgs[k], Point(ox, 10))
  end
  sheet:saveAs(PROOF_DIR .. "/" .. name .. "_4layers.png")
  spr:close()
  return comp
end

-- =========================================================================
-- 1. BLD_MAIN (Gedung Utama Akademi Cahaya 340x280 — 3 Sayap 50° Ortogonal)
-- =========================================================================
local c_main = make_acad_building("bld_main", 340, 280, function(porch, body, rail, roof, w, h)
  draw_step_porch(porch, 18, 240, 304, 24, 138, 64)
  -- Tanpa pagar tambahan karena gedung utama asli langsung undakan terbuka
  local bx, bw = 20, 300
  draw_stone_wall(body, bx, 224, bw, 22, 6)
  draw_plaster(body, bx, 126, bw, 100, 101)
  draw_beam(body, bx - 1, 174, bw + 2, 6)
  draw_beam(body, bx - 1, 124, bw + 2, 6)

  for _, px_i in ipairs({ bx, 112, 222, bx + bw - 6 }) do
    draw_post(body, px_i, 126, 120, 6)
  end
  draw_brace(body, bx + 6, 130, 1, 10); draw_brace(body, 111, 130, -1, 10)
  draw_brace(body, 228, 130, 1, 10); draw_brace(body, bx + bw - 7, 130, -1, 10)

  -- Gerbang utama ganda lengkung + 2 panji biru Akademi
  draw_door(body, 144, 192, 52, 54, true, true)
  draw_banner(body, 124, 198, 12, 24, C.SLATE_M)
  draw_banner(body, 204, 198, 12, 24, C.SLATE_M)

  -- 3 jendela atas tengah & 2x2 jendela sayap kiri/kanan (sama persis susunan bld_main asli!)
  draw_window(body, 128, 138, 24, 28, {})
  draw_window(body, 158, 134, 24, 32, {})
  draw_window(body, 188, 138, 24, 28, {})
  for _, sx in ipairs({ 34, 72, 242, 280 }) do
    draw_window(body, sx, 138, 24, 26, {})
    draw_window(body, sx, 188, 24, 26, {})
  end

  -- Atap 50° ortogonal biru-slate (sayap kiri-kanan + tengah tinggi berpelana mawar kaca)
  draw_slate_roof(roof, 10, 44, 320, 84)
  draw_chimney(roof, 244, 18, 22, 28)
  -- 3 pelana simetris sesuai bld_main asli (kiri, tengah tinggi ber-rose window, kanan)
  draw_slate_gable(roof, 64, 48, 38, 36, 0, "none")
  draw_slate_gable(roof, 276, 48, 38, 36, 0, "none")
  draw_slate_gable(roof, 170, 20, 58, 54, 0, "rose")
  -- Penunjuk angin kecil di puncak tengah (sesuai asli)
  vline(roof, 170, 3, 17, C.OUT); vline(roof, 169, 3, 17, C.GOLD_M)
  box(roof, 171, 5, 11, 6, C.GOLD_M, C.OUT)
end)

-- =========================================================================
-- 2. BLD_LIBRARY (Perpustakaan / Arsip Akademi 200x176 — 50° Ortogonal Village)
-- =========================================================================
local c_lib = make_acad_building("bld_library", 200, 176, function(porch, body, rail, roof, w, h)
  draw_step_porch(porch, 16, 148, 168, 18, 78, 44)
  local bx, bw = 18, 164
  draw_stone_wall(body, bx, 136, bw, 18, 6)
  draw_plaster(body, bx, 80, bw, 58, 102)
  draw_beam(body, bx - 1, 108, bw + 2, 5)
  draw_beam(body, bx - 1, 78, bw + 2, 5)
  for _, px_i in ipairs({ bx, 64, 130, bx + bw - 6 }) do draw_post(body, px_i, 80, 74, 6) end

  draw_door(body, 82, 116, 36, 38, true, true)
  draw_banner(body, 69, 118, 9, 18, C.SLATE_M)
  draw_banner(body, 122, 118, 9, 18, C.SLATE_M)
  -- 4 jendela atas + 2 jendela berdaun bawah (persis bld_library asli!)
  for _, wx in ipairs({ 28, 72, 106, 150 }) do draw_window(body, wx, 86, 20, 18, {}) end
  draw_window(body, 30, 116, 22, 18, { shutters = true })
  draw_window(body, 148, 116, 22, 18, { shutters = true })

  draw_slate_roof(roof, 10, 22, 180, 60)
  draw_chimney(roof, 28, 2, 20, 24)
  draw_chimney(roof, 152, 2, 20, 24)
  draw_slate_gable(roof, 62, 26, 22, 18, 16, "window")
  draw_slate_gable(roof, 138, 26, 22, 18, 16, "window")
  -- Emblem buku kecil di tengah atap (sesuai asli!)
  box(roof, 90, 46, 20, 14, C.GOLD_M, C.OUT)
  box(roof, 92, 48, 7, 10, C.WALL_HI, C.OUT)
  box(roof, 101, 48, 7, 10, C.WALL_HI, C.OUT)
end)

-- =========================================================================
-- 3. BLD_CANTEEN (Kantin Akademi 200x176 — 50° Ortogonal Village)
-- =========================================================================
local c_cant = make_acad_building("bld_canteen", 200, 176, function(porch, body, rail, roof, w, h)
  draw_step_porch(porch, 16, 148, 168, 18, 78, 44)
  local bx, bw = 18, 164
  draw_stone_wall(body, bx, 136, bw, 18, 6)
  draw_plaster(body, bx, 80, bw, 58, 103)
  draw_beam(body, bx - 1, 108, bw + 2, 5)
  draw_beam(body, bx - 1, 78, bw + 2, 5)
  for _, px_i in ipairs({ bx, 68, 126, bx + bw - 6 }) do draw_post(body, px_i, 80, 74, 6) end

  draw_door(body, 82, 116, 36, 38, true, true)
  for _, wx in ipairs({ 28, 50, 78, 102, 132, 154 }) do draw_window(body, wx, 86, 16, 18, {}) end
  for _, wx in ipairs({ 28, 50, 132, 154 }) do draw_window(body, wx, 116, 16, 18, {}) end

  draw_slate_roof(roof, 10, 22, 180, 60)
  draw_chimney(roof, 26, 2, 20, 24)
  draw_chimney(roof, 154, 2, 20, 24)
  draw_slate_gable(roof, 100, 24, 30, 28, 0, "cutlery")
end)

-- =========================================================================
-- 4. BLD_CLINIC (Klinik Akademi 156x168 — Atap Biru Utuh 50° Village)
-- =========================================================================
local c_clinic = make_acad_building("bld_clinic", 156, 168, function(porch, body, rail, roof, w, h)
  draw_step_porch(porch, 14, 136, 128, 20, 58, 40)

  local bx, bw = 18, 120
  draw_stone_wall(body, bx, 106, bw, 34, 6)
  draw_plaster(body, bx, 74, bw, 34, 104)
  draw_beam(body, bx - 1, 104, bw + 2, 5)
  draw_beam(body, bx - 1, 72, bw + 2, 5)
  draw_post(body, bx, 74, 66, 6); draw_post(body, bx + bw - 6, 74, 66, 6)
  draw_brace(body, bx + 6, 78, 1, 9); draw_brace(body, bx + bw - 7, 78, -1, 9)

  draw_door(body, 64, 108, 28, 32, false, false)
  draw_window(body, 30, 80, 22, 18, { flowerbox = true })
  draw_window(body, 67, 80, 22, 18, {})
  draw_window(body, 104, 80, 22, 18, { flowerbox = true })
  draw_window(body, 30, 112, 24, 18, { flowerbox = true })
  draw_window(body, 102, 112, 24, 18, { flowerbox = true })

  draw_slate_roof(roof, 10, 20, 136, 56)
  draw_chimney(roof, 24, 2, 20, 22)
  draw_slate_gable(roof, 78, 22, 24, 24, 0, "cross")
end)

-- =========================================================================
-- 5. BLD_FORGE (Bengkel / Pandai Besi Akademi 156x168 — Atap Biru Utuh 50°)
-- =========================================================================
local c_forge = make_acad_building("bld_forge", 156, 168, function(porch, body, rail, roof, w, h)
  draw_step_porch(porch, 14, 136, 128, 20, 34, 38)
  local bx, bw = 18, 120
  draw_stone_wall(body, bx, 106, bw, 34, 6)
  draw_plaster(body, bx, 74, bw, 34, 105)
  draw_beam(body, bx - 1, 104, bw + 2, 5)
  draw_beam(body, bx - 1, 72, bw + 2, 5)
  draw_post(body, bx, 74, 66, 6); draw_post(body, bx + bw - 6, 74, 66, 6)

  draw_door(body, 38, 108, 28, 32, false, false)
  draw_window(body, 32, 80, 22, 18, { shutters = true })
  draw_window(body, 100, 80, 22, 18, { shutters = true })
  -- Kanopi kayu bengkel meja kerja kanan rapi (sesuai siluet bld_forge asli!)
  local ax, ay, aw = 78, 104, 54
  box(body, ax, ay, aw, 12, C.WOOD_M1, C.OUT)
  for sx = 0, aw - 6, 9 do
    rect(body, ax + sx + 1, ay + 1, 7, 10, ((sx / 9) % 2 == 0) and C.WOOD_M2 or C.WOOD_D1)
    hline(body, ax + sx + 1, ay + 1, 7, C.WOOD_HI)
    vline(body, ax + sx, ay, 12, C.OUT)
  end
  hline(body, ax, ay + 11, aw, C.OUT)
  draw_post(body, ax + 1, ay + 12, 24, 4); draw_post(body, ax + aw - 5, ay + 12, 24, 4)
  box(body, ax + 8, ay + 22, 36, 12, C.WOOD_M2, C.OUT)
  hline(body, ax + 9, ay + 23, 34, C.WOOD_HI)

  draw_slate_roof(roof, 10, 20, 136, 56)
  draw_chimney(roof, 24, 2, 20, 22)
  draw_slate_gable(roof, 78, 22, 24, 24, 0, "anvil")
end)

-- =========================================================================
-- 6. BLD_HOUSE (Asrama Akademi 168x172 — Atap Biru Utuh 50° Village)
-- =========================================================================
local c_house = make_acad_building("bld_house", 168, 172, function(porch, body, rail, roof, w, h)
  draw_step_porch(porch, 14, 140, 140, 20, 62, 44)

  local bx, bw = 18, 132
  draw_stone_wall(body, bx, 110, bw, 34, 6)
  draw_plaster(body, bx, 76, bw, 36, 106)
  draw_beam(body, bx - 1, 108, bw + 2, 5)
  draw_beam(body, bx - 1, 74, bw + 2, 5)
  for _, px_i in ipairs({ bx, 58, 104, bx + bw - 6 }) do draw_post(body, px_i, 76, 68, 6) end

  draw_door(body, 66, 110, 36, 34, true, true)
  draw_window(body, 74, 82, 20, 18, { flowerbox = true })
  draw_window(body, 28, 82, 22, 18, { shutters = false, flowerbox = true })
  draw_window(body, 118, 82, 22, 18, { shutters = false, flowerbox = true })
  draw_window(body, 28, 114, 22, 18, { flowerbox = true })
  draw_window(body, 118, 114, 22, 18, { flowerbox = true })

  draw_slate_roof(roof, 10, 20, 148, 58)
  draw_chimney(roof, 26, 2, 20, 22)
  draw_chimney(roof, 122, 2, 20, 22)
  draw_slate_gable(roof, 84, 20, 32, 30, 0, "none")
end)

-- =========================================================================
-- 7. BLD_LAB (Laboratorium Alkimia Akademi 196x172 — 50° Ortogonal Village)
-- =========================================================================
local c_lab = make_acad_building("bld_lab", 196, 172, function(porch, body, rail, roof, w, h)
  draw_step_porch(porch, 16, 144, 164, 18, 76, 44)
  local bx, bw = 18, 160
  draw_stone_wall(body, bx, 132, bw, 18, 6)
  draw_plaster(body, bx, 78, bw, 56, 107)
  draw_beam(body, bx - 1, 106, bw + 2, 5)
  draw_beam(body, bx - 1, 76, bw + 2, 5)
  for _, px_i in ipairs({ bx, 66, 124, bx + bw - 6 }) do draw_post(body, px_i, 78, 72, 6) end

  draw_door(body, 80, 112, 36, 38, true, true)
  for _, wx in ipairs({ 30, 142 }) do
    draw_window(body, wx, 84, 24, 18, {})
    draw_window(body, wx, 112, 24, 18, {})
  end
  draw_window(body, 75, 84, 20, 18, {})
  draw_window(body, 101, 84, 20, 18, {})

  draw_slate_roof(roof, 10, 20, 176, 60)
  draw_chimney(roof, 146, 2, 20, 22)
  draw_slate_gable(roof, 98, 20, 34, 32, 0, "potion")
end)

-- =========================================================================
-- 8 & 9. BLD_GREENHOUSE & BLD_LAB_GLASS (Rumah Kaca 50° Ortogonal Village!)
-- =========================================================================
local function build_glasshouse(name, cool_tint)
  return make_acad_building(name, 132, 156, function(porch, body, rail, roof, w, h)
    draw_step_porch(porch, 14, 128, 104, 18, 46, 40)
    local bx, bw = 16, 100
    draw_stone_wall(body, bx, 114, bw, 20, 6)
    -- Dinding kaca penuh berbingkai kayu Village (tanaman hijau terlihat lembut di dalam!)
    box(body, bx, 72, bw, 44, cool_tint and C.SLATE_D1 or C.GLASS_M, C.OUT)
    for px_i = bx + 4, bx + bw - 5 do
      for py = 76, 112 do
        local is_leaf = (py > 94 and ((px_i + py) % 5 < 2)) or (py > 102)
        if is_leaf and not cool_tint then
          px(body, px_i, py, ((px_i + py) % 3 == 0) and C.LEAF_L or C.LEAF_D)
        elseif ((px_i + py) % 14 == 0 or (px_i + py) % 14 == 1) then
          px(body, px_i, py, C.GLASS_HI)
        elseif ((px_i + py) % 14 == 2) then
          px(body, px_i, py, C.GLASS_L)
        end
      end
    end
    -- Tiang & balok kayu rapi
    draw_beam(body, bx - 1, 70, bw + 2, 5)
    draw_beam(body, bx, 92, bw, 4)
    for _, px_i in ipairs({ bx, 46, 80, bx + bw - 6 }) do draw_post(body, px_i, 72, 62, 6) end
    draw_door(body, 50, 96, 32, 38, true, false)

    -- Atap kaca 50° ortogonal berbingkai kayu + lis genteng biru di kiri/kanan (NO kristal aneh!)
    draw_slate_roof(roof, 10, 18, 112, 56)
    -- Panel skylight kaca lebar 50° di tengah atap
    local sx, sy, sw, sh = 26, 28, 80, 40
    box(roof, sx, sy, sw, sh, cool_tint and C.SLATE_M or C.GLASS_M, C.OUT)
    for py = sy + 2, sy + sh - 3 do
      for px_i = sx + 2, sx + sw - 3 do
        local d = (px_i + py) % 16
        if d == 0 or d == 1 then px(roof, px_i, py, C.GLASS_HI)
        elseif d == 2 then px(roof, px_i, py, C.GLASS_L)
        elseif (not cool_tint) and py > sy + 24 and ((px_i * 3 + py) % 7 < 2) then px(roof, px_i, py, C.LEAF_D)
        end
      end
    end
    for mx = sx + 20, sx + sw - 10, 20 do draw_post(roof, mx - 2, sy, sh, 4) end
    draw_beam(roof, sx, sy + 19, sw, 4)
  end)
end

local c_green = build_glasshouse("bld_greenhouse", false)
local c_labg  = build_glasshouse("bld_lab_glass", true)

-- =========================================================================
-- BUKTI WAJIB #1: Perbandingan 1:1 Akademi vs house_arka & house_cottage
-- =========================================================================
local function load_layered(prefix)
  local parts = { "_porch_floor.png", "_body.png", "_front_railing.png", "_roof.png" }
  local first = Image{ fromFile = LAYER_DIR .. "/" .. prefix .. parts[1] }
  local out = Image(first.width, first.height, ColorMode.RGB); out:clear(C.CLEAR)
  for _, suf in ipairs(parts) do out:drawImage(Image{ fromFile = LAYER_DIR .. "/" .. prefix .. suf }, Point(0, 0)) end
  return out
end

local ref_arka = load_layered("house_arka")
local ref_cot = load_layered("house_cottage")
local pad = 16
local r1 = { ref_arka, ref_cot, c_main }
local r2 = { c_lib, c_cant, c_lab, c_house }
local r3 = { c_clinic, c_forge, c_green, c_labg }

local function rm(items)
  local tw, mh = pad, 0
  for _, im in ipairs(items) do tw = tw + im.width + pad; if im.height > mh then mh = im.height end end
  return tw, mh
end

local w1, h1 = rm(r1); local w2, h2 = rm(r2); local w3, h3 = rm(r3)
local cw = math.max(w1, w2, w3)
local ch = pad + h1 + pad + h2 + pad + h3 + pad
local cmp = Image(cw, ch, ColorMode.RGB)
cmp:clear(Color{ r = 122, g = 152, b = 88, a = 255 })

local function place_row(items, ry, rh)
  local cx = pad
  for _, im in ipairs(items) do cmp:drawImage(im, Point(cx, ry + rh - im.height)); cx = cx + im.width + pad end
end
place_row(r1, pad, h1)
place_row(r2, pad + h1 + pad, h2)
place_row(r3, pad + h1 + pad + h2 + pad, h3)
cmp:saveAs(PROOF_DIR .. "/comparison_1to1_academy_vs_village.png")
print("BATCH2_ACADEMY_OK")
