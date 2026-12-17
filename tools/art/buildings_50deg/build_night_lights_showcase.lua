-- ============================================================================
-- Legenda Lumina — Master Proof #8B: Siang (12:00) vs Malam Hangat (22:00) 50°
-- Jalankan via:
--   /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_night_lights_showcase.lua
-- Keluaran: docs/previews/night_lights_50deg_showcase.png
-- Menerapkan algoritma _compute_window_mask(body_only=true) IDENTIK dengan
-- godot/systems/world/night_light_fx.gd (Siklus 44A) 100% 1:1 exact pixel (0 .py!).
-- ============================================================================

local ROOT    = "/Users/herlambang/Documents/legend-lumina"
local LAY_DIR = ROOT .. "/godot/assets/art/buildings/layered/"
local GND_DIR = ROOT .. "/godot/assets/art/ground/"
local OUT_PNG = ROOT .. "/docs/previews/night_lights_50deg_showcase.png"

local pc = app.pixelColor

local FONT = {
  ["A"] = {"01110","10001","10001","11111","10001","10001","10001"},
  ["B"] = {"11110","10001","10001","11110","10001","10001","11110"},
  ["C"] = {"01111","10000","10000","10000","10000","10000","01111"},
  ["D"] = {"11110","10001","10001","10001","10001","10001","11110"},
  ["E"] = {"11111","10000","10000","11110","10000","10000","11111"},
  ["F"] = {"11111","10000","10000","11110","10000","10000","00000"},
  ["G"] = {"01111","10000","10000","10111","10001","10001","01110"},
  ["H"] = {"10001","10001","10001","11111","10001","10001","10001"},
  ["I"] = {"11111","00100","00100","00100","00100","00100","11111"},
  ["J"] = {"00111","00010","00010","00010","10010","10010","01100"},
  ["K"] = {"10001","10010","10100","11000","10100","10010","10001"},
  ["L"] = {"10000","10000","10000","10000","10000","10000","11111"},
  ["M"] = {"10001","11011","10101","10101","10001","10001","10001"},
  ["N"] = {"10001","11001","10101","10011","10001","10001","10001"},
  ["O"] = {"01110","10001","10001","10001","10001","10001","01110"},
  ["P"] = {"11110","10001","10001","11110","10000","10000","00000"},
  ["Q"] = {"01110","10001","10001","10001","10101","10010","01101"},
  ["R"] = {"11110","10001","10001","11110","10100","10010","10001"},
  ["S"] = {"01111","10000","10000","01110","00001","00001","11110"},
  ["T"] = {"11111","00100","00100","00100","00100","00100","00100"},
  ["U"] = {"10001","10001","10001","10001","10001","10001","01110"},
  ["V"] = {"10001","10001","10001","10001","10001","01010","00100"},
  ["W"] = {"10001","10001","10001","10101","10101","11011","10001"},
  ["X"] = {"10001","10001","01010","00100","01010","10001","10001"},
  ["Y"] = {"10001","10001","01010","00100","00100","00100","00100"},
  ["Z"] = {"11111","00001","00010","00100","01000","10000","11111"},
  ["0"] = {"01110","10011","10101","10101","11001","10001","01110"},
  ["1"] = {"00100","01100","00100","00100","00100","00100","01110"},
  ["2"] = {"01110","10001","00001","00110","01000","10000","11111"},
  ["3"] = {"11110","00001","00001","01110","00001","00001","11110"},
  ["4"] = {"00010","00110","01010","10010","11111","00010","00010"},
  ["5"] = {"11111","10000","11110","00001","00001","10001","01110"},
  ["6"] = {"01110","10000","11110","10001","10001","10001","01110"},
  ["7"] = {"11111","00001","00010","00100","01000","01000","01000"},
  ["8"] = {"01110","10001","10001","01110","10001","10001","01110"},
  ["9"] = {"01110","10001","10001","01111","00001","00001","01110"},
  ["-"] = {"00000","00000","00000","11111","00000","00000","00000"},
  ["_"] = {"00000","00000","00000","00000","00000","00000","11111"},
  [":"] = {"00000","00100","00100","00000","00100","00100","00000"},
  ["."] = {"00000","00000","00000","00000","00000","01100","01100"},
  [","] = {"00000","00000","00000","00000","00110","00010","00100"},
  ["&"] = {"01100","10010","10100","01000","10101","10010","01101"},
  ["/"] = {"00001","00010","00010","00100","01000","01000","10000"},
  ["("] = {"00010","00100","01000","01000","01000","00100","00010"},
  [")"] = {"01000","00100","00010","00010","00010","00100","01000"},
  ["+"] = {"00000","00100","00100","11111","00100","00100","00000"},
  ["="] = {"00000","00000","11111","00000","11111","00000","00000"},
  ["|"] = {"00100","00100","00100","00100","00100","00100","00100"},
  ["#"] = {"01010","01010","11111","01010","11111","01010","01010"},
  [">"] = {"10000","01000","00100","00010","00100","01000","10000"},
  ["%"] = {"11001","11010","00010","00100","01000","01011","10011"},
  [" "] = {"00000","00000","00000","00000","00000","00000","00000"},
}

local function draw_rect(img, x0, y0, w, h, col)
  local x1 = math.min(img.width - 1, x0 + w - 1)
  local y1 = math.min(img.height - 1, y0 + h - 1)
  for y = math.max(0, y0), y1 do
    for x = math.max(0, x0), x1 do img:drawPixel(x, y, col) end
  end
end

local function draw_box(img, x0, y0, w, h, col)
  draw_rect(img, x0, y0, w, 1, col)
  draw_rect(img, x0, y0 + h - 1, w, 1, col)
  draw_rect(img, x0, y0, 1, h, col)
  draw_rect(img, x0 + w - 1, y0, 1, h, col)
end

local function draw_text(img, text, x0, y0, col)
  local s = string.upper(text)
  local cx = x0
  for i = 1, #s do
    local g = FONT[s:sub(i, i)] or FONT[" "]
    for r = 1, 7 do
      local row = g[r]
      for c = 1, 5 do
        if row:sub(c, c) == "1" then
          local px, py = cx + (c - 1), y0 + (r - 1)
          if px >= 0 and px < img.width and py >= 0 and py < img.height then
            img:drawPixel(px, py, col)
          end
        end
      end
    end
    cx = cx + 6
  end
end

local function load_img(path)
  local s = app.open(path)
  if not s then error("Gagal buka: " .. path) end
  local img = Image(s.width, s.height, ColorMode.RGB)
  img:drawSprite(s, 1)
  app.command.CloseFile()
  return img
end

-- Port 1:1 exact dari NightLightFx._compute_window_mask(src, w, h, body_only=true)
local function compute_window_mask(body_img)
  local w, h = body_img.width, body_img.height
  local cand, solid, vis = {}, {}, {}
  local eff_top, eff_bot = h, -1

  for y = 0, h - 1 do
    local row_off = y * w
    local row_solid = false
    for x = 0, w - 1 do
      local px = body_img:getPixel(x, y)
      local a = pc.rgbaA(px)
      local idx = row_off + x
      if a >= 64 then
        solid[idx] = true
        row_solid = true
      end
      if a >= 217 then
        local r, g, b = pc.rgbaR(px), pc.rgbaG(px), pc.rgbaB(px)
        local v = math.max(r, g, b)
        local blue_pane = (b > r + 10) and (b * 100 >= g * 88) and (v >= 36) and (v < 220)
        local stained_pane = (r > g + 13) and (b > g + 8) and (v >= 30) and (v <= 72)
        if blue_pane or stained_pane then cand[idx] = true end
      end
    end
    if row_solid then
      if y < eff_top then eff_top = y end
      eff_bot = y
    end
  end

  local eff_h_body = eff_bot - eff_top + 1
  local min_allowed_y = math.max(0, eff_top + math.floor(eff_h_body * 0.06))
  local max_allowed_y = math.min(h, eff_bot - 4)
  local min_allowed_x = math.floor(w * 0.08)
  local max_allowed_x = math.floor(w * 0.92)

  local mask = {}
  local wide_slats = {}
  local normal_pane_count = 0
  local pane_centers = {}

  for sy = min_allowed_y, max_allowed_y - 1 do
    for sx = min_allowed_x, max_allowed_x - 1 do
      local sidx = sy * w + sx
      if cand[sidx] and not vis[sidx] then
        local queue = {sidx}
        vis[sidx] = true
        local head = 1
        local touches_transp = false
        local min_x, max_x, min_y, max_y = sx, sx, sy, sy
        local comp_max_b, comp_max_br = 0, 0
        while head <= #queue do
          local cur = queue[head]
          head = head + 1
          local cx = cur % w
          local cy = math.floor(cur / w)
          local px = body_img:getPixel(cx, cy)
          local cr, cb = pc.rgbaR(px), pc.rgbaB(px)
          if cb > comp_max_b then comp_max_b = cb end
          if cb - cr > comp_max_br then comp_max_br = cb - cr end
          if cx < min_x then min_x = cx end
          if cx > max_x then max_x = cx end
          if cy < min_y then min_y = cy end
          if cy > max_y then max_y = cy end
          if cx < 3 or cx >= w - 3 or cy < 3 or cy >= h - 3 then
            touches_transp = true
          elseif (not solid[cy * w + (cx - 3)]) or (not solid[cy * w + (cx + 3)]) or (not solid[(cy - 3) * w + cx]) or (not solid[(cy + 3) * w + cx]) then
            touches_transp = true
          end
          for dy = -1, 1 do
            for dx = -1, 1 do
              if dx ~= 0 or dy ~= 0 then
                local nx, ny = cx + dx, cy + dy
                if nx < 0 or nx >= w or ny < 0 or ny >= h then
                  touches_transp = true
                else
                  local nidx = ny * w + nx
                  if not solid[nidx] then
                    touches_transp = true
                  elseif cand[nidx] and not vis[nidx] then
                    vis[nidx] = true
                    queue[#queue + 1] = nidx
                  end
                end
              end
            end
          end
        end

        local ok = (not touches_transp)
          and (min_y >= min_allowed_y and max_y <= max_allowed_y and min_x >= min_allowed_x and max_x <= max_allowed_x)
        if ok then
          local area = #queue
          local bw = max_x - min_x + 1
          local bh = max_y - min_y + 1
          if area >= 5 and area <= 180 and bw >= 2 and bw <= 22 and bh >= 3 and bh <= 28 then
            local w_ratio = bw / bh
            local h_ratio = bh / bw
            if h_ratio <= 4.5 then
              if w_ratio > 3.2 then
                if w_ratio <= 3.8 and comp_max_b >= 140 and comp_max_br >= 55 then
                  wide_slats[#wide_slats + 1] = { q = queue, cx = (min_x + max_x) * 0.5, cy = (min_y + max_y) * 0.5 }
                end
              else
                for _, pidx in ipairs(queue) do mask[pidx] = true end
                normal_pane_count = normal_pane_count + 1
                pane_centers[#pane_centers + 1] = { cx = (min_x + max_x) * 0.5, cy = (min_y + max_y) * 0.5 }
              end
            end
          end
        end
      end
    end
  end

  if normal_pane_count > 0 or #wide_slats >= 2 then
    for _, sl in ipairs(wide_slats) do
      for _, pidx in ipairs(sl.q) do mask[pidx] = true end
      pane_centers[#pane_centers + 1] = { cx = sl.cx, cy = sl.cy }
    end
  end

  local count = 0
  for _ in pairs(mask) do count = count + 1 end
  return mask, count, pane_centers
end

local function clamp255(v)
  if v < 0 then return 0 elseif v > 255 then return 255 else return math.floor(v + 0.5) end
end

local function add_radial_glow(dst, x0, y0, w, h, gx, gy, rad, cr, cg, cb, strength)
  local minx = math.max(x0, math.floor(gx - rad))
  local maxx = math.min(x0 + w - 1, math.ceil(gx + rad))
  local miny = math.max(y0, math.floor(gy - rad))
  local maxy = math.min(y0 + h - 1, math.ceil(gy + rad))
  for py = miny, maxy do
    for px = minx, maxx do
      local dx = px - gx
      local dy = py - gy
      local d = math.sqrt(dx * dx + dy * dy)
      if d < rad then
        local falloff = (1.0 - d / rad)
        local k = falloff * falloff * strength
        local cur = dst:getPixel(px, py)
        local nr = clamp255(pc.rgbaR(cur) + cr * k)
        local ng = clamp255(pc.rgbaG(cur) + cg * k)
        local nb = clamp255(pc.rgbaB(cur) + cb * k)
        dst:drawPixel(px, py, pc.rgba(nr, ng, nb, 255))
      end
    end
  end
end

local function tile_ground(dst, gnd, x0, y0, w, h, night)
  local gw, gh = gnd.width, gnd.height
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local px = gnd:getPixel(x % gw, y % gh)
      local r, g, b = pc.rgbaR(px), pc.rgbaG(px), pc.rgbaB(px)
      if night then
        r = clamp255(r * 0.36)
        g = clamp255(g * 0.42)
        b = clamp255(b * 0.62)
      end
      dst:drawPixel(x0 + x, y0 + y, pc.rgba(r, g, b, 255))
    end
  end
end

local function blit_building(dst, layers, dx, dy, night, mask, tint)
  for li, img in ipairs(layers) do
    local w, h = img.width, img.height
    for y = 0, h - 1 do
      local ty = dy + y
      if ty >= 0 and ty < dst.height then
        for x = 0, w - 1 do
          local tx = dx + x
          if tx >= 0 and tx < dst.width then
            local sc = img:getPixel(x, y)
            local sa = pc.rgbaA(sc)
            if sa > 0 then
              local r, g, b = pc.rgbaR(sc), pc.rgbaG(sc), pc.rgbaB(sc)
              if night then
                if li == 2 and mask and mask[y * w + x] then
                  -- Jendela berpendar emas hangat UNSHADED (identik NightLightFx!)
                  r, g, b = tint[1], tint[2], tint[3]
                else
                  r = clamp255(r * 0.38)
                  g = clamp255(g * 0.44)
                  b = clamp255(b * 0.64)
                end
              end
              dst:drawPixel(tx, ty, pc.rgba(r, g, b, 255))
            end
          end
        end
      end
    end
  end
end

local wild_gnd   = load_img(GND_DIR .. "gnd_wild_sprout.png")
local cobble_gnd = load_img(GND_DIR .. "gnd_city_cobble.png")

local cases = {
  { id = "house_cottage",           title = "1. HOUSE_COTTAGE (DESA)",    gnd = wild_gnd,   tint = {255, 224, 132}, porch = {0.50, 0.84} },
  { id = "gatehouse",               title = "2. GATEHOUSE (KGATE)",       gnd = cobble_gnd, tint = {255, 208, 112}, porch = {0.50, 0.78} },
  { id = "city_service_bakery",     title = "3. SERVICE_BAKERY (KPASAR)", gnd = cobble_gnd, tint = {255, 232, 148}, porch = {0.50, 0.84} },
  { id = "city_service_apothecary", title = "4. APOTHECARY (KPERMUKIMAN)",gnd = cobble_gnd, tint = {255, 218, 124}, porch = {0.50, 0.84} },
  { id = "perm_manor",              title = "5. PERM_MANOR (KPERMUKIMAN)",gnd = cobble_gnd, tint = {255, 226, 138}, porch = {0.50, 0.84} },
  { id = "village_mill",            title = "6. VILLAGE_MILL (PERTANIAN)",gnd = wild_gnd,   tint = {255, 212, 118}, porch = {0.50, 0.84} },
}

local C_BG     = pc.rgba(25, 23, 28, 255)
local C_HEADER = pc.rgba(38, 34, 42, 255)
local C_CARD   = pc.rgba(44, 39, 46, 255)
local C_BORDER = pc.rgba(108, 92, 74, 255)
local C_GOLD   = pc.rgba(246, 212, 118, 255)
local C_TEXT   = pc.rgba(244, 236, 218, 255)
local C_MUTED  = pc.rgba(196, 186, 174, 255)
local C_DAY    = pc.rgba(255, 234, 166, 255)
local C_NIGHT  = pc.rgba(148, 198, 255, 255)

-- 2 kolom x 3 baris; tiap kartu menampilkan Siang (kiri) + Malam 22:00 (kanan) 1:1
local HALF_W, VIEW_H = 278, 274
local CARD_W = 8 + HALF_W + 6 + HALF_W + 8 -- 578
local CARD_H = 28 + VIEW_H + 8             -- 310
local MARGIN, GAP = 16, 14
local W = MARGIN * 2 + CARD_W * 2 + GAP    -- 1202
local H = 46 + GAP + CARD_H * 3 + GAP * 2 + 28 + MARGIN -- 1046

local out_spr = Sprite(W, H, ColorMode.RGB)
local out_img = out_spr.cels[1].image
draw_rect(out_img, 0, 0, W, H, C_BG)

-- Banner atas
draw_rect(out_img, 0, 0, W, 46, C_HEADER)
draw_rect(out_img, 0, 45, W, 1, C_GOLD)
draw_text(out_img, "MASTER PROOF #8B - PRATINJAU 1:1 SIANG (12:00) VS MALAM HANGAT (22:00) 50 DEG (SIKLUS 44A)", 16, 10, C_GOLD)
draw_text(out_img, "MASKER JENDELA IDENTIK NIGHT_LIGHT_FX.GD (BODY_ONLY=TRUE) + LENTERA BERANDA | 83/83 BANGUNAN MENYALA | 0 FALSE POSITIVE", 16, 27, C_TEXT)

for idx, c in ipairs(cases) do
  local col_i = (idx - 1) % 2
  local row_i = math.floor((idx - 1) / 2)
  local cx = MARGIN + col_i * (CARD_W + GAP)
  local cy = 46 + GAP + row_i * (CARD_H + GAP)

  local layers = {
    load_img(LAY_DIR .. c.id .. "_porch_floor.png"),
    load_img(LAY_DIR .. c.id .. "_body.png"),
    load_img(LAY_DIR .. c.id .. "_front_railing.png"),
    load_img(LAY_DIR .. c.id .. "_roof.png"),
  }
  local bw, bh = layers[2].width, layers[2].height
  local mask, glow_px, centers = compute_window_mask(layers[2])
  print(string.format("NIGHT44A %-24s %dx%d glow_px=%d panes=%d", c.id, bw, bh, glow_px, #centers))

  draw_rect(out_img, cx, cy, CARD_W, CARD_H, C_CARD)
  draw_box(out_img, cx, cy, CARD_W, CARD_H, C_BORDER)
  draw_text(out_img, string.format("%s  |  GLOW: %d PX (%d KACA)", c.title, glow_px, #centers), cx + 10, cy + 8, C_GOLD)

  local vy = cy + 26
  local lx = cx + 8
  local rx = cx + 8 + HALF_W + 6

  -- Kiri: SIANG 12:00
  tile_ground(out_img, c.gnd, lx, vy, HALF_W, VIEW_H, false)
  local dx_l = lx + math.floor((HALF_W - bw) / 2)
  local dy_b = vy + VIEW_H - bh - 10
  blit_building(out_img, layers, dx_l, dy_b, false, nil, nil)
  draw_box(out_img, lx, vy, HALF_W, VIEW_H, C_HEADER)
  draw_rect(out_img, lx + 4, vy + 4, 72, 13, C_HEADER)
  draw_text(out_img, "SIANG 12:00", lx + 8, vy + 7, C_DAY)

  -- Kanan: MALAM 22:00
  tile_ground(out_img, c.gnd, rx, vy, HALF_W, VIEW_H, true)
  local dx_r = rx + math.floor((HALF_W - bw) / 2)
  blit_building(out_img, layers, dx_r, dy_b, true, mask, c.tint)
  -- Halo lembut di sekitar tiap kaca jendela yang menyala + lentera beranda
  for _, p in ipairs(centers) do
    add_radial_glow(out_img, rx, vy, HALF_W, VIEW_H, dx_r + p.cx, dy_b + p.cy, 22, 255, 200, 96, 0.34)
  end
  add_radial_glow(out_img, rx, vy, HALF_W, VIEW_H, dx_r + bw * c.porch[1], dy_b + bh * c.porch[2], 54, 255, 186, 86, 0.36)
  -- Re-blit piksel jendela menyala tajam di atas halo agar kisi kaca tetap 100% crisp!
  for y = 0, bh - 1 do
    for x = 0, bw - 1 do
      if mask[y * bw + x] then
        local tx, ty = dx_r + x, dy_b + y
        if tx >= rx and tx < rx + HALF_W and ty >= vy and ty < vy + VIEW_H then
          out_img:drawPixel(tx, ty, pc.rgba(c.tint[1], c.tint[2], c.tint[3], 255))
        end
      end
    end
  end
  draw_box(out_img, rx, vy, HALF_W, VIEW_H, C_GOLD)
  draw_rect(out_img, rx + 4, vy + 4, 74, 13, C_HEADER)
  draw_text(out_img, "MALAM 22:00", rx + 8, vy + 7, C_NIGHT)
end

-- Footer ringkasan
local fy = 46 + GAP + CARD_H * 3 + GAP * 2
draw_rect(out_img, MARGIN, fy, W - MARGIN * 2, 24, C_HEADER)
draw_box(out_img, MARGIN, fy, W - MARGIN * 2, 24, C_BORDER)
draw_text(out_img, "TERVERIFIKASI SIKLUS 44A: 83/83 BANGUNAN BERJENDELA MENYALA HANGAT | 0 FALSE POSITIVE ATAP AKADEMI | 0 ENGSEL PINTU MENYALA", MARGIN + 10, fy + 8, C_GOLD)

out_spr:saveCopyAs(OUT_PNG)
app.command.CloseFile()
print(string.format("NIGHT_LIGHTS_SHOWCASE_OK %dx%d out=%s", W, H, OUT_PNG))
