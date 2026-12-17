-- build_biome_forage_assets.lua
-- Pembuat 5 Ikon Tas (24x24) & 5 Sprite Bahan Petik Dunia (20x18) Bioma Alami Benua Lumina
-- Murni Aseprite Lua (0 .py), margin aman >= 1 px agar outline 100% utuh & tajam.

local ROOT = "/Users/herlambang/Documents/legend-lumina"
local SRC_DIR = ROOT .. "/tools/art/forage"
local UI_DIR = ROOT .. "/godot/assets/art/ui"
local NAT_DIR = ROOT .. "/godot/assets/art/nature"

local function hexColor(h)
  h = h:gsub("#", "")
  local r = tonumber(h:sub(1, 2), 16)
  local g = tonumber(h:sub(3, 4), 16)
  local b = tonumber(h:sub(5, 6), 16)
  local a = #h >= 8 and tonumber(h:sub(7, 8), 16) or 255
  return Color{ r = r, g = g, b = b, a = a }
end

local function buildFromGrid(w, h, grid, palette, asePath, pngPath, autoOutlineHex)
  local spr = Sprite(w, h, ColorMode.RGB)
  local img = spr.cels[1].image
  img:clear()

  local cmap = {}
  for k, v in pairs(palette) do
    cmap[k] = hexColor(v)
  end

  for y = 1, math.min(h, #grid) do
    local row = grid[y]
    for x = 1, math.min(w, #row) do
      local ch = row:sub(x, x)
      local col = cmap[ch]
      if col then
        img:drawPixel(x - 1, y - 1, col)
      end
    end
  end

  if autoOutlineHex then
    local ocol = hexColor(autoOutlineHex)
    local outImg = Image(img)
    local dirs = { {-1, 0}, {1, 0}, {0, -1}, {0, 1} }
    for y = 0, h - 1 do
      for x = 0, w - 1 do
        if app.pixelColor.rgbaA(img:getPixel(x, y)) == 0 then
          local touch = false
          for _, d in ipairs(dirs) do
            local nx, ny = x + d[1], y + d[2]
            if nx >= 0 and nx < w and ny >= 0 and ny < h then
              if app.pixelColor.rgbaA(img:getPixel(nx, ny)) > 0 then
                touch = true
                break
              end
            end
          end
          if touch then
            outImg:drawPixel(x, y, ocol)
          end
        end
      end
    end
    spr.cels[1].image = outImg
  end

  spr:saveCopyAs(asePath)
  spr:saveCopyAs(pngPath)
  spr:close()
end

-- =========================================================================
-- 1. IKON TAS 24x24: wild_berry (Beri Liar Hutan — bayangan beri marun k, bukan hijau!)
-- =========================================================================
local ic_wild_berry = {
  "........................",
  "........................",
  "...........tt...........",
  "..........tt............",
  "......gg..t..gg.........",
  "....ggGGgtgGGgg.........",
  "...gGGllGGllGGgg........",
  "....gddGGGgGddgg........",
  "......ddG.Gdd...........",
  "........t.t.............",
  "......rrR.Rrr...........",
  ".....rRhRRhRr...........",
  "....rRRRRRRRRr..rr......",
  "....rRRkRRRkRr.rRhrr....",
  "....rrkkrrkkrr.rRRRRr...",
  ".....rr....rr..rRRkRr...",
  ".......rrrr....rrkkrr...",
  "......rRhRRr....rrrr....",
  ".....rRRRRRRr...........",
  ".....rRRkkRRr...........",
  "......rrkkrr............",
  ".......rrrr.............",
  "........................",
  "........................",
}
buildFromGrid(24, 24, ic_wild_berry, {
  t = "#6b4426",
  g = "#2f6b2e",
  G = "#4fa13f",
  l = "#8ad45b",
  d = "#214b22",
  r = "#941e35",
  R = "#df354f",
  k = "#621123",
  h = "#ffa6b8",
}, SRC_DIR .. "/ic_item_wild_berry.aseprite", UI_DIR .. "/ic_item_wild_berry.png", "#2c170f")

-- =========================================================================
-- 2. IKON TAS 24x24: forest_mushroom (Jamur Rimba)
-- =========================================================================
local ic_forest_mushroom = {
  "........................",
  "........................",
  ".........cccc...........",
  ".......ccCCCCcc.........",
  ".....ccCspCCCpCcc.......",
  "....cCCsppCCCCCCcc......",
  "...cCCCCCCCspCCCCc......",
  "..cCCCCpCCCppCCCCCc.....",
  "..cCCCppCCCCCCCCCCc.....",
  "..cddddCCCCCCCCdddc.....",
  "...ddbbbbbbbbbbddd......",
  ".....bbssssssbb.........",
  ".......sSSSSs....cc.....",
  ".......sSmmSs..ccCCcc...",
  ".......sSmmSs.cCCpCCCc..",
  ".......sSmmSs.cCCddCCc..",
  "......ssSmmSss.dbbbbd...",
  "......sSSmmSSs..sSSs....",
  "......sSSmmSSs..smSs....",
  "......ssmmmmss..smms....",
  ".......ssssss...ssss....",
  "........................",
  "........................",
  "........................",
}
buildFromGrid(24, 24, ic_forest_mushroom, {
  c = "#8a4b26",
  C = "#c8763b",
  p = "#f4dcac",
  s = "#e8d2ad",
  S = "#f7ead0",
  m = "#c7a882",
  d = "#633219",
  b = "#9e7d5d",
}, SRC_DIR .. "/ic_item_forest_mushroom.aseprite", UI_DIR .. "/ic_item_forest_mushroom.png", "#2c170f")

-- =========================================================================
-- 3. IKON TAS 24x24: river_mint (Daun Mint Sungai)
-- =========================================================================
local ic_river_mint = {
  "........................",
  "........................",
  "............gg..........",
  "...........gGGg.........",
  "..........gGllGg........",
  ".....gg...gGGlGg........",
  "....gGGg..gGGddg..gg....",
  "...gGllGg..gGdg..gGGg...",
  "...gGGllGg..gd..gGllGg..",
  "....gGGdGg..g..gGGlGGg..",
  ".....gddGg..g.gGGdGGg...",
  ".......ggG.gg.gddGGg....",
  ".........ggGg.gddg......",
  "......bb..gGg..gg.......",
  ".....bWWb.gG............",
  ".....bBBb.gG..gg........",
  "......bb.ggGggGGg.......",
  "........gGGgGllGGg......",
  ".......gGGg.gGdGGg......",
  ".......gg...ggddg.......",
  "......gg......gg........",
  ".....gg.................",
  "........................",
  "........................",
}
buildFromGrid(24, 24, ic_river_mint, {
  g = "#256d45",
  G = "#43a867",
  l = "#8be090",
  d = "#1b4e33",
  b = "#368ec4",
  B = "#63c8f2",
  W = "#e6fbff",
}, SRC_DIR .. "/ic_item_river_mint.aseprite", UI_DIR .. "/ic_item_river_mint.png", "#1b2e1e")

-- =========================================================================
-- 4. IKON TAS 24x24: pine_cone_nut (Biji Pinus — digeser aman 2 px dari tepi kanan)
-- =========================================================================
local ic_pine_cone_nut = {
  "........................",
  "........................",
  "...gg...................",
  "..gGGg....bb............",
  "...gGgg..bBBb...........",
  "....ggGgbBhhBb..........",
  "......ggbBBdBb..........",
  ".......bBhhBBBb.........",
  "......bBBddBBdBb........",
  ".....bBhhBBhhBBb........",
  ".....bBBddBBddBb........",
  "....bBhhBBhhBBdBb.......",
  "....bBBddBBddBBb........",
  ".....bBhhBBhhBBb........",
  ".....bBBddBBddBb..nn....",
  "......bBBhhBBBb..nNNn...",
  ".......bBBddBb..nNhhNn..",
  "........bbbbb...nNNNNn..",
  ".........bbb....nNddNn..",
  ".................nnnn...",
  "........................",
  "........................",
  "........................",
  "........................",
}
buildFromGrid(24, 24, ic_pine_cone_nut, {
  g = "#2a5d3b",
  G = "#4b8c58",
  b = "#6a3d1f",
  B = "#9c5e31",
  h = "#d19357",
  d = "#4e2a14",
  n = "#b57c3a",
  N = "#e8bc72",
}, SRC_DIR .. "/ic_item_pine_cone_nut.aseprite", UI_DIR .. "/ic_item_pine_cone_nut.png", "#2c170f")

-- =========================================================================
-- 5. IKON TAS 24x24: coastal_clam (Kerang Kipas Mutiara — siluet scallop asli, pangkal pendek)
-- =========================================================================
local ic_coastal_clam = {
  "........................",
  "........................",
  "........................",
  "........................",
  "........pppppppp........",
  "......ppPPWWWWPPpp......",
  "....ppPWPPpPPpPPWPpp....",
  "...pPWWPpPPWWPPpPWWPp...",
  "..pPWPpPPWWppWWPPpPWPp..",
  "..pPPpPWWppPPppWWPpPPp..",
  "..pPPpPWpPppppPpWPpPPp..",
  "...pPpPPpPbWWbPpPPpPp...",
  "...pPppPpPbBBbPpPppPp...",
  "....pPppPppbbppPppPp....",
  ".....pPpppPddPpppPp.....",
  "......ppPppddppPpp......",
  ".......pppddddppp.......",
  "......pppddddddppp......",
  ".......pppppppppp.......",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
}
buildFromGrid(24, 24, ic_coastal_clam, {
  p = "#b89687",
  P = "#ead4c0",
  W = "#fff7ec",
  d = "#8a6d68",
  b = "#5ea3cb",
  B = "#9cd8f4",
}, SRC_DIR .. "/ic_item_coastal_clam.aseprite", UI_DIR .. "/ic_item_coastal_clam.png", "#2a2330")

-- =========================================================================
-- 6. PROP DUNIA 20x18: forage_wild_berry (Semak Beri Liar — margin aman 2 px)
-- =========================================================================
local w_wild_berry = {
  "....................",
  "....................",
  ".......gggggg.......",
  ".....ggGGllGGgg.....",
  "....gGGRhGGlGGGg....",
  "...gGGRRrGGGRhGGg...",
  "...gGGkrGGGGkrGGg...",
  "..gGGlGGGRhGGGlGGg..",
  "..gGGGGGGRrGGdGGGg..",
  "..gGdRhGGkrGGRhGGg..",
  "...gGRrGdddGGRrGGg..",
  "...gddkrdddGGddgg...",
  "....ggdddddddddg....",
  "......gggggggg......",
  "....................",
  "....................",
  "....................",
  "....................",
}
buildFromGrid(20, 18, w_wild_berry, {
  g = "#295e2c",
  G = "#47943e",
  l = "#7cc754",
  d = "#1c4020",
  r = "#991f34",
  R = "#e0364f",
  k = "#661224",
  h = "#ff9fb2",
}, SRC_DIR .. "/forage_wild_berry.aseprite", NAT_DIR .. "/forage_wild_berry.png", "#1c2a18")

-- =========================================================================
-- 7. PROP DUNIA 20x18: forage_forest_mushroom (Rumpun 3 Jamur Rimba — margin aman)
-- =========================================================================
local w_forest_mushroom = {
  "....................",
  "....................",
  ".......ccccc........",
  ".....ccCpCCCcc......",
  "....cCCppCCCpCc.....",
  "....cCCCCCCCppCc....",
  "....cdddCCCCdddc....",
  ".....ddbbbbbbdd.....",
  "...ccc..sSSs..ccc...",
  "..cCpCc.sSmS.cCCpc..",
  "..cCCCc.sSmS.cCCCc..",
  "...dbbd.sSmS.dbbd...",
  "...sSSsgsSmmgsSSs...",
  "..ggsSmmggggmsSgg...",
  "...ggggggggggggg....",
  "....................",
  "....................",
  "....................",
}
buildFromGrid(20, 18, w_forest_mushroom, {
  c = "#8a4b26",
  C = "#c8763b",
  p = "#f4dcac",
  d = "#613118",
  b = "#9b7b5b",
  s = "#e8d2ad",
  S = "#f7ead0",
  m = "#bfa17c",
  g = "#2e5e32",
}, SRC_DIR .. "/forage_forest_mushroom.aseprite", NAT_DIR .. "/forage_forest_mushroom.png", "#231912")

-- =========================================================================
-- 8. PROP DUNIA 20x18: forage_river_mint (Rumpun Daun Mint Embun — margin aman)
-- =========================================================================
local w_river_mint = {
  "....................",
  "....................",
  ".........gg.........",
  "........gGGg........",
  "....gg..gGlGg..gg...",
  "...gGGg.gGGg..gGGg..",
  "...gGlGg.gGg.gGlGg..",
  "....gGGg.gGg.gGGg...",
  "..gg.gGg.gGggGGg.gg.",
  ".gGGg.gGgbWbgGg.gGGg",
  ".gGlGg.gGbBbgG.gGlGg",
  "..gGGg.gGddGGg.gGGg.",
  "...gddggddddggddgg..",
  ".....ggddddddgg.....",
  ".......gggggg.......",
  "....................",
  "....................",
  "....................",
}
buildFromGrid(20, 18, w_river_mint, {
  g = "#236b43",
  G = "#41ab66",
  l = "#8be392",
  d = "#18472e",
  b = "#368ec4",
  B = "#63c8f2",
  W = "#e6fbff",
}, SRC_DIR .. "/forage_river_mint.aseprite", NAT_DIR .. "/forage_river_mint.png", "#182b1d")

-- =========================================================================
-- 9. PROP DUNIA 20x18: forage_pine_cone_nut (Runjung & Biji Pinus — margin aman)
-- =========================================================================
local w_pine_cone_nut = {
  "....................",
  "....................",
  ".......bb...........",
  "......bBBb..........",
  "...ggbBhhBb..gg.....",
  "..gGGbBBdBBbgGGg....",
  "...ggbBhhBBbGgg.....",
  "....gbBBddBBb..bb...",
  ".....bBhhBBBb.bBBb..",
  ".....bBBddBBbbBhhBb.",
  "......bBBBBb.bBBdBb.",
  ".....nnbbbb...bbbb..",
  "....nNNn..nn........",
  ".....nn..nNNn.......",
  "..........nn........",
  "....................",
  "....................",
  "....................",
}
buildFromGrid(20, 18, w_pine_cone_nut, {
  g = "#2a5d3b",
  G = "#4b8c58",
  b = "#6a3d1f",
  B = "#9c5e31",
  h = "#d19357",
  d = "#4e2a14",
  n = "#b57c3a",
  N = "#e8bc72",
}, SRC_DIR .. "/forage_pine_cone_nut.aseprite", NAT_DIR .. "/forage_pine_cone_nut.png", "#29180f")

-- =========================================================================
-- 10. PROP DUNIA 20x18: forage_coastal_clam (Kerang Kipas Mutiara Pesisir — tanpa blok pasir tebal)
-- =========================================================================
local w_coastal_clam = {
  "....................",
  "....................",
  "....................",
  "......pppppp........",
  "....ppPPWWPPpp......",
  "...pPWWPpPPWWPp.....",
  "..pPWpPWWPpPWWPp....",
  "..pPPpPpbWWbpPPp....",
  "...pPpPPbBBbPPp..pp.",
  "...pPppPPbbPPp..pPWp",
  "....pPpppddpp..pPWWp",
  ".....ppdddddd..pPPp.",
  "......ppppppp...ppp.",
  "....................",
  "....................",
  "....................",
  "....................",
  "....................",
}
buildFromGrid(20, 18, w_coastal_clam, {
  p = "#b89687",
  P = "#ead4c0",
  W = "#fff7ec",
  d = "#8a6d68",
  b = "#5ea3cb",
  B = "#9cd8f4",
}, SRC_DIR .. "/forage_coastal_clam.aseprite", NAT_DIR .. "/forage_coastal_clam.png", "#2b2430")
