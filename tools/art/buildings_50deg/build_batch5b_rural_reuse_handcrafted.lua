-- Batch 5B Hand-Crafted 50° Ortogonal 4-Layer: swamp_hermit_hut & watermill (Pass 2 — Exact Zero-Gap Village Coordinates)
-- Jalankan via: /Applications/Aseprite.app/Contents/MacOS/aseprite -b --script tools/art/buildings_50deg/build_batch5b_rural_reuse_handcrafted.lua
-- 100% 1:1 kitbash komponen asli godot/assets/art/buildings/layered/ + piksel manual bersih (0 resize, 0 #000000, 0 semi-alpha).

local ROOT = "/Users/herlambang/Documents/legend-lumina"
local LAYERED = ROOT .. "/godot/assets/art/buildings/layered"
local SWAMP_DIR = ROOT .. "/godot/assets/art/swamp"
local MASTER_DIR = ROOT .. "/tools/art/buildings_50deg"
local PREV_DIR = ROOT .. "/docs/previews/buildings_50deg_batch5b"

local pc = app.pixelColor

local function load_png(path)
  local spr = app.open(path)
  if not spr then error("Cannot open: " .. path) end
  local img = Image(spr.width, spr.height, ColorMode.RGB)
  img:drawSprite(spr, 1, Point(0, 0))
  spr:close()
  return img
end

local C_OUT = pc.rgba(54, 5, 1, 255) -- #360501 Village warm dark outline

local function clean_color(c)
  local a = pc.rgbaA(c)
  if a < 128 then return 0 end
  local r, g, b = pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c)
  if r < 4 and g < 4 and b < 4 then return C_OUT end
  return pc.rgba(r, g, b, 255)
end

local function blit(dst, src, sx0, sy0, sw, sh, dx, dy, flip_x, mapper)
  for y = 0, sh - 1 do
    local sy = sy0 + y
    local ty = dy + y
    if sy >= 0 and sy < src.height and ty >= 0 and ty < dst.height then
      for x = 0, sw - 1 do
        local sx = sx0 + (flip_x and (sw - 1 - x) or x)
        local tx = dx + x
        if sx >= 0 and sx < src.width and tx >= 0 and tx < dst.width then
          local c = clean_color(src:getPixel(sx, sy))
          if c ~= 0 then
            if mapper then c = mapper(c, sx, sy, tx, ty) end
            if c ~= 0 then dst:drawPixel(tx, ty, c) end
          end
        end
      end
    end
  end
end

local function px(img, x, y, c)
  if x >= 0 and x < img.width and y >= 0 and y < img.height then
    img:drawPixel(x, y, c)
  end
end

local function rect(img, x0, y0, w, h, c)
  for y = y0, y0 + h - 1 do
    for x = x0, x0 + w - 1 do px(img, x, y, c) end
  end
end

local function count_colors(img)
  local seen = {}
  local n = 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local c = img:getPixel(x, y)
      if pc.rgbaA(c) > 0 then
        local k = pc.rgbaR(c) * 65536 + pc.rgbaG(c) * 256 + pc.rgbaB(c)
        if not seen[k] then seen[k] = true; n = n + 1 end
      end
    end
  end
  return n
end

local function composite_4(pf, bd, fr, rf)
  local out = Image(bd.width, bd.height, ColorMode.RGB)
  blit(out, pf, 0, 0, pf.width, pf.height, 0, 0)
  blit(out, bd, 0, 0, bd.width, bd.height, 0, 0)
  blit(out, fr, 0, 0, fr.width, fr.height, 0, 0)
  blit(out, rf, 0, 0, rf.width, rf.height, 0, 0)
  return out
end

local function save_img(img, path)
  local s = Sprite(img.width, img.height, ColorMode.RGB)
  s.cels[1].image:drawImage(img, Point(0, 0))
  s:saveCopyAs(path)
  s:close()
end

local function save_master_ase(pf, bd, fr, rf, path)
  local s = Sprite(bd.width, bd.height, ColorMode.RGB)
  local l1 = s.layers[1]; l1.name = "PorchFloor"
  s.cels[1].image:drawImage(pf, Point(0, 0))
  local l2 = s:newLayer(); l2.name = "Body"
  s:newCel(l2, 1, bd, Point(0, 0))
  local l3 = s:newLayer(); l3.name = "FrontRailing"
  s:newCel(l3, 1, fr, Point(0, 0))
  local l4 = s:newLayer(); l4.name = "Roof"
  s:newCel(l4, 1, rf, Point(0, 0))
  s:saveCopyAs(path)
  s:close()
end

local function save_4layers_sheet(pf, bd, fr, rf, out_path)
  local w, h = bd.width, bd.height
  local pad = 12
  local comp = composite_4(pf, bd, fr, rf)
  local sheet = Image(w * 5 + pad * 6, h + pad * 2, ColorMode.RGB)
  local bg1, bg2 = pc.rgba(104, 152, 74, 255), pc.rgba(96, 142, 68, 255)
  for y = 0, sheet.height - 1, 16 do
    for x = 0, sheet.width - 1, 16 do
      local ch = ((math.floor(x / 16) + math.floor(y / 16)) % 2 == 0)
      rect(sheet, x, y, math.min(16, sheet.width - x), math.min(16, sheet.height - y), ch and bg1 or bg2)
    end
  end
  for i, im in ipairs({ pf, bd, fr, rf, comp }) do
    blit(sheet, im, 0, 0, w, h, pad + (i - 1) * (w + pad), pad)
  end
  save_img(sheet, out_path)
end

-- Load 1:1 Village & layered sources
local cot_pf = load_png(LAYERED .. "/house_cottage_porch_floor.png")
local cot_bd = load_png(LAYERED .. "/house_cottage_body.png")
local cot_fr = load_png(LAYERED .. "/house_cottage_front_railing.png")
local cot_rf = load_png(LAYERED .. "/house_cottage_roof.png")

local arka_pf = load_png(LAYERED .. "/house_arka_porch_floor.png")
local arka_bd = load_png(LAYERED .. "/house_arka_body.png")
local arka_fr = load_png(LAYERED .. "/house_arka_front_railing.png")
local arka_rf = load_png(LAYERED .. "/house_arka_roof.png")

local wrh_bd  = load_png(LAYERED .. "/kbw_warehouse_body.png")

-- Discrete Village + Swamp + Watermill palette
local C_WOOD_D   = pc.rgba(103, 56, 39, 255)
local C_WOOD_M   = pc.rgba(157, 85, 50, 255)
local C_WOOD_L   = pc.rgba(178, 122, 82, 255)
local C_WOOD_HI  = pc.rgba(212, 162, 114, 255)

local C_SW_WOOD_D  = pc.rgba(86, 58, 40, 255)
local C_SW_WOOD_M  = pc.rgba(122, 88, 58, 255)
local C_SW_WOOD_L  = pc.rgba(156, 118, 80, 255)

local C_MOSS_D   = pc.rgba(54, 92, 42, 255)
local C_MOSS_M   = pc.rgba(84, 132, 56, 255)
local C_MOSS_L   = pc.rgba(124, 170, 76, 255)

local C_STN_D    = pc.rgba(96, 92, 88, 255)
local C_STN_M    = pc.rgba(136, 132, 124, 255)
local C_STN_L    = pc.rgba(176, 172, 162, 255)

local C_WAT_D    = pc.rgba(54, 110, 158, 255)
local C_WAT_M    = pc.rgba(80, 146, 196, 255)
local C_WAT_L    = pc.rgba(124, 192, 230, 255)
local C_FOAM     = pc.rgba(232, 246, 252, 255)

local C_IRON_D   = pc.rgba(64, 68, 78, 255)
local C_IRON_L   = pc.rgba(132, 140, 152, 255)

local C_SACK_D   = pc.rgba(164, 132, 88, 255)
local C_SACK_M   = pc.rgba(206, 174, 124, 255)
local C_SACK_L   = pc.rgba(234, 210, 164, 255)

local C_GLASS_D  = pc.rgba(44, 85, 110, 255)
local C_GLASS_M  = pc.rgba(66, 134, 166, 255)
local C_GLASS_L  = pc.rgba(104, 180, 204, 255)
local C_GLASS_HI = pc.rgba(146, 204, 216, 255)

local C_LAN_GLOW = pc.rgba(255, 226, 132, 255)
local C_LAN_CORE = pc.rgba(255, 248, 212, 255)

local function swamp_shingle_map(c)
  local r, g, b = pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c)
  if r > 125 and (r - b) > 55 and g < 150 then
    if r >= 205 then return pc.rgba(176, 136, 84, 255)
    elseif r >= 175 then return pc.rgba(148, 112, 68, 255)
    elseif r >= 148 then return pc.rgba(120, 90, 54, 255)
    else return pc.rgba(94, 68, 42, 255) end
  end
  return c
end

-- Helper: crisp organic stepped-pixel moss patch hugging roof tile seams (zero smooth ellipse discs!)
local function draw_pixel_moss(img, x0, y0, spans)
  -- spans = array of {dx, w, shade} per row (1=light, 2=mid, 3=dark)
  for r, sp in ipairs(spans) do
    local y = y0 + r - 1
    local sx = x0 + sp[1]
    local sw = sp[2]
    -- Crisp 1px outline around each span
    px(img, sx - 1, y, C_OUT)
    px(img, sx + sw, y, C_OUT)
    for i = 0, sw - 1 do
      local col = (sp[3] == 1) and C_MOSS_L or ((sp[3] == 2) and C_MOSS_M or C_MOSS_D)
      if i == sw - 1 and sp[3] == 1 then col = C_MOSS_M end
      px(img, sx + i, y, col)
    end
  end
  -- Top & bottom outline
  local first = spans[1]
  for i = 0, first[2] - 1 do px(img, x0 + first[1] + i, y0 - 1, C_OUT) end
  local last = spans[#spans]
  for i = 0, last[2] - 1 do px(img, x0 + last[1] + i, y0 + #spans, C_OUT) end
end

-- =========================================================================
-- 1. SWAMP HERMIT HUT (204x236, 4-Layer LayeredBuilding, 0-gap Village stack!)
-- =========================================================================
local function build_swamp_hermit_hut()
  local W, H = 204, 236
  local pf = Image(W, H, ColorMode.RGB)
  local bd = Image(W, H, ColorMode.RGB)
  local fr = Image(W, H, ColorMode.RGB)
  local rf = Image(W, H, ColorMode.RGB)

  -- --- A. PorchFloor (deck y=184..202, stilts y=202..228, stairs y=198..235) ---
  -- Copy intact Village wooden deck planks from cot_pf (inside corner posts, 0 left stub!)
  blit(pf, cot_pf, 20, 186, 162, 18, 20, 184)
  -- Solid wooden deck fascia beam (x=12..191, y=200..205)
  rect(pf, 12, 200, 180, 6, C_OUT)
  rect(pf, 13, 201, 178, 2, C_SW_WOOD_L)
  rect(pf, 13, 203, 178, 2, C_SW_WOOD_D)

  -- 4 sturdy wooden stilt pilings + mossy river-stone footings (y=205..228)
  for _, sx in ipairs({ 18, 62, 134, 178 }) do
    rect(pf, sx, 205, 8, 20, C_OUT)
    rect(pf, sx + 1, 206, 2, 18, C_SW_WOOD_L)
    rect(pf, sx + 3, 206, 2, 18, C_SW_WOOD_M)
    rect(pf, sx + 5, 206, 2, 18, C_SW_WOOD_D)
    -- Mossy stone footing block (y=221..229)
    rect(pf, sx - 2, 221, 12, 8, C_OUT)
    rect(pf, sx - 1, 222, 10, 3, C_STN_L)
    rect(pf, sx - 1, 225, 10, 3, C_STN_D)
    rect(pf, sx, 222, 5, 2, C_MOSS_M)
    px(pf, sx + 1, 222, C_MOSS_L)
  end

  -- Diagonal timber X-bracing between outer & inner stilts
  local function draw_brace(x0, y0, x1, y1)
    local steps = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
    for i = 0, steps do
      local bx = math.floor(x0 + (x1 - x0) * i / steps + 0.5)
      local by = math.floor(y0 + (y1 - y0) * i / steps + 0.5)
      rect(pf, bx, by - 1, 3, 4, C_OUT)
      rect(pf, bx + 1, by, 1, 2, C_SW_WOOD_M)
    end
  end
  draw_brace(25, 207, 61, 221)
  draw_brace(25, 221, 61, 207)
  draw_brace(141, 207, 177, 221)
  draw_brace(141, 221, 177, 207)

  -- Centered wooden stairs descending from stilt deck (x=76..127, y=199..235)
  rect(pf, 75, 199, 54, 36, C_OUT)
  rect(pf, 76, 200, 4, 34, C_SW_WOOD_M); rect(pf, 76, 200, 2, 34, C_SW_WOOD_L)
  rect(pf, 124, 200, 4, 34, C_SW_WOOD_M); rect(pf, 124, 200, 2, 34, C_SW_WOOD_L)
  for s = 0, 3 do
    local sy = 201 + s * 8
    rect(pf, 80, sy, 44, 1, C_OUT)
    rect(pf, 80, sy + 1, 44, 4, C_WOOD_L)
    rect(pf, 80, sy + 1, 44, 1, C_WOOD_HI)
    rect(pf, 80, sy + 5, 44, 2, C_WOOD_D)
    px(pf, 94, sy + 2, C_WOOD_D); px(pf, 110, sy + 3, C_WOOD_D)
  end

  -- --- B. Body (exact 0-gap Village height y=137..188 from cot_bd y=140..191!) ---
  -- Left outer timber wall + shuttered flowerbox window (cot_bd x=11..90 -> dx=12, dy=137)
  blit(bd, cot_bd, 11, 140, 72, 51, 12, 137)
  -- Centered wooden plank door (cot_bd x=106..156 -> dx=77, dy=137)
  blit(bd, cot_bd, 106, 140, 50, 51, 77, 137)
  -- Right shuttered flowerbox window (exact 1:1 mirror of left wall! cot_bd x=11..83 flipped -> dx=120, dy=137)
  blit(bd, cot_bd, 11, 140, 72, 51, 120, 137, true)
  -- Clean timber framing posts flanking the centered door (x=76..81 & x=122..127)
  for _, px0 in ipairs({ 76, 122 }) do
    rect(bd, px0, 137, 6, 51, C_OUT)
    rect(bd, px0 + 1, 138, 2, 49, C_WOOD_L)
    rect(bd, px0 + 3, 138, 2, 49, C_WOOD_D)
  end
  -- Warm glowing hermit lantern hanging right of the door (x=122..129, y=148..162)
  rect(bd, 123, 146, 6, 2, C_OUT)
  rect(bd, 122, 148, 8, 12, C_OUT)
  rect(bd, 123, 149, 6, 2, C_IRON_L)
  rect(bd, 123, 151, 6, 6, C_LAN_GLOW)
  rect(bd, 124, 152, 4, 4, C_LAN_CORE)
  rect(bd, 123, 157, 6, 2, C_IRON_D)
  -- Hanging dried swamp herb bundle left of door (x=73..78, y=148..160)
  rect(bd, 73, 148, 5, 12, C_OUT)
  rect(bd, 74, 149, 3, 2, C_SACK_L)
  rect(bd, 74, 151, 3, 8, C_MOSS_M)
  px(bd, 74, 153, C_MOSS_L); px(bd, 76, 156, C_MOSS_D)
  -- Subtle organic draping moss tendrils along top eave line (y=138..144)
  for _, mx in ipairs({ 22, 62, 116, 168 }) do
    rect(bd, mx, 138, 8, 3, C_OUT)
    rect(bd, mx + 1, 138, 6, 2, C_MOSS_L)
    rect(bd, mx + 2, 141, 2, 3, C_OUT); px(bd, mx + 2, 141, C_MOSS_M)
  end

  -- --- C. FrontRailing: 1:1 Village cottage balustrade split cleanly at stairs (x=76..127), ZERO double posts! ---
  -- Left section: cot_fr x=20..82 (62px wide: corner post + rail + inner stair post) -> dx=14, dy=171
  blit(fr, cot_fr, 20, 184, 56, 35, 14, 171)
  blit(fr, cot_fr, 156, 184, 8, 35, 69, 171) -- crisp inner stair post x=69..76
  -- Exact symmetrical right section: inner stair post x=127..134 + rail + right corner post x=135..190
  blit(fr, cot_fr, 156, 184, 8, 35, 127, 171)
  blit(fr, cot_fr, 20, 184, 56, 35, 134, 171, true)

  -- --- D. Roof: 1:1 intact Village cottage roof (sy=1..143 -> dy=-1, eave at y=141!) remapped to weathered cedar-moss ---
  blit(rf, cot_rf, 0, 1, 200, 142, 2, 0, false, swamp_shingle_map)
  -- Crisp stepped-pixel moss patches hugging shingle seams & chimney base (no oval blobs!)
  draw_pixel_moss(rf, 108, 92, { {2,10,1}, {0,16,1}, {1,19,2}, {3,15,2}, {6,9,3} })
  draw_pixel_moss(rf, 146, 54, { {3,8,1}, {1,12,1}, {0,14,2}, {2,10,3} })
  draw_pixel_moss(rf, 24, 58,  { {1,7,1}, {0,10,2}, {2,7,3} })
  draw_pixel_moss(rf, 66, 78,  { {0,6,1}, {1,8,2}, {2,5,3} })
  draw_pixel_moss(rf, 136, 26, { {1,10,1}, {0,12,2}, {2,8,3} })

  save_img(pf, LAYERED .. "/swamp_hermit_hut_porch_floor.png")
  save_img(bd, LAYERED .. "/swamp_hermit_hut_body.png")
  save_img(fr, LAYERED .. "/swamp_hermit_hut_front_railing.png")
  save_img(rf, LAYERED .. "/swamp_hermit_hut_roof.png")

  local comp = composite_4(pf, bd, fr, rf)
  save_img(comp, SWAMP_DIR .. "/swamp_hermit_hut.png")
  save_img(pf, SWAMP_DIR .. "/swamp_hermit_hut_porch_floor.png")
  save_img(bd, SWAMP_DIR .. "/swamp_hermit_hut_body.png")
  save_img(fr, SWAMP_DIR .. "/swamp_hermit_hut_front_railing.png")
  save_img(rf, SWAMP_DIR .. "/swamp_hermit_hut_roof.png")

  save_master_ase(pf, bd, fr, rf, MASTER_DIR .. "/swamp_hermit_hut.aseprite")
  save_4layers_sheet(pf, bd, fr, rf, PREV_DIR .. "/swamp_hermit_hut_4layers.png")

  return {
    id = "swamp_hermit_hut", w = W, h = H, comp = comp,
    c_all = count_colors(comp),
    c_pf = count_colors(pf), c_bd = count_colors(bd), c_fr = count_colors(fr), c_rf = count_colors(rf)
  }
end

-- =========================================================================
-- 2. WATERMILL (256x236, 4-Layer LayeredBuilding, 0-gap Village stack!)
-- =========================================================================
local function build_watermill()
  local W, H = 256, 236
  local pf = Image(W, H, ColorMode.RGB)
  local bd = Image(W, H, ColorMode.RGB)
  local fr = Image(W, H, ColorMode.RGB)
  local rf = Image(W, H, ColorMode.RGB)

  -- --- A. PorchFloor: Village oak deck (y=188..204) + stone foundation plinth (y=204..216) + river channel ---
  -- Clean oak plank deck from cot_pf (inside corner posts, 0 left stub!)
  blit(pf, cot_pf, 20, 186, 162, 16, 20, 188)
  -- Clean Village stone foundation plinth under deck (x=14..189, y=204..217)
  rect(pf, 14, 204, 176, 14, C_OUT)
  for bx = 15, 184, 12 do
    local bw = math.min(11, 189 - bx)
    rect(pf, bx, 205, bw, 5, C_STN_L)
    rect(pf, bx, 210, bw, 5, C_STN_M)
    rect(pf, bx, 215, bw, 2, C_STN_D)
    px(pf, bx + bw - 1, 205, C_STN_D)
  end
  -- Centered 4-step stone mill stairs (x=76..127, y=202..234)
  rect(pf, 75, 202, 54, 33, C_OUT)
  for s = 0, 3 do
    local sy = 204 + s * 8
    rect(pf, 77, sy, 50, 4, C_STN_L)
    rect(pf, 77, sy + 4, 50, 3, C_STN_M)
    rect(pf, 77, sy + 7, 50, 1, C_OUT)
    px(pf, 93, sy + 1, C_STN_D); px(pf, 111, sy + 2, C_STN_D)
  end

  -- River millrace channel on right (x=190..252, y=190..232)
  rect(pf, 190, 190, 62, 42, C_OUT)
  rect(pf, 191, 191, 60, 4, C_STN_M)
  rect(pf, 192, 195, 56, 35, C_WAT_M)
  rect(pf, 192, 195, 56, 8, C_WAT_D)
  rect(pf, 194, 208, 52, 16, C_WAT_L)
  for _, fm in ipairs({ {198,203,14}, {220,206,18}, {204,214,22}, {226,218,16}, {198,223,18}, {222,225,18} }) do
    rect(pf, fm[1], fm[2], fm[3], 2, C_FOAM)
    rect(pf, fm[1] + 2, fm[2] + 2, fm[3] - 4, 1, C_WAT_L)
  end
  -- Outer stone curb trim along right bank
  rect(pf, 246, 191, 5, 40, C_STN_L)
  rect(pf, 249, 191, 2, 40, C_STN_D)

  -- --- B. Body: Exact 0-gap Village wall stack (y=138..194) + stone wheel pier + 50° Wooden Waterwheel! ---
  -- 1. Left section (x=12..78): 100% intact 1:1 cot_bd left wall + shuttered flowerbox window!
  blit(bd, cot_bd, 11, 140, 72, 51, 12, 138)
  -- Lower river-stone plinth band under left window (y=181..194)
  for tx = 14, 72, 5 do
    local sx = ((math.floor(tx / 5) % 2) == 0) and 15 or 41
    blit(bd, wrh_bd, sx, 112, 5, 13, tx, 181)
  end
  rect(bd, 12, 180, 65, 2, C_OUT)
  rect(bd, 12, 193, 180, 2, C_OUT)

  -- 2. Center mill double door (x=76..128): 100% intact 1:1 house_arka double wooden door!
  -- Backfill warm cream plaster above/around door frame first
  blit(bd, cot_bd, 82, 140, 12, 51, 76, 138)
  blit(bd, cot_bd, 82, 140, 12, 51, 116, 138)
  blit(bd, arka_bd, 118, 166, 48, 54, 78, 140)

  -- 3. Right wheel-bearing river-stone pier (x=128..191, y=138..194): pure 1:1 kbw_warehouse masonry!
  rect(bd, 128, 138, 64, 56, C_OUT)
  for tx = 130, 185, 5 do
    local sx = ((math.floor(tx / 5) % 2) == 0) and 15 or 41
    blit(bd, wrh_bd, sx, 76, 5, 55, tx, 139)
  end
  rect(bd, 190, 138, 2, 56, C_OUT)

  -- Crisp arched Village blue window set cleanly into the stone pier (x=148..170, y=148..172)
  rect(bd, 148, 148, 22, 24, C_OUT)
  rect(bd, 149, 149, 20, 22, C_WOOD_M)
  rect(bd, 151, 151, 16, 18, C_OUT)
  rect(bd, 152, 152, 14, 16, C_GLASS_M)
  rect(bd, 152, 152, 6, 7, C_GLASS_L); px(bd, 153, 153, C_GLASS_HI); px(bd, 154, 153, C_GLASS_HI)
  rect(bd, 160, 152, 6, 7, C_GLASS_L); px(bd, 161, 153, C_GLASS_HI)
  rect(bd, 152, 161, 6, 7, C_GLASS_D); rect(bd, 160, 161, 6, 7, C_GLASS_D)
  rect(bd, 158, 152, 2, 16, C_WOOD_D) -- center mullion
  rect(bd, 152, 159, 14, 2, C_WOOD_D) -- horizontal muntin
  -- Stone windowsill
  rect(bd, 147, 171, 24, 4, C_OUT); rect(bd, 148, 172, 22, 2, C_STN_L)

  -- Timber framing posts flanking the double mill door (x=74..79 & x=125..130)
  for _, px0 in ipairs({ 74, 125 }) do
    rect(bd, px0, 138, 6, 56, C_OUT)
    rect(bd, px0 + 1, 139, 2, 54, C_WOOD_L)
    rect(bd, px0 + 3, 139, 2, 54, C_WOOD_D)
  end

  -- 4. Overhead wooden millrace water flume (x=190..234, y=132..141) feeding water onto wheel
  rect(bd, 190, 132, 44, 10, C_OUT)
  rect(bd, 191, 133, 42, 3, C_WAT_L)
  rect(bd, 191, 136, 42, 2, C_WAT_M)
  rect(bd, 191, 138, 42, 3, C_WOOD_M)
  rect(bd, 218, 140, 11, 14, C_WAT_L)
  rect(bd, 220, 140, 7, 13, C_FOAM)

  -- 5. Hand-crafted 50° Orthogonal Wooden Waterwheel (wcx=222, wcy=178, dipping directly into river!)
  local wcx, wcy = 222, 178
  local rx_out, ry_out = 21, 34
  local rx_in, ry_in   = 14, 26

  local function draw_wheel_rim(cx, cy, rox, roy, rix, riy, col_fill, col_hi)
    for dy = -roy - 1, roy + 1 do
      for dx = -rox - 1, rox + 1 do
        local d_out = (dx * dx) / (rox * rox) + (dy * dy) / (roy * roy)
        local d_in  = (dx * dx) / (rix * rix) + (dy * dy) / (riy * riy)
        if d_out <= 1.0 and d_in >= 1.0 then
          px(bd, cx + dx, cy + dy, (dy < -roy * 0.3) and col_hi or col_fill)
        elseif (d_out <= 1.13 and d_out > 1.0) or (d_in < 1.0 and d_in >= 0.85) then
          px(bd, cx + dx, cy + dy, C_OUT)
        end
      end
    end
  end

  -- Back rim (3D wheel width)
  draw_wheel_rim(wcx - 7, wcy, rx_out, ry_out, rx_in, ry_in, C_WOOD_D, C_WOOD_M)

  -- 10 horizontal oak paddle buckets
  for k = 0, 9 do
    local ang = (k / 10.0) * math.pi * 2.0
    local px1 = math.floor(wcx + math.cos(ang) * (rx_out - 2) + 0.5)
    local py1 = math.floor(wcy + math.sin(ang) * (ry_out - 2) + 0.5)
    rect(bd, px1 - 9, py1 - 2, 11, 5, C_OUT)
    rect(bd, px1 - 8, py1 - 1, 9, 2, C_WOOD_L)
    rect(bd, px1 - 8, py1 + 1, 9, 1, C_WOOD_D)
    if py1 > wcy - 6 then
      rect(bd, px1 - 6, py1, 5, 1, C_WAT_L)
      if py1 > wcy + 14 then px(bd, px1 - 4, py1 + 1, C_FOAM) end
    end
  end

  -- 8 radial spokes
  for k = 0, 7 do
    local ang = (k / 8.0) * math.pi * 2.0
    local sx1 = math.floor(wcx + math.cos(ang) * (rx_in + 1) + 0.5)
    local sy1 = math.floor(wcy + math.sin(ang) * (ry_in + 1) + 0.5)
    local steps = math.max(math.abs(sx1 - wcx), math.abs(sy1 - wcy))
    for i = 0, steps do
      local bx = math.floor(wcx + (sx1 - wcx) * i / steps + 0.5)
      local by = math.floor(wcy + (sy1 - wcy) * i / steps + 0.5)
      rect(bd, bx - 1, by - 1, 3, 3, C_OUT)
      px(bd, bx, by, C_WOOD_M)
    end
  end

  -- Front rim
  draw_wheel_rim(wcx, wcy, rx_out, ry_out, rx_in, ry_in, C_WOOD_M, C_WOOD_HI)

  -- Heavy timber axle shaft & iron hub collar
  rect(bd, 188, wcy - 4, 34, 9, C_OUT)
  rect(bd, 189, wcy - 3, 32, 3, C_WOOD_L)
  rect(bd, 189, wcy, 32, 4, C_WOOD_D)
  rect(bd, 189, wcy - 5, 4, 11, C_OUT); rect(bd, 190, wcy - 4, 2, 9, C_IRON_L)
  rect(bd, wcx - 5, wcy - 6, 11, 13, C_OUT)
  rect(bd, wcx - 4, wcy - 5, 9, 11, C_IRON_D)
  rect(bd, wcx - 3, wcy - 4, 7, 5, C_IRON_L)
  rect(bd, wcx - 1, wcy - 1, 3, 3, C_OUT)

  -- Sparkling splash crest at bottom of wheel
  rect(bd, 200, 208, 42, 6, C_WAT_L)
  rect(bd, 204, 209, 34, 4, C_FOAM)
  rect(bd, 198, 212, 10, 3, C_FOAM)
  rect(bd, 234, 211, 10, 3, C_FOAM)

  -- --- C. FrontRailing: 1:1 Village balustrade flanking stairs (ZERO double posts!) + 2 tied flour sacks ---
  blit(fr, cot_fr, 20, 184, 56, 35, 14, 175)
  blit(fr, cot_fr, 156, 184, 8, 35, 69, 175)
  blit(fr, cot_fr, 156, 184, 8, 35, 127, 175)
  blit(fr, cot_fr, 20, 184, 56, 35, 134, 175, true)

  local function draw_sack(img, sx, sy)
    rect(img, sx + 2, sy, 8, 3, C_OUT)
    rect(img, sx + 3, sy + 1, 6, 2, C_SACK_L)
    rect(img, sx + 1, sy + 3, 10, 2, C_OUT)
    rect(img, sx + 2, sy + 3, 8, 1, C_WOOD_D)
    rect(img, sx, sy + 5, 12, 12, C_OUT)
    rect(img, sx + 1, sy + 6, 10, 10, C_SACK_M)
    rect(img, sx + 2, sy + 6, 5, 4, C_SACK_L)
    rect(img, sx + 1, sy + 13, 10, 3, C_SACK_D)
  end
  draw_sack(fr, 44, 186)
  draw_sack(fr, 54, 189)

  -- --- D. Roof: 1:1 intact Village terracotta roof (sy=1..143 -> dy=0, eave at y=141!) + wheelhouse annex eave ---
  blit(rf, cot_rf, 0, 1, 200, 142, 2, 0)
  -- Protective terracotta wheelhouse eave right above flume & wheel (x=194..238, y=96..136)
  blit(rf, cot_rf, 106, 98, 44, 42, 194, 96)
  rect(rf, 194, 94, 45, 4, C_OUT)
  rect(rf, 195, 95, 43, 2, C_WOOD_L)
  rect(rf, 236, 96, 4, 42, C_OUT)
  rect(rf, 237, 97, 2, 40, C_WOOD_M)

  save_img(pf, LAYERED .. "/watermill_porch_floor.png")
  save_img(bd, LAYERED .. "/watermill_body.png")
  save_img(fr, LAYERED .. "/watermill_front_railing.png")
  save_img(rf, LAYERED .. "/watermill_roof.png")
  save_master_ase(pf, bd, fr, rf, MASTER_DIR .. "/watermill.aseprite")
  save_4layers_sheet(pf, bd, fr, rf, PREV_DIR .. "/watermill_4layers.png")

  local comp = composite_4(pf, bd, fr, rf)
  return {
    id = "watermill", w = W, h = H, comp = comp,
    c_all = count_colors(comp),
    c_pf = count_colors(pf), c_bd = count_colors(bd), c_fr = count_colors(fr), c_rf = count_colors(rf)
  }
end

local b_swamp = build_swamp_hermit_hut()
local b_mill  = build_watermill()

-- Bukti #1: 1:1 Side-by-Side Comparison vs Village
local arka_comp = composite_4(arka_pf, arka_bd, arka_fr, arka_rf)
local cot_comp  = composite_4(cot_pf, cot_bd, cot_fr, cot_rf)

local items = {
  { img = arka_comp, w = arka_comp.width, h = arka_comp.height },
  { img = cot_comp,  w = cot_comp.width,  h = cot_comp.height },
  { img = b_swamp.comp, w = b_swamp.w, h = b_swamp.h },
  { img = b_mill.comp,  w = b_mill.w,  h = b_mill.h },
}

local gap, pad = 20, 18
local cmp_w, cmp_h = pad * 2, 0
for i, it in ipairs(items) do
  cmp_w = cmp_w + it.w
  if i < #items then cmp_w = cmp_w + gap end
  if it.h > cmp_h then cmp_h = it.h end
end
cmp_h = cmp_h + pad * 2

local cmp = Image(cmp_w, cmp_h, ColorMode.RGB)
local bg1, bg2 = pc.rgba(107, 158, 75, 255), pc.rgba(98, 146, 68, 255)
for y = 0, cmp_h - 1, 16 do
  for x = 0, cmp_w - 1, 16 do
    local ch = ((math.floor(x / 16) + math.floor(y / 16)) % 2 == 0)
    rect(cmp, x, y, math.min(16, cmp_w - x), math.min(16, cmp_h - y), ch and bg1 or bg2)
  end
end
local floor_y = cmp_h - pad
rect(cmp, 0, floor_y, cmp_w, 2, pc.rgba(68, 104, 46, 255))
local cx = pad
for _, it in ipairs(items) do
  blit(cmp, it.img, 0, 0, it.w, it.h, cx, floor_y - it.h)
  cx = cx + it.w + gap
end
save_img(cmp, PREV_DIR .. "/comparison_1to1_vs_village.png")

-- Bukti #3: Color Audit report
local f = assert(io.open(PREV_DIR .. "/color_audit_batch5b.txt", "w"))
f:write("=== AUDIT WARNA DISKRIT BATCH 5B (SWAMP HERMIT HUT & WATERMILL) ===\n")
f:write(string.format("house_arka (patokan)   : %dx%d | %d warna\n", arka_comp.width, arka_comp.height, count_colors(arka_comp)))
f:write(string.format("house_cottage (patokan): %dx%d | %d warna\n", cot_comp.width, cot_comp.height, count_colors(cot_comp)))
for _, b in ipairs({ b_swamp, b_mill }) do
  f:write(string.format("%-22s : %dx%d | %d warna (PF=%d BD=%d FR=%d RF=%d)\n",
    b.id, b.w, b.h, b.c_all, b.c_pf, b.c_bd, b.c_fr, b.c_rf))
end
f:close()

print(string.format("BATCH5B_PASS2_DONE swamp=%dw mill=%dw", b_swamp.c_all, b_mill.c_all))
