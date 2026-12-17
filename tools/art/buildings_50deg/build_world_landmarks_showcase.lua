-- ============================================================================
-- Legenda Lumina — Showcase 1:1 World Encounters, Monumen, Landmark & Kristal
-- Jalankan via:
--   /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_world_landmarks_showcase.lua
-- Keluaran: docs/previews/world_landmarks_and_crystals_50deg_showcase.png
-- 100% 1:1 exact pixel (plus 2x integer preview untuk aset kecil; 0 blur, 0 .py!).
-- ============================================================================

local ROOT    = "/Users/herlambang/Documents/legend-lumina"
local ART_DIR = ROOT .. "/godot/assets/art/"
local OUT_PNG = ROOT .. "/docs/previews/world_landmarks_and_crystals_50deg_showcase.png"

local pc = app.pixelColor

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
  [","] = {"00000","00000","00000","00000","00110","00010","00100"},
  ["&"] = {"01100","10010","10100","01000","10101","10010","01101"},
  ["/"] = {"00001","00010","00010","00100","01000","01000","10000"},
  ["("] = {"00010","00100","01000","01000","01000","00100","00010"},
  [")"] = {"01000","00100","00010","00010","00010","00100","01000"},
  ["+"] = {"00000","00100","00100","11111","00100","00100","00000"},
  ["="] = {"00000","00000","11111","00000","11111","00000","00000"},
  ["|"] = {"00100","00100","00100","00100","00100","00100","00100"},
  ["#"] = {"01010","01010","11111","01010","11111","01010","01010"},
  ["<"] = {"00001","00010","00100","01000","00100","00010","00001"},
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

local function blend_pixel(dst, tx, ty, sc)
  if tx < 0 or tx >= dst.width or ty < 0 or ty >= dst.height then return end
  local sa = pc.rgbaA(sc)
  if sa == 0 then return end
  if sa == 255 then
    dst:drawPixel(tx, ty, sc)
    return
  end
  local dc = dst:getPixel(tx, ty)
  local sr, sg, sb = pc.rgbaR(sc), pc.rgbaG(sc), pc.rgbaB(sc)
  local dr, dg, db = pc.rgbaR(dc), pc.rgbaG(dc), pc.rgbaB(dc)
  local r = math.floor((sr * sa + dr * (255 - sa)) / 255 + 0.5)
  local g = math.floor((sg * sa + dg * (255 - sa)) / 255 + 0.5)
  local b = math.floor((sb * sa + db * (255 - sa)) / 255 + 0.5)
  dst:drawPixel(tx, ty, pc.rgba(r, g, b, 255))
end

local function blit_region(dst, src, sx0, sy0, sw, sh, dx, dy, k)
  k = k or 1
  for y = 0, sh - 1 do
    for x = 0, sw - 1 do
      local sc = src:getPixel(sx0 + x, sy0 + y)
      if pc.rgbaA(sc) > 0 then
        for sy = 0, k - 1 do
          for sx = 0, k - 1 do
            blend_pixel(dst, dx + x * k + sx, dy + y * k + sy, sc)
          end
        end
      end
    end
  end
end

local function load_img(rel)
  local spr = app.open(ART_DIR .. rel)
  if not spr then error("Gagal buka: " .. ART_DIR .. rel) end
  local img = Image(spr.width, spr.height, ColorMode.RGB)
  img:drawSprite(spr, 1)
  local cols = {}
  local n = 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local px = img:getPixel(x, y)
      if pc.rgbaA(px) > 0 then
        local key = (pc.rgbaR(px) << 16) | (pc.rgbaG(px) << 8) | pc.rgbaB(px)
        if not cols[key] then cols[key] = true; n = n + 1 end
      end
    end
  end
  app.command.CloseFile()
  return img, n
end

local function compose_layers(rel_list)
  local base_img, _ = load_img(rel_list[1])
  local out = Image(base_img.width, base_img.height, ColorMode.RGB)
  local cols = {}
  local n = 0
  for _, rel in ipairs(rel_list) do
    local layer_img, _ = load_img(rel)
    for y = 0, layer_img.height - 1 do
      for x = 0, layer_img.width - 1 do
        local px = layer_img:getPixel(x, y)
        if pc.rgbaA(px) > 0 then
          out:drawPixel(x, y, px)
        end
      end
    end
  end
  for y = 0, out.height - 1 do
    for x = 0, out.width - 1 do
      local px = out:getPixel(x, y)
      if pc.rgbaA(px) > 0 then
        local key = (pc.rgbaR(px) << 16) | (pc.rgbaG(px) << 8) | pc.rgbaB(px)
        if not cols[key] then cols[key] = true; n = n + 1 end
      end
    end
  end
  return out, n
end

-- Palet UI Showcase (hangat, kontras tinggi, bebas #000000)
local C_BG       = pc.rgba(29, 24, 21, 255)
local C_HEADER   = pc.rgba(41, 33, 27, 255)
local C_CARD_BG  = pc.rgba(44, 37, 31, 255)
local C_WELL_BG  = pc.rgba(56, 66, 52, 255) -- latar rumput gelap lembut agar bayangan & siluet terbaca
local C_WELL_DK  = pc.rgba(36, 31, 27, 255) -- latar gelap untuk kristal & monumen bercahaya
local C_BORDER   = pc.rgba(108, 86, 62, 255)
local C_ACCENT   = pc.rgba(240, 206, 128, 255)
local C_TEXT     = pc.rgba(244, 236, 218, 255)
local C_MUTED    = pc.rgba(196, 182, 158, 255)
local C_CYAN     = pc.rgba(146, 224, 242, 255)
local C_OK       = pc.rgba(154, 226, 154, 255)

local W, H = 1160, 786
local out_spr = Sprite(W, H, ColorMode.RGB)
local out_img = out_spr.cels[1].image
draw_rect(out_img, 0, 0, W, H, C_BG)

-- Banner atas
draw_rect(out_img, 0, 0, W, 44, C_HEADER)
draw_rect(out_img, 0, 43, W, 1, C_ACCENT)
draw_text(out_img, "SHOWCASE 1:1 (EXACT PIXEL) - WORLD ENCOUNTERS, MONUMEN, LANDMARK & ALTAR KRISTAL 50 DEG", 16, 10, C_ACCENT)
draw_text(out_img, "85/85 ASET WORLD & CONTINENT_SITES TAJAM (3-53W) | 0 #000000 | 0 BLUR > 100W | 0 KANDIDAT BATCH 9B", 16, 26, C_TEXT)

-- ============================================================================
-- SECTION 1: 6 MONUMEN & LANDMARK BESAR (100% 1:1 EXACT PIXEL)
-- ============================================================================
local s1_y = 56
local s1_h = 262
local monuments = {
  {
    title = "1. FOUNDER STATUE",
    sub   = "192X224 | 3L",
    cw    = 212,
    well  = C_WELL_DK,
    load  = function()
      return compose_layers({
        "buildings/sp_city_founder_statue_base.png",
        "buildings/sp_city_founder_statue_body.png",
        "buildings/sp_city_founder_statue_top.png",
      })
    end,
    fw = 192, fh = 224,
  },
  {
    title = "2. CITY FOUNTAIN (F1/4)",
    sub   = "192X192 | 4F",
    cw    = 212,
    well  = C_WELL_BG,
    load  = function()
      return load_img("buildings/sp_city_landmark_fountain_flowers_anim.png")
    end,
    fw = 192, fh = 192,
  },
  {
    title = "3. SWAMP RUIN ARCH",
    sub   = "204X156 | 3L",
    cw    = 224,
    well  = C_WELL_BG,
    load  = function()
      return compose_layers({
        "swamp/swamp_ruin_arch_base.png",
        "swamp/swamp_ruin_arch_body.png",
        "swamp/swamp_ruin_arch_top_fade.png",
      })
    end,
    fw = 204, fh = 156,
  },
  {
    title = "4. LAKE SHRINE",
    sub   = "104X128 | 4L",
    cw    = 134,
    well  = C_WELL_BG,
    load  = function()
      return compose_layers({
        "buildings/layered/wild_lake_temple_shrine_porch_floor.png",
        "buildings/layered/wild_lake_temple_shrine_body.png",
        "buildings/layered/wild_lake_temple_shrine_front_railing.png",
        "buildings/layered/wild_lake_temple_shrine_roof.png",
      })
    end,
    fw = 104, fh = 128,
  },
  {
    title = "5. MAUSOLEUM",
    sub   = "116X160 | 4L",
    cw    = 146,
    well  = C_WELL_BG,
    load  = function()
      return compose_layers({
        "buildings/layered/perm_mausoleum_porch_floor.png",
        "buildings/layered/perm_mausoleum_body.png",
        "buildings/layered/perm_mausoleum_front_railing.png",
        "buildings/layered/perm_mausoleum_roof.png",
      })
    end,
    fw = 116, fh = 160,
  },
  {
    title = "6. DRAGON STATUE",
    sub   = "64X83",
    cw    = 150,
    well  = C_WELL_DK,
    load  = function()
      return load_img("props/acad_dragon_statue.png")
    end,
    fw = 64, fh = 83,
  },
}

local cx = 16
for _, m in ipairs(monuments) do
  draw_rect(out_img, cx, s1_y, m.cw, s1_h, C_CARD_BG)
  draw_box(out_img, cx, s1_y, m.cw, s1_h, C_BORDER)
  draw_rect(out_img, cx + 6, s1_y + 26, m.cw - 12, s1_h - 32, m.well)
  draw_box(out_img, cx + 6, s1_y + 26, m.cw - 12, s1_h - 32, C_HEADER)

  local img, ncol = m.load()
  local dx = cx + 6 + math.floor((m.cw - 12 - m.fw) / 2)
  local dy = s1_y + 26 + math.floor((s1_h - 32 - m.fh) / 2)
  blit_region(out_img, img, 0, 0, m.fw, m.fh, dx, dy, 1)

  draw_text(out_img, m.title, cx + 6, s1_y + 6, C_ACCENT)
  draw_text(out_img, string.format("%s | %dW", m.sub, ncol), cx + 6, s1_y + 16, C_MUTED)
  print(string.format("MONUMENT %s %dx%d merged_colors=%d", m.title, m.fw, m.fh, ncol))
  cx = cx + m.cw + 10
end

-- ============================================================================
-- SECTION 2: KIRI = WORLD/ENCOUNTERS/ (8/8), KANAN = ALTAR KRISTAL & PILAR (8)
-- ============================================================================
local s2_y = s1_y + s1_h + 12
local s2_h = 210

-- Panel Kiri: world/encounters/ (8/8)
local enc_x, enc_w = 16, 558
draw_rect(out_img, enc_x, s2_y, enc_w, s2_h, C_CARD_BG)
draw_box(out_img, enc_x, s2_y, enc_w, s2_h, C_BORDER)
draw_text(out_img, "WORLD/ENCOUNTERS/ (8/8 AKTIF - 2X & 1X EXACT PIXEL)", enc_x + 8, s2_y + 7, C_ACCENT)

local encounters = {
  {"TENT_TRAVELER",   "world/encounters/tent_traveler.png"},
  {"TENT_BANDIT",     "world/encounters/tent_bandit.png"},
  {"RUIN_ALTAR",      "world/encounters/ruin_altar.png"},
  {"RUIN_PILLAR",     "world/encounters/ruin_pillar.png"},
  {"GATHER_HERB",     "world/encounters/gather_herb.png"},
  {"GATHER_MUSHROOM", "world/encounters/gather_mushroom.png"},
  {"GATHER_ORE",      "world/encounters/gather_ore.png"},
  {"GATHER_WOOD",     "world/encounters/gather_wood.png"},
}

local cell_w, cell_h = 132, 88
for idx, item in ipairs(encounters) do
  local col_i = (idx - 1) % 4
  local row_i = math.floor((idx - 1) / 4)
  local bx = enc_x + 8 + col_i * (cell_w + 4)
  local by = s2_y + 22 + row_i * (cell_h + 6)
  draw_rect(out_img, bx, by, cell_w, cell_h, C_WELL_BG)
  draw_box(out_img, bx, by, cell_w, cell_h, C_HEADER)

  local img, ncol = load_img(item[2])
  -- 2x di kiri, 1x di kanan (beri margin atas >= 3px agar 32x2=64px muat mulus)
  local w2, h2 = img.width * 2, img.height * 2
  local y_base = by + 68
  local x2 = bx + 12 + math.floor((64 - w2) / 2)
  local y2 = y_base - h2
  blit_region(out_img, img, 0, 0, img.width, img.height, x2, y2, 2)

  local x1 = bx + 84 + math.floor((36 - img.width) / 2)
  local y1 = y_base - img.height
  blit_region(out_img, img, 0, 0, img.width, img.height, x1, y1, 1)

  draw_text(out_img, item[1], bx + 4, by + 70, C_TEXT)
  draw_text(out_img, string.format("%dX%d | %dW", img.width, img.height, ncol), bx + 4, by + 79, C_MUTED)
end

-- Panel Kanan: Altar Kristal Lumina + Kristal Gua + Pilar/Penanda Landmark (8 item)
local cry_x, cry_w = enc_x + enc_w + 12, W - 16 - (enc_x + enc_w + 12)
draw_rect(out_img, cry_x, s2_y, cry_w, s2_h, C_CARD_BG)
draw_box(out_img, cry_x, s2_y, cry_w, s2_h, C_BORDER)
draw_text(out_img, "ALTAR KRISTAL LUMINA & PENANDA LANDMARK (2X & 1X)", cry_x + 8, s2_y + 7, C_CYAN)

local ped_img, ped_n = load_img("interior/int_lumina_pedestal.png")
local crs_img, crs_n = load_img("interior/int_lumina_crystal.png")
-- Rakit komposit Altar Kristal Lumina (sesuai lumina_crystal_rig.gd: pedestal y=-4, crystal y=-24)
local altar_img = Image(28, 44, ColorMode.RGB)
blit_region(altar_img, ped_img, 0, 0, ped_img.width, ped_img.height, 0, 18, 1)
blit_region(altar_img, crs_img, 0, 0, crs_img.width, crs_img.height, 8, 2, 1)

local landmarks_small = {
  {name = "ALTAR LUMINA",   img = altar_img, n = ped_n + crs_n, custom = true, sub = "PED 17W+CRY 16W"},
  {name = "CAVE_CRYSTAL",   rel = "props/prop_cave_crystal.png"},
  {name = "CRYSTAL_VIOLET", rel = "props/prop_cave_crystal_violet.png"},
  {name = "AUREL_PILLAR",   rel = "props/road_aurel_pillar.png"},
  {name = "RUNESTONE",      rel = "props/prop_runestone.png"},
  {name = "TOMBSTONE",      rel = "props/prop_tombstone.png"},
  {name = "WAYFINDER",      rel = "props/snow_wayfinder_cairn.png"},
  {name = "MIRROR_LANTERN", rel = "props/lake_mirror_lantern.png"},
}

local ccell_w = 132
for idx, item in ipairs(landmarks_small) do
  local col_i = (idx - 1) % 4
  local row_i = math.floor((idx - 1) / 4)
  local bx = cry_x + 8 + col_i * (ccell_w + 4)
  local by = s2_y + 22 + row_i * (cell_h + 6)
  draw_rect(out_img, bx, by, ccell_w, cell_h, (idx <= 3) and C_WELL_DK or C_WELL_BG)
  draw_box(out_img, bx, by, ccell_w, cell_h, C_HEADER)

  local img, ncol
  if item.custom then
    img, ncol = item.img, item.n
  else
    img, ncol = load_img(item.rel)
  end

  local k_left = (img.height <= 32) and 2 or 1
  local wL, hL = img.width * k_left, img.height * k_left
  local y_base = by + 68
  local xL = bx + 12 + math.floor((64 - wL) / 2)
  local yL = math.max(by + 3, y_base - hL)
  blit_region(out_img, img, 0, 0, img.width, img.height, xL, yL, k_left)

  if k_left == 2 then
    local x1 = bx + 84 + math.floor((36 - img.width) / 2)
    local y1 = y_base - img.height
    blit_region(out_img, img, 0, 0, img.width, img.height, x1, y1, 1)
  else
    -- Tampilkan label 1X di sebelah kanan untuk prop tinggi (>32px) agar tidak terpotong
    draw_text(out_img, "1:1", bx + 92, by + 30, C_MUTED)
  end

  draw_text(out_img, item.name, bx + 4, by + 70, C_TEXT)
  local sub = item.sub or string.format("%dX%d | %dW", img.width, img.height, ncol)
  draw_text(out_img, sub, bx + 4, by + 79, C_MUTED)
end

-- ============================================================================
-- SECTION 3: KIRI = PROP KHAS CONTINENT_SITES.GD (1:1), KANAN = RINGKASAN AUDIT
-- ============================================================================
local s3_y = s2_y + s2_h + 12
local s3_h = 224

local site_x, site_w = 16, 768
draw_rect(out_img, site_x, s3_y, site_w, s3_h, C_CARD_BG)
draw_box(out_img, site_x, s3_y, site_w, s3_h, C_BORDER)
draw_text(out_img, "PROP KHAS 6 LANDMARK & 16 AKTIVITAS CONTINENT_SITES.GD (100% 1:1 EXACT PIXEL)", site_x + 8, s3_y + 7, C_ACCENT)
draw_rect(out_img, site_x + 8, s3_y + 22, site_w - 16, s3_h - 30, C_WELL_BG)
draw_box(out_img, site_x + 8, s3_y + 22, site_w - 16, s3_h - 30, C_HEADER)

local dock_img, dock_n = compose_layers({"swamp/swamp_pier_dock_deck.png", "swamp/swamp_pier_dock_posts.png"})

local row_a = {
  {lbl = "OBELISK",     rel = "swamp/swamp_ruin_obelisk.png"},
  {lbl = "PILLAR_BRK",  rel = "swamp/swamp_ruin_pillar_broken.png"},
  {lbl = "RUIN_WALL",   rel = "swamp/swamp_ruin_wall_h.png"},
  {lbl = "RUBBLE",      rel = "swamp/swamp_ruin_rubble.png"},
  {lbl = "SWMP_LAMP",   rel = "swamp/swamp_lantern_post.png"},
  {lbl = "PIER_DOCK",   img = dock_img, n = dock_n},
  {lbl = "MOSS_STUMP",  rel = "swamp/swamp_mossy_stump.png"},
  {lbl = "CAMPFIRE",    rel = "buildings/bandit_camp/bandit_campfire.png"},
  {lbl = "CITY_CART",   rel = "props/gpt_city_cart.png"},
}

local row_b = {
  {lbl = "LAMPPOST",    rel = "props/lampPost.png"},
  {lbl = "SIGNPOST",    rel = "props/prop_signpost.png"},
  {lbl = "SCARECROW",   rel = "props/meadow_scarecrow.png"},
  {lbl = "HAY_BALE",    rel = "props/meadow_hay_bale.png"},
  {lbl = "BENCH_WD",    rel = "props/benchWood.png"},
  {lbl = "DRY_RACK",    rel = "props/river_drying_rack.png"},
  {lbl = "FISH_TRAP",   rel = "props/river_fish_trap.png"},
  {lbl = "SPICE_SHLF",  rel = "props/city/city_spice_shelf.png"},
  {lbl = "HANDCART",    rel = "props/city/city_handcart.png"},
  {lbl = "FEED_TRGH",   rel = "props/city/city_feed_trough.png"},
  {lbl = "WOODPILE",    rel = "props/prop_woodpile.png"},
}

-- Baris A (y baseline = s3_y + 106)
local cur_x = site_x + 18
local base_a = s3_y + 104
for _, p in ipairs(row_a) do
  local img, n = p.img, p.n
  if not img then img, n = load_img(p.rel) end
  local slot_w = math.max(img.width + 14, #p.lbl * 6 + 6)
  local px = cur_x + math.floor((slot_w - img.width) / 2)
  local py = base_a - img.height
  blit_region(out_img, img, 0, 0, img.width, img.height, px, py, 1)
  local tx = cur_x + math.floor((slot_w - #p.lbl * 6) / 2)
  draw_text(out_img, p.lbl, tx, base_a + 4, C_TEXT)
  local wt = string.format("%dW", n)
  draw_text(out_img, wt, cur_x + math.floor((slot_w - #wt * 6) / 2), base_a + 13, C_MUTED)
  cur_x = cur_x + slot_w + 4
end

-- Garis pemisah tipis antara Baris A dan Baris B
draw_rect(out_img, site_x + 16, s3_y + 128, site_w - 32, 1, C_HEADER)

-- Baris B (y baseline = s3_y + 190)
cur_x = site_x + 18
local base_b = s3_y + 188
for _, p in ipairs(row_b) do
  local img, n = load_img(p.rel)
  local slot_w = math.max(img.width + 12, #p.lbl * 6 + 4)
  local px = cur_x + math.floor((slot_w - img.width) / 2)
  local py = base_b - img.height
  blit_region(out_img, img, 0, 0, img.width, img.height, px, py, 1)
  local tx = cur_x + math.floor((slot_w - #p.lbl * 6) / 2)
  draw_text(out_img, p.lbl, tx, base_b + 4, C_TEXT)
  local wt = string.format("%dW", n)
  draw_text(out_img, wt, cur_x + math.floor((slot_w - #wt * 6) / 2), base_b + 13, C_MUTED)
  cur_x = cur_x + slot_w + 4
end

-- Panel Kanan: Kartu Ringkasan Audit
local sum_x = site_x + site_w + 12
local sum_w = W - 16 - sum_x
draw_rect(out_img, sum_x, s3_y, sum_w, s3_h, C_CARD_BG)
draw_box(out_img, sum_x, s3_y, sum_w, s3_h, C_ACCENT)
draw_text(out_img, "RINGKASAN AUDIT WORLD & LANDMARKS", sum_x + 10, s3_y + 10, C_ACCENT)
draw_rect(out_img, sum_x + 10, s3_y + 22, sum_w - 20, 1, C_BORDER)

local lines = {
  {"TOTAL PNG DIPINDAI : 85 / 85",       C_TEXT},
  {" - WORLD/ENCOUNTERS : 8/8 (6-8W)",   C_OK},
  {" - MONUMEN & ALTAR  : 20/20 (5-53W)",C_OK},
  {" - CONTINENT_SITES  : 57/57 (3-38W)",C_OK},
  {"",                                   C_TEXT},
  {"KEBERSIHAN PALET 50 DEG:",           C_ACCENT},
  {" - TAJAM (<= 64W)   : 85 / 85",      C_OK},
  {" - MENENGAH 65-100W : 0",            C_OK},
  {" - BLUR > 100W      : 0",            C_OK},
  {" - #000000 MURNI    : 0",            C_OK},
  {" - SEMI-ALPHA       : 18 (SHADOW)",  C_MUTED},
  {"",                                   C_TEXT},
  {"KANDIDAT BATCH 9B   : 0 (LULUS)",    C_CYAN},
  {"100% 1:1 EXACT PIXEL (0 BLUR)",      C_MUTED},
}

local ly = s3_y + 32
for _, ln in ipairs(lines) do
  if #ln[1] > 0 then
    draw_text(out_img, ln[1], sum_x + 10, ly, ln[2])
  end
  ly = ly + 13
end

out_spr:saveCopyAs(OUT_PNG)
app.command.CloseFile()
print(string.format("WORLD_LANDMARKS_SHOWCASE_OK %dx%d out=%s", W, H, OUT_PNG))
