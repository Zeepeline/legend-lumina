-- Master Showcase 1:1 Seluruh 47 Aset Arsitektur 50° Ortogonal — Legenda Lumina
-- Menjalankan via: /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_master_showcase.lua
-- 100% 1:1 komposit piksel asli (0 resize) + audit warna diskrit otomatis.

local ROOT = "/Users/herlambang/Documents/legend-lumina"
local LAYERED_DIR = ROOT .. "/godot/assets/art/buildings/layered"
local BUILDINGS_DIR = ROOT .. "/godot/assets/art/buildings"
local ACADEMY_DIR = ROOT .. "/godot/assets/art/academy"
local OUT_PNG = ROOT .. "/docs/previews/buildings_50deg_master_showcase.png"
local OUT_TXT = ROOT .. "/docs/previews/buildings_50deg_master_audit.txt"

local pc = app.pixelColor

-- Compact crisp 5x7 uppercase/digits bitmap font for pixel-sharp poster labels
local FONT = {
  ["A"] = {"01110","10001","10001","11111","10001","10001","10001"},
  ["B"] = {"11110","10001","10001","11110","10001","10001","11110"},
  ["C"] = {"01111","10000","10000","10000","10000","10000","01111"},
  ["D"] = {"11110","10001","10001","10001","10001","10001","11110"},
  ["E"] = {"11111","10000","10000","11110","10000","10000","11111"},
  ["F"] = {"11111","10000","10000","11110","10000","10000","10000"},
  ["G"] = {"01111","10000","10000","10111","10001","10001","01110"},
  ["H"] = {"10001","10001","10001","11111","10001","10001","10001"},
  ["I"] = {"11111","00100","00100","00100","00100","00100","11111"},
  ["J"] = {"00111","00010","00010","00010","10010","10010","01100"},
  ["K"] = {"10001","10010","10100","11000","10100","10010","10001"},
  ["L"] = {"10000","10000","10000","10000","10000","10000","11111"},
  ["M"] = {"10001","11011","10101","10101","10001","10001","10001"},
  ["N"] = {"10001","11001","10101","10011","10001","10001","10001"},
  ["O"] = {"01110","10001","10001","10001","10001","10001","01110"},
  ["P"] = {"11110","10001","10001","11110","10000","10000","10000"},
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
  ["/"] = {"00001","00010","00010","00100","01000","01000","10000"},
  ["("] = {"00010","00100","01000","01000","01000","00100","00010"},
  [")"] = {"01000","00100","00010","00010","00010","00100","01000"},
  ["+"] = {"00000","00100","00100","11111","00100","00100","00000"},
  ["="] = {"00000","00000","11111","00000","11111","00000","00000"},
  [","] = {"00000","00000","00000","00000","00110","00010","00100"},
  ["&"] = {"01100","10010","10100","01000","10101","10010","01101"},
  [">"] = {"10000","01000","00100","00010","00100","01000","10000"},
  ["%"] = {"11001","11010","00010","00100","01000","01011","10011"},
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
    local ch = s:sub(i, i)
    local glyph = FONT[ch] or FONT[" "]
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

local function text_width(text, scale)
  scale = scale or 1
  return (#text * 6 - 1) * scale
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

local function load_png_image(path)
  local spr = app.open(path)
  if not spr then
    error("Failed to open PNG: " .. path)
  end
  local img = Image(spr.width, spr.height, ColorMode.RGB)
  img:drawSprite(spr, 1, Point(0, 0))
  spr:close()
  return img
end

local function count_unique_colors(img)
  local seen = {}
  local count = 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local c = img:getPixel(x, y)
      if pc.rgbaA(c) > 0 then
        local key = pc.rgbaR(c) * 65536 + pc.rgbaG(c) * 256 + pc.rgbaB(c)
        if not seen[key] then
          seen[key] = true
          count = count + 1
        end
      end
    end
  end
  return count
end

local function load_building(spec)
  if spec.kind == "layered" then
    local pf = load_png_image(LAYERED_DIR .. "/" .. spec.id .. "_porch_floor.png")
    local bd = load_png_image(LAYERED_DIR .. "/" .. spec.id .. "_body.png")
    local fr = load_png_image(LAYERED_DIR .. "/" .. spec.id .. "_front_railing.png")
    local rf = load_png_image(LAYERED_DIR .. "/" .. spec.id .. "_roof.png")
    local comp = Image(bd.width, bd.height, ColorMode.RGB)
    blit_image(comp, pf, 0, 0)
    blit_image(comp, bd, 0, 0)
    blit_image(comp, fr, 0, 0)
    blit_image(comp, rf, 0, 0)
    spec.img = comp
    spec.w = comp.width
    spec.h = comp.height
    spec.colors = count_unique_colors(comp)
    spec.layers_info = string.format("PF=%d BD=%d FR=%d RF=%d",
      count_unique_colors(pf), count_unique_colors(bd),
      count_unique_colors(fr), count_unique_colors(rf))
  elseif spec.kind == "layered2" then
    local bd = load_png_image(LAYERED_DIR .. "/" .. spec.id .. "_body.png")
    local rf = load_png_image(LAYERED_DIR .. "/" .. spec.id .. "_roof.png")
    local comp = Image(bd.width, bd.height, ColorMode.RGB)
    blit_image(comp, bd, 0, 0)
    blit_image(comp, rf, 0, 0)
    spec.img = comp
    spec.w = comp.width
    spec.h = comp.height
    spec.colors = count_unique_colors(comp)
    spec.layers_info = string.format("2L: BD=%d RF=%d",
      count_unique_colors(bd), count_unique_colors(rf))
  elseif spec.kind == "single" then
    local comp = load_png_image(BUILDINGS_DIR .. "/" .. spec.file)
    spec.img = comp
    spec.w = comp.width
    spec.h = comp.height
    spec.colors = count_unique_colors(comp)
    spec.layers_info = "1L Ornament 50deg"
  else
    local comp = load_png_image(ACADEMY_DIR .. "/" .. spec.id .. ".png")
    spec.img = comp
    spec.w = comp.width
    spec.h = comp.height
    spec.colors = count_unique_colors(comp)
    spec.layers_info = "Composite 4L-source"
  end
end

-- Exact 47 assets grouped cleanly into 5 rows
local ROWS = {
  {
    title = "BARIS 1: PATOKAN VILLAGE (2)  +  BATCH 1 V2 GARRISON & DESA (6)",
    split_after = 2,
    items = {
      { id = "house_arka", label = "HOUSE_ARKA", batch = "Village", kind = "layered" },
      { id = "house_cottage", label = "HOUSE_COTTAGE", batch = "Village", kind = "layered" },
      { id = "gatehouse", label = "GATEHOUSE", batch = "Batch1", kind = "layered" },
      { id = "gar_hall", label = "GAR_HALL", batch = "Batch1", kind = "layered" },
      { id = "gar_barracks", label = "GAR_BARRACKS", batch = "Batch1", kind = "layered" },
      { id = "gar_barracks2", label = "GAR_BARRACKS2", batch = "Batch1", kind = "layered" },
      { id = "barak_bayaran", label = "BARAK_BAYARAN", batch = "Batch1", kind = "layered" },
      { id = "garden_shed", label = "GARDEN_SHED", batch = "Batch1", kind = "layered" },
    }
  },
  {
    title = "BARIS 2: BATCH 2 V2 AKADEMI CAHAYA (9 BANGUNAN KAKADEMI)",
    split_after = 0,
    items = {
      { id = "bld_main", label = "BLD_MAIN", batch = "Batch2", kind = "academy" },
      { id = "bld_library", label = "BLD_LIBRARY", batch = "Batch2", kind = "academy" },
      { id = "bld_canteen", label = "BLD_CANTEEN", batch = "Batch2", kind = "academy" },
      { id = "bld_clinic", label = "BLD_CLINIC", batch = "Batch2", kind = "academy" },
      { id = "bld_forge", label = "BLD_FORGE", batch = "Batch2", kind = "academy" },
      { id = "bld_house", label = "BLD_HOUSE", batch = "Batch2", kind = "academy" },
      { id = "bld_lab", label = "BLD_LAB", batch = "Batch2", kind = "academy" },
      { id = "bld_greenhouse", label = "BLD_GREENHOUSE", batch = "Batch2", kind = "academy" },
      { id = "bld_lab_glass", label = "BLD_LAB_GLASS", batch = "Batch2", kind = "academy" },
    }
  },
  {
    title = "BARIS 3: BATCH 3A PEDESAAN (4)  +  BATCH 3B KOTA LUMINA (6)",
    split_after = 4,
    items = {
      { id = "village_mill", label = "VILLAGE_MILL", batch = "Batch3A", kind = "layered" },
      { id = "house_a", label = "HOUSE_A", batch = "Batch3A", kind = "layered" },
      { id = "house_b", label = "HOUSE_B", batch = "Batch3A", kind = "layered" },
      { id = "house_c", label = "HOUSE_C", batch = "Batch3A", kind = "layered" },
      { id = "wide_townhouse", label = "WIDE_TOWNHOUSE", batch = "Batch3B", kind = "layered" },
      { id = "corner_l_house", label = "CORNER_L_HOUSE", batch = "Batch3B", kind = "layered" },
      { id = "industrial_row", label = "INDUSTRIAL_ROW", batch = "Batch3B", kind = "layered" },
      { id = "city_service_inn", label = "CITY_INN", batch = "Batch3B", kind = "layered" },
      { id = "city_service_bakery", label = "CITY_BAKERY", batch = "Batch3B", kind = "layered" },
      { id = "city_service_apothecary", label = "CITY_APOTHECARY", batch = "Batch3B", kind = "layered" },
    }
  },
  {
    title = "BARIS 4: BATCH 4A KOTA BASIC (5)  +  BATCH 5B SUNGAI & RAWA (2)  +  RINGKASAN AUDIT 47 ASET",
    split_after = 5,
    items = {
      { id = "city_basic_shop", label = "CITY_SHOP", batch = "Batch4A", kind = "layered" },
      { id = "city_basic_townhouse", label = "CITY_TOWNHOUSE", batch = "Batch4A", kind = "layered" },
      { id = "city_basic_stable", label = "CITY_STABLE", batch = "Batch4A", kind = "layered" },
      { id = "city_basic_warehouse", label = "CITY_WAREHOUSE", batch = "Batch4A", kind = "layered" },
      { id = "city_service_carpenter", label = "CITY_CARPENTER", batch = "Batch4A", kind = "layered" },
      { id = "swamp_hermit_hut", label = "SWAMP_HERMIT", batch = "Batch5B", kind = "layered" },
      { id = "watermill", label = "WATERMILL", batch = "Batch5B", kind = "layered" },
    }
  },
  {
    title = "BARIS 5: BATCH 4B-1 RUMAH DERET (5)  +  BATCH 4B-2 ORNAMEN & TENDA (5)  +  BATCH 5 BENTENG KOTA (3)",
    splits = { [5] = true, [10] = true },
    gap_x = 24,
    items = {
      { id = "city_row_1", label = "CITY_ROW_1", batch = "Batch4B1", kind = "layered2" },
      { id = "city_row_2", label = "CITY_ROW_2", batch = "Batch4B1", kind = "layered2" },
      { id = "city_row_3", label = "CITY_ROW_3", batch = "Batch4B1", kind = "layered2" },
      { id = "city_row_4", label = "CITY_ROW_4", batch = "Batch4B1", kind = "layered2" },
      { id = "city_row_5", label = "CITY_ROW_5", batch = "Batch4B1", kind = "layered2" },
      { id = "fountain", label = "FOUNTAIN", batch = "Batch4B2", kind = "single", file = "fountain.png" },
      { id = "sp_b_acad_fountain", label = "ACAD_FTN", batch = "Batch4B2", kind = "single", file = "sp_b_acad_fountain.png" },
      { id = "sp_b_star_pond", label = "STAR_POND", batch = "Batch4B2", kind = "single", file = "sp_b_star_pond.png" },
      { id = "yard_pergola", label = "YARD_PERGOLA", batch = "Batch4B2", kind = "layered2" },
      { id = "camp_tent", label = "CAMP_TENT", batch = "Batch4B2", kind = "layered" },
      { id = "sp_b_citywall_tower", label = "WALL_TOWER", batch = "Batch5", kind = "single", file = "sp_b_citywall_tower.png" },
      { id = "sp_b_citywall_h", label = "WALL_H", batch = "Batch5", kind = "single", file = "sp_b_citywall_h.png" },
      { id = "sp_b_citywall_v", label = "WALL_V", batch = "Batch5", kind = "single", file = "sp_b_citywall_v.png" },
    }
  }
}

-- Load all 32 buildings
local total_buildings = 0
local min_colors, max_colors = 999999, 0
for _, row in ipairs(ROWS) do
  for _, item in ipairs(row.items) do
    load_building(item)
    total_buildings = total_buildings + 1
    if item.colors < min_colors then min_colors = item.colors end
    if item.colors > max_colors then max_colors = item.colors end
  end
end

-- Compute exact poster geometry
local MARGIN_X = 28
local GAP_X = 20
local SPLIT_EXTRA = 24
local TOP_BANNER_H = 54
local ROW_HEADER_H = 26
local ROW_TOP_PAD = 12
local ROW_CAPTION_H = 30
local ROW_GAP_Y = 14
local BOTTOM_PAD = 16

local function is_split_after(row, idx)
  if row.splits and row.splits[idx] then return true end
  return row.split_after == idx
end

local max_row_w = 0
for _, row in ipairs(ROWS) do
  local rgap = row.gap_x or GAP_X
  local rw = MARGIN_X * 2
  local rh = 0
  for idx, item in ipairs(row.items) do
    rw = rw + item.w
    if idx < #row.items then
      rw = rw + rgap
      if is_split_after(row, idx) then
        rw = rw + SPLIT_EXTRA
      end
    end
    if item.h > rh then rh = item.h end
  end
  row.content_w = rw
  row.max_h = rh
  row.total_h = ROW_HEADER_H + ROW_TOP_PAD + rh + ROW_CAPTION_H
  if rw > max_row_w then max_row_w = rw end
end

local POSTER_W = max_row_w
local POSTER_H = TOP_BANNER_H + BOTTOM_PAD
for idx, row in ipairs(ROWS) do
  POSTER_H = POSTER_H + row.total_h
  if idx < #ROWS then POSTER_H = POSTER_H + ROW_GAP_Y end
end

-- Create poster canvas
local spr = Sprite(POSTER_W, POSTER_H, ColorMode.RGB)
local img = spr.cels[1].image

-- Palette for poster framing (Village wood/parchment/grass tones)
local COL_BG_DARK    = pc.rgba(34, 24, 18, 255)
local COL_BANNER_BG  = pc.rgba(48, 32, 22, 255)
local COL_BANNER_LN  = pc.rgba(196, 140, 62, 255)
local COL_HEADER_BG  = pc.rgba(58, 40, 28, 255)
local COL_GRASS_A    = pc.rgba(107, 158, 75, 255)
local COL_GRASS_B    = pc.rgba(98, 146, 68, 255)
local COL_FLOOR_LN   = pc.rgba(68, 104, 46, 255)
local COL_CAP_BG     = pc.rgba(40, 28, 20, 255)
local COL_TEXT_GOLD  = pc.rgba(248, 214, 128, 255)
local COL_TEXT_LIGHT = pc.rgba(244, 238, 224, 255)
local COL_TEXT_MUTED = pc.rgba(198, 184, 160, 255)
local COL_SPLIT_LN   = pc.rgba(218, 164, 74, 255)
local COL_CARD_BG    = pc.rgba(44, 31, 22, 255)
local COL_CARD_BR    = pc.rgba(164, 118, 56, 255)

-- Fill background
draw_rect(img, 0, 0, POSTER_W, POSTER_H, COL_BG_DARK)

-- Top Poster Banner
draw_rect(img, 0, 0, POSTER_W, TOP_BANNER_H, COL_BANNER_BG)
draw_rect(img, 0, TOP_BANNER_H - 2, POSTER_W, 2, COL_BANNER_LN)
draw_text(img, "LEGENDA LUMINA - MASTER SHOWCASE 1:1 ARSITEKTUR 50 DEG ORTOGONAL (47 ASET)", MARGIN_X, 12, COL_TEXT_GOLD, 2)
draw_text(img, "VILLAGE (2) + B1 (6) + B2 AKADEMI (9) + B3A (4) + B3B (6) + B4A (5) + B4B-1 (5) + B4B-2 (5) + B5 (3) + B5B (2)  |  0 RESIZE  |  " .. tostring(min_colors) .. "-" .. tostring(max_colors) .. " WARNA", MARGIN_X, 34, COL_TEXT_LIGHT, 1)

-- Render each row
local cur_y = TOP_BANNER_H + 8
for r_idx, row in ipairs(ROWS) do
  -- Row Header bar
  draw_rect(img, MARGIN_X - 8, cur_y, POSTER_W - (MARGIN_X - 8) * 2, ROW_HEADER_H, COL_HEADER_BG)
  draw_rect(img, MARGIN_X - 8, cur_y, 4, ROW_HEADER_H, COL_BANNER_LN)
  draw_text(img, row.title, MARGIN_X + 6, cur_y + 9, COL_TEXT_GOLD, 1)

  -- Grass stage area
  local stage_y = cur_y + ROW_HEADER_H
  local stage_h = ROW_TOP_PAD + row.max_h
  local stage_x = MARGIN_X - 8
  local stage_w = POSTER_W - (MARGIN_X - 8) * 2
  for gy = 0, stage_h - 1, 16 do
    for gx = 0, stage_w - 1, 16 do
      local checker = ((math.floor(gx / 16) + math.floor(gy / 16)) % 2 == 0)
      draw_rect(img, stage_x + gx, stage_y + gy, math.min(16, stage_w - gx), math.min(16, stage_h - gy), checker and COL_GRASS_A or COL_GRASS_B)
    end
  end

  local floor_y = stage_y + stage_h
  -- Floor baseline
  draw_rect(img, stage_x, floor_y - 2, stage_w, 2, COL_FLOOR_LN)
  -- Caption strip below floor
  draw_rect(img, stage_x, floor_y, stage_w, ROW_CAPTION_H, COL_CAP_BG)

  -- Blit all buildings in this row flush to floor_y
  local rgap = row.gap_x or GAP_X
  local cur_x = MARGIN_X
  for idx, item in ipairs(row.items) do
    local by = floor_y - item.h
    blit_image(img, item.img, cur_x, by)

    -- Centered caption line 1 (name) & line 2 (WxH + colors)
    local line1 = item.label
    local line2 = string.format("%dX%d|%dW", item.w, item.h, item.colors)
    local tw1 = text_width(line1, 1)
    local tw2 = text_width(line2, 1)
    local cx1 = cur_x + math.floor((item.w - tw1) / 2)
    local cx2 = cur_x + math.floor((item.w - tw2) / 2)
    draw_text(img, line1, cx1, floor_y + 6, COL_TEXT_LIGHT, 1)
    draw_text(img, line2, cx2, floor_y + 17, COL_TEXT_MUTED, 1)

    cur_x = cur_x + item.w
    if idx < #row.items then
      if is_split_after(row, idx) then
        local div_x = cur_x + math.floor((rgap + SPLIT_EXTRA) / 2)
        draw_rect(img, div_x, stage_y + 8, 2, stage_h - 16, COL_SPLIT_LN)
        cur_x = cur_x + rgap + SPLIT_EXTRA
      else
        cur_x = cur_x + rgap
      end
    end
  end

  -- On Row 4, render a crisp Audit Summary Box in the open right space
  if r_idx == 4 then
    local box_x = cur_x + 28
    local box_w = (stage_x + stage_w) - box_x - 14
    local box_y = stage_y + 10
    local box_h = stage_h - 20
    if box_w >= 420 then
      draw_rect(img, box_x, box_y, box_w, box_h, COL_CARD_BG)
      draw_rect(img, box_x, box_y, box_w, 2, COL_CARD_BR)
      draw_rect(img, box_x, box_y + box_h - 2, box_w, 2, COL_CARD_BR)
      draw_rect(img, box_x, box_y, 2, box_h, COL_CARD_BR)
      draw_rect(img, box_x + box_w - 2, box_y, 2, box_h, COL_CARD_BR)

      local lx = box_x + 18
      local ly = box_y + 12
      draw_text(img, "MASTER AUDIT 47 ASET 50 DEG", lx, ly, COL_TEXT_GOLD, 2)
      ly = ly + 22
      draw_text(img, "TOTAL: 47 ASET (21/21 PETA 100% 50 DEG, 0 RESIZE)", lx, ly, COL_TEXT_LIGHT, 1)
      ly = ly + 14
      draw_text(img, "- PATOKAN VILLAGE   :  2 (HOUSE_ARKA, COTTAGE)", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 12
      draw_text(img, "- BATCH 1 V2        :  6 (GATEHOUSE, GARRISON)", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 12
      draw_text(img, "- BATCH 2 AKADEMI   :  9 (BLD_MAIN..LAB_GLASS)", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 12
      draw_text(img, "- BATCH 3A PEDESAAN :  4 (MILL + HOUSE_A/B/C)", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 12
      draw_text(img, "- BATCH 3B KOTA     :  6 (WIDE/CORNER/INN/DLL)", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 12
      draw_text(img, "- BATCH 4A BASIC    :  5 (SHOP/TOWN/STAB/WRH)", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 12
      draw_text(img, "- BATCH 4B-1 DERET  :  5 (62 MODULARHOUSE 2L)", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 12
      draw_text(img, "- BATCH 4B-2 ORN    :  5 (FTN/POND/PERG/TENT)", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 12
      draw_text(img, "- BATCH 5 BENTENG   :  3 INTI (+ SAYAP L/R)", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 12
      draw_text(img, "- BATCH 5B REUSE    :  2 (SWAMP_HUT, WATERMILL)", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 15
      draw_text(img, string.format("PALET TAJAM: %d-%d WARNA | ROOF Z=7 + FADE 0.32", min_colors, max_colors), lx, ly, COL_TEXT_GOLD, 1)
    end
  end

  -- On Row 5, render a compact Batch 4B & 5 Technical Highlight Card in the open right space
  if r_idx == 5 then
    local box_x = cur_x + 32
    local box_w = (stage_x + stage_w) - box_x - 16
    local box_y = stage_y + 12
    local box_h = stage_h - 24
    if box_w >= 420 then
      draw_rect(img, box_x, box_y, box_w, box_h, COL_CARD_BG)
      draw_rect(img, box_x, box_y, box_w, 2, COL_CARD_BR)
      draw_rect(img, box_x, box_y + box_h - 2, box_w, 2, COL_CARD_BR)
      draw_rect(img, box_x, box_y, 2, box_h, COL_CARD_BR)
      draw_rect(img, box_x + box_w - 2, box_y, 2, box_h, COL_CARD_BR)

      local lx = box_x + 20
      local ly = box_y + 14
      draw_text(img, "SOROTAN BATCH 4B & BATCH 5 (SAPU BERSIH)", lx, ly, COL_TEXT_GOLD, 1)
      ly = ly + 18
      draw_text(img, "- B4B-1 CITY_ROW_1..5 (29-34W): 62 MODULARHOUSE KOTA", lx, ly, COL_TEXT_LIGHT, 1)
      ly = ly + 14
      draw_text(img, "  (KPASAR 26, KBAWAH 19, KPERMUKIMAN 13, KGATE 4)", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 16
      draw_text(img, "- B4B-2 ORNAMEN BEBAS BLUR: STAR_POND 7121 -> 19W,", lx, ly, COL_TEXT_LIGHT, 1)
      ly = ly + 14
      draw_text(img, "  ACAD_FTN 2388 -> 15W, FOUNTAIN 14W, PERGOLA & TENT", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 16
      draw_text(img, "- B5 BENTENG KOTA 50 DEG (5/5 DISTRIK KOTA):", lx, ly, COL_TEXT_LIGHT, 1)
      ly = ly + 14
      draw_text(img, "  TOWER 66W (0 HEKSAGON), WALL_H 34W, WALL_V 28W,", lx, ly, COL_TEXT_MUTED, 1)
      ly = ly + 14
      draw_text(img, "  + SAYAP GERBANG L/R 34W MENYATU 1:1 GATEHOUSE", lx, ly, COL_TEXT_MUTED, 1)
    end
  end

  cur_y = cur_y + row.total_h + ROW_GAP_Y
end

-- Save poster PNG
spr:saveCopyAs(OUT_PNG)
spr:close()

-- Write master audit text report
local f = assert(io.open(OUT_TXT, "w"))
f:write("=== MASTER AUDIT WARNA & DIMENSI 47 ASET 50 DEG ORTOGONAL (LEGENDA LUMINA) ===\n")
f:write(string.format("Poster: docs/previews/buildings_50deg_master_showcase.png (%dx%d px, 1:1 exact pixel)\n", POSTER_W, POSTER_H))
f:write(string.format("Total Aset: %d | Rentang Warna Diskrit: %d - %d warna\n\n", total_buildings, min_colors, max_colors))
f:write(string.format("%-4s %-24s %-10s %-10s %-8s %s\n", "NO", "ID", "BATCH", "DIMENSI", "WARNA", "RINCIAN LAYER"))
f:write(string.rep("-", 88) .. "\n")

local idx_all = 0
for _, row in ipairs(ROWS) do
  for _, item in ipairs(row.items) do
    idx_all = idx_all + 1
    f:write(string.format("%-4d %-24s %-10s %3dx%-6d %-8d %s\n",
      idx_all, item.id, item.batch, item.w, item.h, item.colors, item.layers_info))
  end
end
f:close()
print("MASTER_SHOWCASE_DONE count=" .. tostring(total_buildings) .. " poster=" .. tostring(POSTER_W) .. "x" .. tostring(POSTER_H))
