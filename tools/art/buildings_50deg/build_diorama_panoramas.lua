-- Ekspor 4 Lembar Panorama PNG 1:1 Nyata — Legenda Lumina
-- Jalankan via: /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_diorama_panoramas.lua
-- 100% 1:1 komposit piksel asli (0 resize) dengan Y-sort akurat & kanopi building_kit.png asli.

local ROOT = "/Users/herlambang/Documents/legend-lumina"
local LAYERED_DIR = ROOT .. "/godot/assets/art/buildings/layered"
local BLD_DIR = ROOT .. "/godot/assets/art/buildings"
local ACAD_DIR = ROOT .. "/godot/assets/art/academy"
local GND_DIR = ROOT .. "/godot/assets/art/ground"
local NAT_DIR = ROOT .. "/godot/assets/art/nature"
local TRP_DIR = ROOT .. "/godot/assets/art/transport"
local PRP_DIR = ROOT .. "/godot/assets/art/props"
local ANI_DIR = ROOT .. "/godot/assets/art/animals"
local SWP_DIR = ROOT .. "/godot/assets/art/swamp"
local INT_DIR = ROOT .. "/godot/assets/art/interior"
local OUT_DIR = ROOT .. "/docs/previews/diorama_50deg"
local ONLY_MODE = os.getenv("ONLY_PANORAMAS") or ""
local RUN_123 = (ONLY_MODE == "" or ONLY_MODE == "123")
local RUN_45  = (ONLY_MODE == "" or ONLY_MODE == "45")
local RUN_6   = (ONLY_MODE == "" or ONLY_MODE == "6")
local RUN_7   = (ONLY_MODE == "" or ONLY_MODE == "7")
local RUN_8   = (ONLY_MODE == "" or ONLY_MODE == "8")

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
  ["|"] = {"00100","00100","00100","00100","00100","00100","00100"},
  [" "] = {"00000","00000","00000","00000","00000","00000","00000"},
}

local function draw_rect(img, x0, y0, w, h, col)
  local x1 = math.min(img.width - 1, x0 + w - 1)
  local y1 = math.min(img.height - 1, y0 + h - 1)
  for y = math.max(0, y0), y1 do
    for x = math.max(0, x0), x1 do
      img:drawPixel(x, y, col)
    end
  end
end

local function draw_text(img, text, x0, y0, col, scale)
  scale = scale or 1
  local s = string.upper(text)
  local cx = x0
  for i = 1, #s do
    local glyph = FONT[s:sub(i, i)] or FONT[" "]
    for r = 1, 7 do
      local row = glyph[r]
      for c = 1, 5 do
        if row:sub(c, c) == "1" then
          for sy = 0, scale - 1 do
            for sx = 0, scale - 1 do
              local px = cx + (c - 1) * scale + sx
              local py = y0 + (r - 1) * scale + sy
              if px >= 0 and px < img.width and py >= 0 and py < img.height then
                img:drawPixel(px, py, col)
              end
            end
          end
        end
      end
    end
    cx = cx + 6 * scale
  end
end

local function alpha_blend(dst_c, src_c)
  local sa = pc.rgbaA(src_c)
  if sa == 0 then return dst_c end
  if sa == 255 then return src_c end
  local sr, sg, sb = pc.rgbaR(src_c), pc.rgbaG(src_c), pc.rgbaB(src_c)
  local dr, dg, db, da = pc.rgbaR(dst_c), pc.rgbaG(dst_c), pc.rgbaB(dst_c), pc.rgbaA(dst_c)
  local inv = 255 - sa
  local nr = math.floor((sr * sa + dr * inv + 127) / 255)
  local ng = math.floor((sg * sa + dg * inv + 127) / 255)
  local nb = math.floor((sb * sa + db * inv + 127) / 255)
  local na = math.min(255, sa + math.floor((da * inv + 127) / 255))
  return pc.rgba(nr, ng, nb, na)
end

local function blit_image(dst, src, dx, dy)
  for y = 0, src.height - 1 do
    local ty = dy + y
    if ty >= 0 and ty < dst.height then
      for x = 0, src.width - 1 do
        local tx = dx + x
        if tx >= 0 and tx < dst.width then
          local sc = src:getPixel(x, y)
          if pc.rgbaA(sc) > 0 then
            dst:drawPixel(tx, ty, alpha_blend(dst:getPixel(tx, ty), sc))
          end
        end
      end
    end
  end
end

local function blit_region(dst, src, sx0, sy0, rw, rh, dx, dy)
  for y = 0, rh - 1 do
    local ty = dy + y
    if ty >= 0 and ty < dst.height then
      for x = 0, rw - 1 do
        local tx = dx + x
        if tx >= 0 and tx < dst.width then
          local sc = src:getPixel(sx0 + x, sy0 + y)
          if pc.rgbaA(sc) > 0 then
            dst:drawPixel(tx, ty, alpha_blend(dst:getPixel(tx, ty), sc))
          end
        end
      end
    end
  end
end

local IMG_CACHE = {}
local function load_png(path)
  if IMG_CACHE[path] then return IMG_CACHE[path] end
  local spr = app.open(path)
  if not spr then error("Failed to open PNG: " .. path) end
  local img = Image(spr.width, spr.height, ColorMode.RGB)
  img:drawSprite(spr, 1, Point(0, 0))
  spr:close()
  IMG_CACHE[path] = img
  return img
end

local KIT_IMG = load_png(BLD_DIR .. "/building_kit.png")

local function load_actor_img(a)
  if a.kind == "4layer" then
    local pf = load_png(LAYERED_DIR .. "/" .. a.id .. "_porch_floor.png")
    local bd = load_png(LAYERED_DIR .. "/" .. a.id .. "_body.png")
    local fr = load_png(LAYERED_DIR .. "/" .. a.id .. "_front_railing.png")
    local rf = load_png(LAYERED_DIR .. "/" .. a.id .. "_roof.png")
    local comp = Image(bd.width, bd.height, ColorMode.RGB)
    blit_image(comp, pf, 0, 0)
    blit_image(comp, bd, 0, 0)
    blit_image(comp, fr, 0, 0)
    blit_image(comp, rf, 0, 0)
    return comp
  elseif a.kind == "2layer" then
    local bd = load_png(LAYERED_DIR .. "/" .. a.id .. "_body.png")
    local rf = load_png(LAYERED_DIR .. "/" .. a.id .. "_roof.png")
    local comp = Image(bd.width, bd.height, ColorMode.RGB)
    blit_image(comp, bd, 0, 0)
    if a.awning ~= nil then
      for i = 0, 2 do
        blit_region(comp, KIT_IMG, a.awning * 16, 128, 16, 16, 16 + i * 16, comp.height - 40)
      end
    end
    blit_image(comp, rf, 0, 0)
    return comp
  elseif a.kind == "academy" then
    return load_png(ACAD_DIR .. "/" .. a.id .. ".png")
  elseif a.kind == "nature_frame" then
    local sheet = load_png(NAT_DIR .. "/" .. a.file)
    local frames = a.frames or 8
    local fw = math.floor(sheet.width / frames)
    local fh = sheet.height
    local fi = a.frame or 0
    local frame_img = Image(fw, fh, ColorMode.RGB)
    blit_region(frame_img, sheet, fi * fw, 0, fw, fh, 0, 0)
    return frame_img
  elseif a.kind == "grid_frame" then
    local sheet = load_png(a.dir .. "/" .. a.file)
    local fw = math.floor(sheet.width / (a.cols or 1))
    local fh = math.floor(sheet.height / (a.rows or 1))
    local col = a.col or 0
    local row = a.row or 0
    local frame_img = Image(fw, fh, ColorMode.RGB)
    blit_region(frame_img, sheet, col * fw, row * fh, fw, fh, 0, 0)
    return frame_img
  elseif a.kind == "prop" then
    return load_png(PRP_DIR .. "/" .. a.file)
  elseif a.kind == "swamp" then
    return load_png(SWP_DIR .. "/" .. a.file)
  elseif a.kind == "multi" then
    local base = load_png(a.layers[1])
    local comp = Image(a.cw or base.width, a.ch or base.height, ColorMode.RGB)
    for i, path in ipairs(a.layers) do
      local li = load_png(path)
      local ox = (a.offsets and a.offsets[i] and a.offsets[i][1]) or 0
      local oy = (a.offsets and a.offsets[i] and a.offsets[i][2]) or 0
      blit_image(comp, li, ox, oy)
    end
    return comp
  else
    return load_png(BLD_DIR .. "/" .. a.file)
  end
end

-- Helper tile 1:1 exact pixel dari region sumber (0 resize, 0 blur)
local function tile_from_src(dst, src, sx0, sy0, sw, sh, dx0, dy0, dw, dh)
  for y = 0, dh - 1 do
    local ty = dy0 + y
    if ty >= 0 and ty < dst.height then
      local sy = sy0 + (y % sh)
      for x = 0, dw - 1 do
        local tx = dx0 + x
        if tx >= 0 and tx < dst.width then
          local sx = sx0 + (x % sw)
          dst:drawPixel(tx, ty, src:getPixel(sx, sy))
        end
      end
    end
  end
end

-- Procedural Sprout/Village pixel terrains (exact discrete Village palette)
local function fill_grass(img, x0, y0, w, h)
  local c1 = pc.rgba(107, 158, 75, 255)
  local c2 = pc.rgba(99, 148, 69, 255)
  local tuft = pc.rgba(86, 134, 58, 255)
  local hi = pc.rgba(124, 174, 88, 255)
  for ty = 0, h - 1, 16 do
    for tx = 0, w - 1, 16 do
      local ch = ((math.floor(tx / 16) + math.floor(ty / 16)) % 2 == 0)
      draw_rect(img, x0 + tx, y0 + ty, math.min(16, w - tx), math.min(16, h - ty), ch and c1 or c2)
      -- subtle crisp grass tufts on deterministic hash
      local hash = (tx * 37 + ty * 73) % 29
      if hash == 3 and tx + 6 < w and ty + 6 < h then
        img:drawPixel(x0 + tx + 4, y0 + ty + 5, tuft)
        img:drawPixel(x0 + tx + 5, y0 + ty + 4, tuft)
        img:drawPixel(x0 + tx + 6, y0 + ty + 5, hi)
      end
    end
  end
end

local function fill_paving(img, x0, y0, w, h, cool_tone)
  local base1 = cool_tone and pc.rgba(164, 174, 186, 255) or pc.rgba(160, 152, 138, 255)
  local base2 = cool_tone and pc.rgba(154, 164, 176, 255) or pc.rgba(152, 144, 130, 255)
  local grout = cool_tone and pc.rgba(114, 124, 138, 255) or pc.rgba(116, 108, 96, 255)
  local edge  = cool_tone and pc.rgba(182, 192, 204, 255) or pc.rgba(176, 168, 154, 255)
  for y = 0, h - 1 do
    local gy = y0 + y
    if gy >= 0 and gy < img.height then
      local row_idx = math.floor(y / 16)
      local shift = (row_idx % 2 == 1) and 8 or 0
      for x = 0, w - 1 do
        local gx = x0 + x
        if gx >= 0 and gx < img.width then
          local lx = (x + shift) % 16
          local ly = y % 16
          if ly == 0 or lx == 0 then
            img:drawPixel(gx, gy, grout)
          elseif ly == 1 and lx > 0 then
            img:drawPixel(gx, gy, edge)
          else
            local tile_alt = ((math.floor((x + shift) / 16) + row_idx) % 2 == 0)
            img:drawPixel(gx, gy, tile_alt and base1 or base2)
          end
        end
      end
    end
  end
end

local function fill_dirt_road(img, x0, y0, w, h, horizontal)
  local main = pc.rgba(202, 166, 114, 255)
  local speck_d = pc.rgba(176, 138, 88, 255)
  local speck_l = pc.rgba(220, 188, 138, 255)
  local rim = pc.rgba(142, 106, 64, 255)
  draw_rect(img, x0, y0, w, h, main)
  if horizontal then
    draw_rect(img, x0, y0, w, 3, rim)
    draw_rect(img, x0, y0 + h - 3, w, 3, rim)
  else
    draw_rect(img, x0, y0, 3, h, rim)
    draw_rect(img, x0 + w - 3, y0, 3, h, rim)
  end
  for y = 4, h - 5, 4 do
    for x = 4, w - 5, 6 do
      local hsh = (x * 19 + y * 43) % 17
      if hsh == 2 then
        draw_rect(img, x0 + x, y0 + y, 2, 1, speck_d)
      elseif hsh == 9 then
        draw_rect(img, x0 + x, y0 + y, 2, 1, speck_l)
      end
    end
  end
end

local function draw_banner(img, title, subtitle)
  local bg = pc.rgba(46, 31, 21, 255)
  local line = pc.rgba(196, 140, 62, 255)
  local gold = pc.rgba(248, 214, 128, 255)
  local light = pc.rgba(238, 230, 214, 255)
  draw_rect(img, 0, 0, img.width, 38, bg)
  draw_rect(img, 0, 36, img.width, 2, line)
  draw_text(img, title, 16, 7, gold, 1)
  draw_text(img, subtitle, 16, 21, light, 1)
end

local function render_panorama(cfg)
  local spr = Sprite(cfg.w, cfg.h, ColorMode.RGB)
  local img = spr.cels[1].image

  cfg.draw_ground(img)
  draw_banner(img, cfg.title, cfg.subtitle)

  -- Sort strictly by yFloor ascending for authentic top-down Y-sort!
  table.sort(cfg.actors, function(a, b)
    if a.yFloor == b.yFloor then return a.x < b.x end
    return a.yFloor < b.yFloor
  end)

  for _, a in ipairs(cfg.actors) do
    local aimg = load_actor_img(a)
    local top = a.yFloor - aimg.height
    blit_image(img, aimg, a.x, top)
  end

  local out_path = OUT_DIR .. "/" .. cfg.filename
  spr:saveCopyAs(out_path)
  spr:close()
  print("PANORAMA_OK " .. cfg.filename .. " " .. tostring(cfg.w) .. "x" .. tostring(cfg.h) .. " actors=" .. tostring(#cfg.actors))
end

-- ==================== 1. DESA LUMINA ====================
if RUN_123 then
render_panorama({
  filename = "panorama_1_desa_lumina.png",
  w = 1120,
  h = 650,
  title = "PANORAMA 1 (1:1) - DESA LUMINA & LADANG BARAT (7 BANGUNAN 4-LAYER)",
  subtitle = "PATOKAN VILLAGE (HOUSE_ARKA, HOUSE_COTTAGE) + BATCH 1 (GARDEN_SHED) + BATCH 3A (VILLAGE_MILL, HOUSE_A/B/C)",
  draw_ground = function(img)
    fill_grass(img, 0, 38, 1120, 612)
    fill_dirt_road(img, 0, 356, 1120, 52, true)
    fill_dirt_road(img, 466, 404, 52, 246, false)
  end,
  actors = {
    { id = "village_mill", kind = "4layer", x = 34, yFloor = 350 },
    { id = "house_arka", kind = "4layer", x = 264, yFloor = 354 },
    { id = "house_cottage", kind = "4layer", x = 598, yFloor = 352 },
    { id = "garden_shed", kind = "4layer", x = 842, yFloor = 350 },
    { id = "house_a", kind = "4layer", x = 84, yFloor = 626 },
    { id = "house_b", kind = "4layer", x = 558, yFloor = 626 },
    { id = "house_c", kind = "4layer", x = 804, yFloor = 626 },
  }
})

-- ==================== 2. GERBANG SELATAN & GARNISUN ====================
render_panorama({
  filename = "panorama_2_gerbang_benteng.png",
  w = 1152,
  h = 664,
  title = "PANORAMA 2 (1:1) - GERBANG SELATAN & ALUN-ALUN GARNISUN KOTA LUMINA",
  subtitle = "BATCH 5 BENTENG KOTA (TOWER + WALL_H MENYATU 0-PX KE GATEHOUSE) + BATCH 1 (GAR_HALL, GAR_BARRACKS) + BATCH 4B-2 (CAMP_TENT, FOUNTAIN)",
  draw_ground = function(img)
    fill_grass(img, 0, 38, 1152, 232)
    fill_paving(img, 0, 270, 1152, 394, false)
    -- Central avenue darker curb flanking gatehouse passage
    draw_rect(img, 512, 294, 4, 370, pc.rgba(104, 96, 84, 255))
    draw_rect(img, 636, 294, 4, 370, pc.rgba(104, 96, 84, 255))
  end,
  actors = {
    -- Fortification wall line (exact symmetrical 0px interlocking masonry behind towers & gatehouse!)
    { id = "sp_b_citywall_h", kind = "single", file = "sp_b_citywall_h.png", x = 236, yFloor = 304 },
    { id = "sp_b_citywall_h", kind = "single", file = "sp_b_citywall_h.png", x = 348, yFloor = 304 },
    { id = "sp_b_citywall_h", kind = "single", file = "sp_b_citywall_h.png", x = 692, yFloor = 304 },
    { id = "sp_b_citywall_h", kind = "single", file = "sp_b_citywall_h.png", x = 804, yFloor = 304 },
    { id = "sp_b_citywall_tower", kind = "single", file = "sp_b_citywall_tower.png", x = 144, yFloor = 314 },
    { id = "gatehouse", kind = "4layer", x = 444, yFloor = 316 },
    { id = "sp_b_citywall_tower", kind = "single", file = "sp_b_citywall_tower.png", x = 900, yFloor = 314 },
    -- Garrison courtyard
    { id = "fountain", kind = "single", file = "fountain.png", x = 534, yFloor = 524 },
    { id = "gar_hall", kind = "4layer", x = 86, yFloor = 636 },
    { id = "camp_tent", kind = "4layer", x = 386, yFloor = 626 },
    { id = "gar_barracks", kind = "4layer", x = 688, yFloor = 626 },
    { id = "camp_tent", kind = "4layer", x = 944, yFloor = 626 },
  }
})

-- ==================== 3. KORIDOR PASAR & PERMUKIMAN ====================
render_panorama({
  filename = "panorama_3_koridor_pasar.png",
  w = 1260,
  h = 640,
  title = "PANORAMA 3 (1:1) - KORIDOR PASAR & PERMUKIMAN KOTA LUMINA",
  subtitle = "BATCH 3B (INN, BAKERY, APOTHECARY, WIDE, CORNER_L) + BATCH 4B-1 (CITY_ROW_1..5 + KANOPI BUILDING_KIT) + BATCH 4B-2 (PERGOLA, ACAD_FTN)",
  draw_ground = function(img)
    fill_paving(img, 0, 38, 1260, 602, false)
    -- Main cobblestone boulevard band
    fill_paving(img, 0, 352, 1260, 72, true)
    draw_rect(img, 0, 350, 1260, 3, pc.rgba(96, 88, 78, 255))
    draw_rect(img, 0, 424, 1260, 3, pc.rgba(96, 88, 78, 255))
    -- Small lush lawn under pergola pocket square
    fill_grass(img, 760, 444, 452, 164)
    draw_rect(img, 758, 442, 456, 3, pc.rgba(108, 100, 88, 255))
    draw_rect(img, 758, 608, 456, 3, pc.rgba(108, 100, 88, 255))
    draw_rect(img, 758, 442, 3, 169, pc.rgba(108, 100, 88, 255))
    draw_rect(img, 1211, 442, 3, 169, pc.rgba(108, 100, 88, 255))
  end,
  actors = {
    -- Upper commercial row
    { id = "city_service_inn", kind = "4layer", x = 22, yFloor = 342 },
    { id = "city_service_bakery", kind = "4layer", x = 274, yFloor = 338 },
    { id = "city_service_apothecary", kind = "4layer", x = 516, yFloor = 338 },
    { id = "wide_townhouse", kind = "4layer", x = 758, yFloor = 338 },
    { id = "corner_l_house", kind = "4layer", x = 1004, yFloor = 340 },
    -- Lower street: 5 ModularHouse city_row_1..5 with authentic building_kit.png awnings + pocket square
    { id = "city_row_1", kind = "2layer", x = 48, yFloor = 594, awning = 0 },
    { id = "city_row_2", kind = "2layer", x = 140, yFloor = 594 },
    { id = "city_row_3", kind = "2layer", x = 232, yFloor = 594, awning = 1 },
    { id = "city_row_4", kind = "2layer", x = 324, yFloor = 594, awning = 2 },
    { id = "city_row_5", kind = "2layer", x = 416, yFloor = 594 },
    { id = "city_basic_shop", kind = "4layer", x = 524, yFloor = 604 },
    { id = "sp_b_acad_fountain", kind = "single", file = "sp_b_acad_fountain.png", x = 954, yFloor = 574 },
    { id = "yard_pergola", kind = "2layer", x = 796, yFloor = 590 },
    { id = "yard_pergola", kind = "2layer", x = 1054, yFloor = 590 },
  }
})
end -- RUN_123

if RUN_45 then
-- ==================== 4. KAMPUS AKADEMI CAHAYA (ALL 9 BLD_* + BATCH 6B + BATCH 8B GROUND) ====================
render_panorama({
  filename = "panorama_4_akademi_cahaya.png",
  w = 1220,
  h = 708,
  title = "PANORAMA 4 (1:1) - KAMPUS AKADEMI CAHAYA (9 GEDUNG BATCH 2 V2 + BATCH 6B + GROUND BATCH 8B)",
  subtitle = "LATAR GND_KAKADEMI_CUSTOM (28W) + TERRACE_FRONT (9W) + SP_B_ACAD_LAMP (7W) + BLD_LIBRARY/MAIN/CANTEEN/CLINIC/FORGE/HOUSE/LAB/GREENHOUSE",
  draw_ground = function(img)
    local acad_gnd = load_png(GND_DIR .. "/gnd_kakademi_custom.png")
    -- 1) Rumput hangat Akademi 1:1 langsung dari gnd_kakademi_custom.png (area rumput utara bersih x=80..272, y=50..86)
    tile_from_src(img, acad_gnd, 80, 50, 192, 36, 0, 38, 1220, 670)
    -- 2) Plaza batu kapur horizontal utama 1:1 langsung dari tengah plaza bersih gnd_kakademi_custom.png (x=640..736, y=448..512, 0 rumput)
    tile_from_src(img, acad_gnd, 640, 448, 96, 64, 0, 364, 1220, 76)
    -- 3) Koridor vertikal batu kapur dari bukaan terrace_front ke selatan (x=436..532, lebar 96 px sejajar tangga!)
    tile_from_src(img, acad_gnd, 640, 448, 96, 64, 436, 440, 96, 268)
    -- 4) Kerb batu kapur hangat (palet Batch 8B gnd_kakademi_custom: #efe9db, #b3a896, #6d6356)
    local curb_hi = pc.rgba(239, 233, 219, 255)
    local curb_md = pc.rgba(179, 168, 150, 255)
    local curb_dk = pc.rgba(109, 99, 86, 255)
    local shd_ter = pc.rgba(62, 57, 52, 255)
    -- Kerb atas promenade
    draw_rect(img, 0, 361, 1220, 1, curb_dk)
    draw_rect(img, 0, 362, 1220, 2, curb_hi)
    draw_rect(img, 0, 364, 1220, 1, curb_md)
    -- Kerb bawah promenade (kiri & kanan dari bukaan tangga x=436..532)
    draw_rect(img, 0, 440, 436, 2, curb_hi)
    draw_rect(img, 0, 442, 436, 2, curb_dk)
    draw_rect(img, 532, 440, 688, 2, curb_hi)
    draw_rect(img, 532, 442, 688, 2, curb_dk)
    -- Kerb vertikal koridor selatan
    draw_rect(img, 433, 440, 2, 268, curb_hi)
    draw_rect(img, 435, 440, 1, 268, curb_dk)
    draw_rect(img, 532, 440, 1, 268, curb_dk)
    draw_rect(img, 533, 440, 2, 268, curb_hi)
    -- Bayangan lembut tepat di bawah dinding terrace_front kiri & kanan bukaan
    draw_rect(img, 311, 456, 116, 4, shd_ter)
    draw_rect(img, 541, 456, 116, 4, shd_ter)
  end,
  actors = {
    -- Baris atas (4 gedung utama Akademi duduk di atas promenade batu kapur hangat)
    { id = "bld_library", kind = "academy", x = 36,  yFloor = 374 },
    { id = "bld_main",    kind = "academy", x = 232, yFloor = 376 },
    { id = "bld_canteen", kind = "academy", x = 588, yFloor = 376 },
    { id = "bld_clinic",  kind = "academy", x = 898, yFloor = 374 },
    -- Dinding teras batu kapur Akademi (terrace_front.png 346x52, pusat x=484 sejajar koridor vertikal!)
    { id = "terrace_front", kind = "academy", x = 311, yFloor = 456 },
    -- Lampu jalan Akademi (sp_b_acad_lamp.png 13x65) mengapit promenade & bukaan teras
    { id = "sp_b_acad_lamp", kind = "single", file = "sp_b_acad_lamp.png", x = 204,  yFloor = 382 },
    { id = "sp_b_acad_lamp", kind = "single", file = "sp_b_acad_lamp.png", x = 558,  yFloor = 382 },
    { id = "sp_b_acad_lamp", kind = "single", file = "sp_b_acad_lamp.png", x = 874,  yFloor = 382 },
    { id = "sp_b_acad_lamp", kind = "single", file = "sp_b_acad_lamp.png", x = 1184, yFloor = 382 },
    { id = "sp_b_acad_lamp", kind = "single", file = "sp_b_acad_lamp.png", x = 420,  yFloor = 458 },
    { id = "sp_b_acad_lamp", kind = "single", file = "sp_b_acad_lamp.png", x = 535,  yFloor = 458 },
    -- Baris bawah (5 gedung riset, tempa, asrama, rumah kaca — jelas di bawah teras, 0 tabrakan)
    { id = "bld_forge",      kind = "academy", x = 32,  yFloor = 678 },
    { id = "bld_house",      kind = "academy", x = 224, yFloor = 682 },
    { id = "bld_lab",        kind = "academy", x = 548, yFloor = 684 },
    { id = "bld_greenhouse", kind = "academy", x = 796, yFloor = 680 },
    { id = "bld_lab_glass",  kind = "academy", x = 1000, yFloor = 680 },
  }
})

-- ==================== 5. SUNGAI SENJA & RAWA SENJA (+ POHON RAWA BATCH 8A 19W) ====================
render_panorama({
  filename = "panorama_5_sungai_dan_rawa.png",
  w = 1140,
  h = 620,
  title = "PANORAMA 5 (1:1) - JALUR SUNGAI SENJA & RAWA SENJA (BATCH 3A + 4B-2 + 5B + POHON RAWA 8A)",
  subtitle = "VILLAGE_MILL, WATERMILL, SP_B_STAR_POND, SWAMP_HERMIT_HUT + 5 VARIAN POHON RAWA BATCH 8A (19W) & TREE_TALL VILLAGE (18W)",
  draw_ground = function(img)
    -- Left sunlit riverbank meadow (x=0..632)
    fill_grass(img, 0, 38, 632, 582)
    -- Right mossy deeper Swamp turf (x=744..1140)
    local sw1, sw2 = pc.rgba(82, 122, 72, 255), pc.rgba(74, 112, 65, 255)
    for ty = 38, 619, 16 do
      for tx = 744, 1139, 16 do
        local ch = ((math.floor(tx / 16) + math.floor(ty / 16)) % 2 == 0)
        draw_rect(img, tx, ty, math.min(16, 1140 - tx), math.min(16, 620 - ty), ch and sw1 or sw2)
      end
    end
    -- Flowing Sungai Senja river channel (x=624..752) dividing meadow & swamp!
    local bank_d = pc.rgba(116, 92, 64, 255)
    local bank_l = pc.rgba(154, 126, 88, 255)
    local wat_d  = pc.rgba(56, 112, 160, 255)
    local wat_m  = pc.rgba(82, 148, 198, 255)
    local wat_l  = pc.rgba(126, 194, 232, 255)
    local foam   = pc.rgba(224, 242, 250, 255)
    draw_rect(img, 624, 38, 8, 582, bank_l)
    draw_rect(img, 624, 38, 3, 582, bank_d)
    draw_rect(img, 744, 38, 8, 582, bank_l)
    draw_rect(img, 749, 38, 3, 582, bank_d)
    draw_rect(img, 632, 38, 112, 582, wat_m)
    draw_rect(img, 632, 38, 14, 582, wat_d)
    draw_rect(img, 730, 38, 14, 582, wat_d)
    for ry = 54, 606, 26 do
      local rx = 650 + ((ry * 13) % 44)
      draw_rect(img, rx, ry, 28, 2, wat_l)
      if (ry % 52) == 2 then draw_rect(img, rx + 6, ry + 4, 14, 2, foam) end
    end
    -- Dirt road on left bank leading to mill & watermill + wooden footbridge over Sungai Senja!
    fill_dirt_road(img, 0, 376, 628, 48, true)
    -- Horizontal wooden plank bridge across Sungai Senja (x=624..752, y=376..424)
    local out = pc.rgba(54, 5, 1, 255)
    local wd_m = pc.rgba(154, 96, 52, 255)
    local wd_l = pc.rgba(189, 130, 74, 255)
    local wd_d = pc.rgba(104, 60, 34, 255)
    draw_rect(img, 624, 374, 128, 52, out)
    for bx = 626, 748, 8 do
      draw_rect(img, bx, 380, 7, 40, wd_l)
      draw_rect(img, bx, 380, 2, 40, wd_m)
      draw_rect(img, bx + 6, 380, 1, 40, wd_d)
    end
    draw_rect(img, 624, 375, 128, 5, wd_d); draw_rect(img, 624, 376, 128, 2, wd_m)
    draw_rect(img, 624, 420, 128, 5, wd_d); draw_rect(img, 624, 421, 128, 2, wd_m)
    -- Swamp boardwalk path from bridge turning north right into Swamp Hermit Hut stairs (0 overlap with house_c!)
    fill_dirt_road(img, 752, 378, 224, 44, true)
    fill_dirt_road(img, 926, 344, 50, 40, false)
    -- Shallow misty swamp water pool beneath Swamp Hermit Hut stilts (x=820..1084, y=282..354)
    local sw_wat = pc.rgba(62, 104, 108, 255)
    local sw_hi  = pc.rgba(96, 144, 142, 255)
    draw_rect(img, 818, 286, 266, 68, pc.rgba(52, 78, 56, 255))
    draw_rect(img, 822, 290, 258, 60, sw_wat)
    draw_rect(img, 846, 306, 48, 2, sw_hi)
    draw_rect(img, 966, 326, 56, 2, sw_hi)
    -- Cozy stone terrace around Star Pond on lower-left riverside (x=180..412, y=462..588)
    fill_paving(img, 180, 462, 232, 126, false)
    draw_rect(img, 178, 460, 236, 3, pc.rgba(96, 88, 78, 255))
    draw_rect(img, 178, 588, 236, 3, pc.rgba(96, 88, 78, 255))
    draw_rect(img, 178, 460, 3, 131, pc.rgba(96, 88, 78, 255))
    draw_rect(img, 411, 460, 3, 131, pc.rgba(96, 88, 78, 255))
  end,
  actors = {
    -- Pohon Village patokan di tepi ladang barat (dekat village_mill)
    { id = "tree_tall_1", kind = "nature_frame", file = "tree_tall_sheet.png", x = 248, yFloor = 216 },
    { id = "tree_tall_2", kind = "nature_frame", file = "tree_tall_sheet.png", x = 44,  yFloor = 562 },
    -- Pohon Rawa Batch 8A (19 warna) di tepi sungai dekat watermill & mengelilingi Rawa Senja!
    { id = "swamp_t_w1", kind = "nature_frame", file = "tree_tall_swamp_young_sheet.png", x = 358, yFloor = 338 },
    { id = "swamp_t_w2", kind = "nature_frame", file = "tree_tall_swamp_v3_sheet.png",    x = 516, yFloor = 574 },
    { id = "swamp_t_e1", kind = "nature_frame", file = "tree_tall_swamp_sheet.png",       x = 768, yFloor = 230 },
    { id = "swamp_t_e2", kind = "nature_frame", file = "tree_tall_swamp_v2_sheet.png",    x = 1054, yFloor = 244 },
    { id = "swamp_t_e3", kind = "nature_frame", file = "tree_tall_swamp_young_sheet.png", x = 762, yFloor = 362 },
    { id = "swamp_t_e4", kind = "nature_frame", file = "tree_tall_swamp_v4_sheet.png",    x = 1072, yFloor = 454 },
    { id = "swamp_t_e5", kind = "nature_frame", file = "tree_tall_swamp_v2_sheet.png",    x = 764, yFloor = 576 },
    { id = "swamp_t_e6", kind = "nature_frame", file = "tree_tall_swamp_young_sheet.png", x = 1084, yFloor = 602 },
    -- Bangunan utama (Y-sorted bersih dengan seluruh pohon)
    { id = "village_mill", kind = "4layer", x = 36, yFloor = 364 },
    { id = "watermill", kind = "4layer", x = 434, yFloor = 364 },
    { id = "swamp_hermit_hut", kind = "4layer", x = 850, yFloor = 352 },
    { id = "sp_b_star_pond", kind = "single", file = "sp_b_star_pond.png", x = 234, yFloor = 568 },
    { id = "house_c", kind = "4layer", x = 854, yFloor = 612 },
  }
})
end -- RUN_45

-- ==================== 6. IBU KOTA, POS KAFILAH & PEDESAAN (LATAR BATCH 8C) ====================
if RUN_6 then
render_panorama({
  filename = "panorama_6_ibu_kota_dan_pedesaan.png",
  w = 1280,
  h = 720,
  title = "PANORAMA 6 (1:1) - IBU KOTA, POS KAFILAH & PEDESAAN (BATCH 3A + 4A/4B + LATAR BATCH 8C)",
  subtitle = "LATAR GND_WILD_SPROUT (8W) & GND_CITY_COBBLE (9W) + TOWNHOUSE, SHOP, STABLE, CARPENTER, WAREHOUSE, FOUNTAIN, PERGOLA, TENT, HOUSE_A/B",
  draw_ground = function(img)
    local wild_gnd   = load_png(GND_DIR .. "/gnd_wild_sprout.png")
    local cobble_gnd = load_png(GND_DIR .. "/gnd_city_cobble.png")
    -- 1) Seluruh kanvas dasar memakai rumput hangat Village Batch 8C (gnd_wild_sprout.png, 8 warna)
    tile_from_src(img, wild_gnd, 0, 0, wild_gnd.width, wild_gnd.height, 0, 38, 1280, 682)
    -- 2) Zona kota & alun-alun Pos Kafilah di sisi barat (x=0..892, y=38..446) + alun-alun tengah (x=238..624, y=446..564) memakai gnd_city_cobble.png (9 warna)
    tile_from_src(img, cobble_gnd, 0, 0, 64, 64, 0, 38, 892, 408)
    tile_from_src(img, cobble_gnd, 0, 0, 64, 64, 240, 446, 384, 120)
    -- 3) Pelataran cobble gudang kota di kiri bawah (x=18..236, y=566..706)
    tile_from_src(img, cobble_gnd, 0, 0, 64, 64, 18, 446, 222, 260)
    -- 4) Kerb batu hangat membatasi zona kota cobble & rumput pedesaan
    local curb_hi = pc.rgba(196, 188, 174, 255)
    local curb_dk = pc.rgba(97, 89, 80, 255)
    draw_rect(img, 890, 38, 2, 326, curb_hi)
    draw_rect(img, 892, 38, 2, 326, curb_dk)
    draw_rect(img, 890, 422, 2, 26, curb_hi)
    draw_rect(img, 892, 422, 2, 26, curb_dk)
    draw_rect(img, 624, 444, 268, 2, curb_hi)
    draw_rect(img, 624, 446, 268, 2, curb_dk)
    draw_rect(img, 240, 564, 386, 2, curb_hi)
    draw_rect(img, 240, 566, 386, 2, curb_dk)
    draw_rect(img, 624, 446, 2, 122, curb_dk)
    draw_rect(img, 622, 446, 2, 120, curb_hi)
    -- 5) Jalan tanah pedesaan menyambung dari tepi boulevard cobble ke timur (x=892..1280, y=366..420)
    fill_dirt_road(img, 892, 366, 388, 54, true)
    -- 6) Cabang jalan tanah pendek ke tenda pos kafilah & house_b
    fill_dirt_road(img, 1002, 420, 48, 84, false)
  end,
  actors = {
    -- Baris atas kota (4 bangunan Batch 4A/4B) + sisi pedesaan (house_a)
    { id = "city_basic_townhouse",   kind = "4layer", x = 22,  yFloor = 346 },
    { id = "city_basic_shop",        kind = "4layer", x = 236, yFloor = 346 },
    { id = "city_basic_stable",      kind = "4layer", x = 456, yFloor = 346 },
    { id = "city_service_carpenter", kind = "4layer", x = 674, yFloor = 346 },
    { id = "house_a",                kind = "4layer", x = 928, yFloor = 348 },
    -- Tengah: Alun-alun Fountain + Pergola + Pos Kafilah (Camp Tent)
    { id = "yard_pergola",           kind = "2layer", x = 262, yFloor = 548 },
    { id = "fountain",               kind = "single", file = "fountain.png", x = 404, yFloor = 524 },
    { id = "camp_tent",              kind = "4layer", x = 512, yFloor = 544 },
    -- Baris bawah: Gudang Kota + Pos Kafilah Kedua + Rumah Pedesaan B
    { id = "city_basic_warehouse",   kind = "4layer", x = 32,  yFloor = 692 },
    { id = "camp_tent",              kind = "4layer", x = 648, yFloor = 668 },
    { id = "house_b",                kind = "4layer", x = 936, yFloor = 692 },
    -- Pohon patokan Village (tree_tall_sheet.png 18w) membingkai taman & pedesaan
    { id = "tree_v1", kind = "nature_frame", file = "tree_tall_sheet.png", x = 1152, yFloor = 248 },
    { id = "tree_v2", kind = "nature_frame", file = "tree_tall_sheet.png", x = 1184, yFloor = 354 },
    { id = "tree_v3", kind = "nature_frame", file = "tree_tall_sheet.png", x = 296,  yFloor = 694 },
    { id = "tree_v4", kind = "nature_frame", file = "tree_tall_sheet.png", x = 804,  yFloor = 664 },
    { id = "tree_v5", kind = "nature_frame", file = "tree_tall_sheet.png", x = 1168, yFloor = 674 },
  }
})
end -- RUN_6

-- ==================== 7. DESA PESISIR TELUK KARANG & KIOS PASAR DESA ====================
if RUN_7 then
render_panorama({
  filename = "panorama_7_desa_pesisir_dan_pasar.png",
  w = 1280,
  h = 720,
  title = "PANORAMA 7 (1:1) - DESA PESISIR TELUK KARANG & KIOS PASAR DESA (SUB-KIT 42B + BATCH 8C)",
  subtitle = "RUMAH_PESISIR, PESISIR_B, FISHING_DOCK (1:1 UTUH), 6 KIOS VILLAGE_MARKET, BOAT_TRADE, TREE_COCONUT, & IKAN TELUK",
  draw_ground = function(img)
    local wild_gnd = load_png(GND_DIR .. "/gnd_wild_sprout.png")
    local sand_gnd = load_png(GND_DIR .. "/gnd_sand_sprout.png")
    local pav_gnd  = load_png(GND_DIR .. "/village_paving.png")
    -- 1) Rumput hangat daratan pesisir kiri (x=0..560, y=38..720) dari gnd_wild_sprout (8w)
    tile_from_src(img, wild_gnd, 0, 0, wild_gnd.width, wild_gnd.height, 0, 38, 560, 682)
    -- 2) Pantai berpasir hangat melandai dari barat ke Teluk Karang (gnd_sand_sprout 4w)
    tile_from_src(img, sand_gnd, 0, 0, 64, 64, 430, 38, 220, 682)
    -- Lengkungan pantai alami di belakang rumah_pesisir & sepanjang dermaga
    local sand_rim = pc.rgba(210, 182, 134, 255)
    local wat_shal = pc.rgba(120, 190, 206, 255)
    local wat_mid  = pc.rgba(80, 148, 184, 255)
    local wat_deep = pc.rgba(58, 118, 158, 255)
    local foam     = pc.rgba(226, 244, 248, 255)
    -- Garis pantai bergelombang alami (pantai x ~ 640 di utara -> x ~ 510 di tengah/selatan)
    for y = 38, 719 do
      local coast_x
      if y < 290 then
        coast_x = 648 + math.floor(math.sin(y * 0.03) * 10)
      elseif y < 400 then
        local t = (y - 290) / 110.0
        coast_x = math.floor(648 - t * 136 + math.sin(y * 0.04) * 8)
      else
        coast_x = 512 + math.floor(math.sin(y * 0.025) * 10)
      end
      -- Transisi tepi rumput -> pasir lembut di kiri pantai
      local grass_end = coast_x - 74 + math.floor(math.cos(y * 0.04) * 6)
      for x = math.max(0, grass_end), math.min(1279, coast_x - 1) do
        local sx = x % 64
        local sy = y % 64
        img:drawPixel(x, y, sand_gnd:getPixel(sx, sy))
      end
      -- Bibir pantai basah & busa ombak
      draw_rect(img, coast_x, y, 5, 1, sand_rim)
      draw_rect(img, coast_x + 5, y, 3, 1, foam)
      draw_rect(img, coast_x + 8, y, 22, 1, wat_shal)
      draw_rect(img, coast_x + 30, y, 86, 1, wat_mid)
      draw_rect(img, coast_x + 116, y, 1280 - (coast_x + 116), 1, wat_deep)
    end
    -- Riak air halus & kilau ombak di Teluk Karang
    for ry = 60, 700, 26 do
      for rx = 680, 1240, 88 do
        local ox = rx + ((ry * 17) % 36)
        if ox < 1250 then
          draw_rect(img, ox, ry, 24, 2, wat_shal)
          if ((rx + ry) % 3) == 0 then draw_rect(img, ox + 4, ry + 3, 12, 1, foam) end
        end
      end
    end
    -- 3) Jalan pasir/tanah alun-alun pasar berbelok rapi langsung menyambung ke tangga kiri dermaga!
    fill_dirt_road(img, 0, 342, 494, 48, true)
    fill_dirt_road(img, 456, 386, 48, 108, false)
    -- Batu pijakan ringan di plaza pasar desa (village_paving.png transparan di atas rumput)
    for py = 408, 690, 128 do
      for px = 16, 392, 128 do
        blit_image(img, pav_gnd, px, py)
      end
    end
  end,
  actors = {
    -- Rumah panggung pesisir (baris atas kiri, 0 overlap dengan pondok fishing_dock!)
    { id = "rumah_pesisir", kind = "single", file = "rumah_pesisir/rumah_pesisir.png", x = -2,  yFloor = 322 },
    { id = "pesisir_b",     kind = "single", file = "pesisir_b/pesisir_b.png",         x = 290, yFloor = 322 },
    -- Pohon kelapa pantai (tree_coconut_sheet.png 704x124 = 8 frame @ 88px)
    { id = "coco_1", kind = "nature_frame", file = "tree_coconut_sheet.png", x = 574, yFloor = 172, frames = 8, frame = 0 },
    { id = "coco_2", kind = "nature_frame", file = "tree_coconut_sheet.png", x = 382, yFloor = 532, frames = 8, frame = 2 },
    { id = "coco_3", kind = "nature_frame", file = "tree_coconut_sheet.png", x = 382, yFloor = 696, frames = 8, frame = 4 },
    -- 6 Kios Pasar Desa (village_market/ 112x112, 2 baris x 3 kolom lengkap!)
    { id = "mk_fruit",   kind = "single", file = "village_market/fruit.png",      x = 18,  yFloor = 528 },
    { id = "mk_veg",     kind = "single", file = "village_market/vegetables.png", x = 140, yFloor = 528 },
    { id = "mk_bakery",  kind = "single", file = "village_market/bakery.png",     x = 262, yFloor = 528 },
    { id = "mk_dairy",   kind = "single", file = "village_market/dairy.png",      x = 18,  yFloor = 694 },
    { id = "mk_flowers", kind = "single", file = "village_market/flowers.png",    x = 140, yFloor = 694 },
    { id = "mk_spices",  kind = "single", file = "village_market/spices.png",     x = 262, yFloor = 694 },
    -- Prop pantai nelayan (rak jemur ikan & perangkap ikan) di hamparan pasir lapang 0 overlap!
    { id = "dry_rack",  kind = "prop", file = "river_drying_rack.png",  x = 608, yFloor = 224 },
    { id = "fish_trap", kind = "prop", file = "river_fish_trap.png",    x = 468, yFloor = 654 },
    -- Ikan Teluk (animals/ikan_pasir & ikan_perak, 48x96 = 3x4 frame) di perairan utara
    { id = "fish_1", kind = "grid_frame", dir = ANI_DIR, file = "ikan_perak.png", cols = 3, rows = 4, col = 0, row = 2, x = 768,  yFloor = 136 },
    { id = "fish_2", kind = "grid_frame", dir = ANI_DIR, file = "ikan_pasir.png", cols = 3, rows = 4, col = 1, row = 1, x = 964,  yFloor = 112 },
    -- Perahu Dagang (transport/boat_trade_sheet.png 256x192 = 4x3 @ 64x64) berlayar di Teluk Karang
    { id = "boat_1", kind = "grid_frame", dir = TRP_DIR, file = "boat_trade_sheet.png", cols = 4, rows = 3, col = 2, row = 2, x = 830,  yFloor = 164 },
    { id = "boat_2", kind = "grid_frame", dir = TRP_DIR, file = "boat_trade_sheet.png", cols = 4, rows = 3, col = 0, row = 2, x = 1072, yFloor = 152 },
    { id = "boat_3", kind = "grid_frame", dir = TRP_DIR, file = "boat_trade_sheet.png", cols = 4, rows = 3, col = 3, row = 2, x = 1128, yFloor = 468 },
    -- Dermaga Nelayan Lengkap 1:1 (fishing_dock/fishing_dock.png 832x544, utuh 100%!)
    { id = "fishing_dock", kind = "single", file = "fishing_dock/fishing_dock.png", x = 474, yFloor = 718 },
  }
})
end -- RUN_7

-- ==================== 8. KUIL DANAU CERMIN, ALUN-ALUN MONUMEN PENDIRI & RERUNTUHAN AUREL ====================
if RUN_8 then
render_panorama({
  filename = "panorama_8_kuil_dan_monumen_lumina.png",
  w = 1280,
  h = 720,
  title = "PANORAMA 8 (1:1) - KUIL DANAU CERMIN, MONUMEN PENDIRI & RERUNTUHAN KUNO AUREL (50 DEG FINAL)",
  subtitle = "FOUNDER STATUE, CITY FOUNTAIN, LAKE SHRINE, MAUSOLEUM, SWAMP RUIN ARCH, DRAGON STATUE, ALTAR LUMINA & KRISTAL SEGEL",
  draw_ground = function(img)
    local wild_gnd   = load_png(GND_DIR .. "/gnd_wild_sprout.png")
    local cobble_gnd = load_png(GND_DIR .. "/gnd_city_cobble.png")
    local pav_gnd    = load_png(GND_DIR .. "/village_paving.png")

    -- 1) Dasar seluruh kanvas: rumput hangat Village Batch 8C (gnd_wild_sprout 8w)
    tile_from_src(img, wild_gnd, 0, 0, wild_gnd.width, wild_gnd.height, 0, 38, 1280, 682)

    -- 2) Zona Kiri (x=0..428, y=38..490): Perairan tenang Danau Cermin mengelilingi Pulau Kuil
    local wat_deep = pc.rgba(56, 114, 154, 255)
    local wat_mid  = pc.rgba(78, 146, 184, 255)
    local wat_shal = pc.rgba(122, 192, 210, 255)
    local wat_hi   = pc.rgba(218, 242, 248, 255)
    local bank_dk  = pc.rgba(98, 88, 66, 255)
    local bank_md  = pc.rgba(154, 136, 98, 255)

    -- Cekungan Danau Cermin di kiri atas-tengah (elips organik di x=18..412, y=62..474)
    local lcx, lcy = 208, 272
    local lrx, lry = 204, 198
    -- Pulau Kuil di tengah danau (elips organik di x=84..326, y=132..404)
    local icx, icy = 204, 270
    local irx, iry = 122, 134

    for y = 58, 488 do
      for x = 0, 424 do
        local w_ang = math.sin(y * 0.045) * 0.04 + math.cos(x * 0.04) * 0.04
        local dl = ((x - lcx) / lrx) ^ 2 + ((y - lcy) / lry) ^ 2 + w_ang
        local di = ((x - icx) / irx) ^ 2 + ((y - icy) / iry) ^ 2 - w_ang * 0.6
        if dl <= 1.0 and di >= 1.0 then
          if dl > 0.94 or di < 1.08 then
            img:drawPixel(x, y, bank_dk)
          elseif dl > 0.89 or di < 1.15 then
            img:drawPixel(x, y, wat_shal)
          elseif dl > 0.72 or di < 1.32 then
            img:drawPixel(x, y, wat_mid)
          else
            img:drawPixel(x, y, wat_deep)
          end
        elseif (dl > 1.0 and dl <= 1.04) or (di < 1.0 and di >= 0.95) then
          img:drawPixel(x, y, bank_md)
        end
      end
    end

    -- Pantulan cermin lembut pada permukaan Danau Cermin
    for ry = 94, 444, 22 do
      for rx = 28, 384, 58 do
        local ox = rx + ((ry * 13) % 24)
        local dl = ((ox - lcx) / lrx) ^ 2 + ((ry - lcy) / lry) ^ 2
        local di = ((ox - icx) / irx) ^ 2 + ((ry - icy) / iry) ^ 2
        if dl < 0.82 and di > 1.24 then
          draw_rect(img, ox, ry, 18, 2, wat_shal)
          if ((rx + ry) % 4) == 0 then draw_rect(img, ox + 3, ry + 2, 10, 1, wat_hi) end
        end
      end
    end

    -- Pelataran batu kecil di pusat Pulau Kuil (bawah Kuil & Altar Lumina)
    tile_from_src(img, cobble_gnd, 0, 0, 64, 64, 138, 236, 132, 118)
    local curb_hi = pc.rgba(196, 188, 174, 255)
    local curb_dk = pc.rgba(97, 89, 80, 255)
    draw_rect(img, 138, 234, 132, 2, curb_hi)
    draw_rect(img, 138, 354, 132, 2, curb_dk)
    draw_rect(img, 136, 234, 2, 122, curb_hi)
    draw_rect(img, 270, 234, 2, 74, curb_dk)
    draw_rect(img, 270, 352, 2, 4, curb_dk)

    -- Jembatan batu menyambung UTUH dari tepi timur pelataran Pulau Kuil (x=270) langsung ke Alun-Alun Tengah (x=428)!
    tile_from_src(img, cobble_gnd, 0, 0, 64, 64, 270, 308, 160, 44)
    draw_rect(img, 270, 306, 160, 2, curb_hi)
    draw_rect(img, 270, 304, 160, 2, curb_dk)
    draw_rect(img, 270, 352, 160, 2, curb_hi)
    draw_rect(img, 270, 354, 160, 2, curb_dk)

    -- 3) Zona Tengah (x=428..856, y=38..720): Alun-Alun Monumen Pendiri & Air Mancur Kota (gnd_city_cobble 9w)
    tile_from_src(img, cobble_gnd, 0, 0, 64, 64, 428, 38, 428, 682)
    -- Kerb batu pembatas barat & timur Alun-Alun (terbuka mulus di celah jembatan barat y=308..352 & jalan timur y=346..394)
    draw_rect(img, 426, 38, 2, 268, curb_hi)
    draw_rect(img, 428, 38, 2, 268, curb_dk)
    draw_rect(img, 426, 354, 2, 366, curb_hi)
    draw_rect(img, 428, 354, 2, 366, curb_dk)
    draw_rect(img, 854, 38, 2, 308, curb_hi)
    draw_rect(img, 856, 38, 2, 308, curb_dk)
    draw_rect(img, 854, 394, 2, 326, curb_hi)
    draw_rect(img, 856, 394, 2, 326, curb_dk)

    -- Aksen jalan setapak batu di Alun-Alun menghubungkan barat -> timur
    draw_rect(img, 430, 346, 424, 2, curb_hi)
    draw_rect(img, 430, 392, 424, 2, curb_dk)

    -- 4) Zona Timur (x=856..1280): Jalan tanah menyambung 0 px gap ke Gerbang Reruntuhan Aurel & Lingkaran Kristal Segel
    fill_dirt_road(img, 856, 346, 424, 48, true)
    fill_dirt_road(img, 1044, 240, 48, 260, false)
    -- Batu pijakan kuno di sekitar Mausoleum (kiri bawah) & menyatu alami di ujung jalan menuju Reruntuhan Aurel
    blit_image(img, pav_gnd, 138, 560)
    blit_image(img, pav_gnd, 1004, 466)
    blit_image(img, pav_gnd, 1004, 526)
  end,
  actors = {
    -- === ZONA KIRI: PULAU KUIL DANAU CERMIN & MAUSOLEUM ===
    { id = "lake_tree_nw", kind = "nature_frame", file = "tree_tall_sheet.png", x = 14, yFloor = 166, frame = 0 },
    { id = "lake_tree_sw", kind = "nature_frame", file = "tree_tall_sheet.png", x = 16, yFloor = 648, frame = 3 },
    { id = "lake_tree_se", kind = "nature_frame", file = "tree_tall_sheet.png", x = 314, yFloor = 668, frame = 5 },
    { id = "wild_lake_temple_shrine", kind = "4layer", x = 152, yFloor = 266 },
    {
      id = "altar_lumina", kind = "multi", cw = 28, ch = 44,
      layers  = { INT_DIR .. "/int_lumina_pedestal.png", INT_DIR .. "/int_lumina_crystal.png" },
      offsets = { {0, 18}, {8, 2} },
      x = 190, yFloor = 338
    },
    { id = "lake_lamp_l", kind = "prop", file = "lake_mirror_lantern.png", x = 142, yFloor = 340 },
    { id = "lake_lamp_r", kind = "prop", file = "lake_mirror_lantern.png", x = 244, yFloor = 340 },
    -- Ilalang & bunga tepi Danau Cermin untuk nuansa organik
    { id = "lake_reed_1", kind = "nature_frame", file = "reed_cattail.png", frames = 1, x = 94,  yFloor = 346 },
    { id = "lake_reed_2", kind = "nature_frame", file = "reed_cattail.png", frames = 1, x = 282, yFloor = 244 },
    { id = "lake_reed_3", kind = "nature_frame", file = "reed_cattail.png", frames = 1, x = 350, yFloor = 456 },
    { id = "lake_flw_1",  kind = "nature_frame", file = "grass_flower_spring.png", frames = 1, x = 96,  yFloor = 508 },
    { id = "lake_flw_2",  kind = "nature_frame", file = "grass_flower_spring.png", frames = 1, x = 290, yFloor = 516 },
    -- Sisi selatan Danau: Mausoleum & makam penjaga
    { id = "perm_mausoleum", kind = "4layer", x = 144, yFloor = 668 },
    { id = "maus_tomb",      kind = "prop",   file = "prop_tombstone.png",      x = 104, yFloor = 656 },
    { id = "maus_lamp",      kind = "prop",   file = "lake_mirror_lantern.png", x = 278, yFloor = 656 },
    { id = "maus_cairn",     kind = "prop",   file = "snow_wayfinder_cairn.png",x = 348, yFloor = 526 },

    -- === ZONA TENGAH: ALUN-ALUN MONUMEN PENDIRI & AIR MANCUR ===
    {
      id = "founder_statue", kind = "multi", cw = 192, ch = 224,
      layers = {
        BLD_DIR .. "/sp_city_founder_statue_base.png",
        BLD_DIR .. "/sp_city_founder_statue_body.png",
        BLD_DIR .. "/sp_city_founder_statue_top.png",
      },
      x = 546, yFloor = 308
    },
    { id = "dragon_l", kind = "prop", file = "acad_dragon_statue.png", x = 458, yFloor = 292 },
    { id = "dragon_r", kind = "prop", file = "acad_dragon_statue.png", x = 762, yFloor = 292 },
    { id = "plaza_lamp_tl", kind = "prop", file = "lampPost.png", x = 456, yFloor = 338 },
    { id = "plaza_lamp_tr", kind = "prop", file = "lampPost.png", x = 804, yFloor = 338 },
    { id = "plaza_lamp_bl", kind = "prop", file = "lampPost.png", x = 456, yFloor = 640 },
    { id = "plaza_lamp_br", kind = "prop", file = "lampPost.png", x = 804, yFloor = 640 },
    { id = "plaza_bench_l", kind = "prop", file = "benchWood.png", x = 468, yFloor = 556 },
    { id = "plaza_bench_r", kind = "prop", file = "benchWood.png", x = 782, yFloor = 556 },
    { id = "city_fountain", kind = "grid_frame", dir = BLD_DIR, file = "sp_city_landmark_fountain_flowers_anim.png", cols = 4, rows = 1, col = 0, row = 0, x = 546, yFloor = 668 },

    -- === ZONA TIMUR: RERUNTUHAN KUNO AUREL & LINGKARAN KRISTAL SEGEL ===
    { id = "ruin_tree_ne", kind = "nature_frame", file = "tree_tall_sheet.png", x = 1196, yFloor = 196, frame = 2 },
    { id = "ruin_tree_nw", kind = "nature_frame", file = "tree_tall_sheet.png", x = 876,  yFloor = 192, frame = 6 },
    { id = "ruin_tree_se", kind = "nature_frame", file = "tree_tall_sheet.png", x = 1194, yFloor = 696, frame = 1 },
    {
      id = "swamp_ruin_arch", kind = "multi", cw = 204, ch = 156,
      layers = {
        SWP_DIR .. "/swamp_ruin_arch_base.png",
        SWP_DIR .. "/swamp_ruin_arch_body.png",
        SWP_DIR .. "/swamp_ruin_arch_top_fade.png",
      },
      x = 966, yFloor = 294
    },
    { id = "aurel_pil_l",  kind = "prop",  file = "road_aurel_pillar.png",     x = 924,  yFloor = 332 },
    { id = "aurel_pil_r",  kind = "prop",  file = "road_aurel_pillar.png",     x = 1186, yFloor = 332 },
    { id = "ruin_lamp",    kind = "swamp", file = "swamp_lantern_post.png",    x = 886,  yFloor = 456 },
    { id = "ruin_wall_s",  kind = "swamp", file = "swamp_ruin_wall_h.png",     x = 1152, yFloor = 468 },
    { id = "ruin_obelisk", kind = "swamp", file = "swamp_ruin_obelisk.png",    x = 898,  yFloor = 626 },
    { id = "ruin_pbrk",    kind = "swamp", file = "swamp_ruin_pillar_broken.png", x = 1168, yFloor = 616 },
    { id = "ruin_rubble1", kind = "swamp", file = "swamp_ruin_rubble.png",     x = 918,  yFloor = 684 },
    { id = "ruin_rubble2", kind = "swamp", file = "swamp_ruin_rubble.png",     x = 1114, yFloor = 688 },
    { id = "ruin_rune",    kind = "prop",  file = "prop_runestone.png",        x = 1057, yFloor = 574 },
    { id = "crys_c1",      kind = "prop",  file = "prop_cave_crystal.png",     x = 992,  yFloor = 562 },
    { id = "crys_c2",      kind = "prop",  file = "prop_cave_crystal.png",     x = 1118, yFloor = 562 },
    { id = "crys_v1",      kind = "prop",  file = "prop_cave_crystal_violet.png", x = 1018, yFloor = 636 },
    { id = "crys_v2",      kind = "prop",  file = "prop_cave_crystal_violet.png", x = 1094, yFloor = 636 },
    { id = "ruin_flw_1",   kind = "nature_frame", file = "grass_flower_forest.png", frames = 1, x = 960,  yFloor = 498 },
    { id = "ruin_flw_2",   kind = "nature_frame", file = "grass_flower_forest.png", frames = 1, x = 1142, yFloor = 506 },
  }
})
end -- RUN_8

print("ALL_PANORAMAS_DONE")
