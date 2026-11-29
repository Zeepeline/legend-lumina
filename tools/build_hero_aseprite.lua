-- Bangun godot/assets/aseprite/hero_combat_v2.aseprite dengan 5 layer:
-- Pivot_Guide, Silhouette_Block, Character, Weapon, Smear_VFX
-- Berisi Animation Tags: idle_* (2f), walk_* (4f), atk1_down (6f ala Slynyrd).
local scratch = "/Users/herlambang/.gemini/antigravity/brain/4c73037a-1f44-48ba-94d7-b1f1783f10b0/scratch/v2_layers"
local out_path = "godot/assets/aseprite/hero_combat_v2.aseprite"

local cw, ch = 64, 56
local specs = {
  { name = "idle_down", row = 0, cols = 2, dur = {420, 380},           color = Color{r=120, g=210, b=140} },
  { name = "idle_up",   row = 1, cols = 2, dur = {420, 380},           color = Color{r=100, g=190, b=245} },
  { name = "idle_side", row = 2, cols = 2, dur = {420, 380},           color = Color{r=245, g=195, b=95}  },
  { name = "walk_down", row = 3, cols = 4, dur = {120, 120, 120, 120}, color = Color{r=90,  g=200, b=120} },
  { name = "walk_up",   row = 4, cols = 4, dur = {120, 120, 120, 120}, color = Color{r=80,  g=165, b=235} },
  { name = "walk_side", row = 5, cols = 4, dur = {120, 120, 120, 120}, color = Color{r=235, g=175, b=75}  },
  { name = "atk1_down", row = 6, cols = 6, dur = {70,  60,  50,  70,  60,  80}, color = Color{r=255, g=110, b=90}  },
}

local img_char  = Image{ fromFile = scratch .. "/char.png" }
local img_wpn   = Image{ fromFile = scratch .. "/weapon.png" }
local img_smear = Image{ fromFile = scratch .. "/smear.png" }

local spr = Sprite(cw, ch, ColorMode.RGB)
local guide_layer = spr.layers[1]
guide_layer.name = "Pivot_Guide"
guide_layer.opacity = 110

local sil_layer = spr:newLayer()
sil_layer.name = "Silhouette_Block"
sil_layer.opacity = 160
sil_layer.isVisible = false

local char_layer = spr:newLayer()
char_layer.name = "Character"

local wpn_layer = spr:newLayer()
wpn_layer.name = "Weapon"

local smear_layer = spr:newLayer()
smear_layer.name = "Smear_VFX"

local total_frames = 0
for _, s in ipairs(specs) do
  total_frames = total_frames + s.cols
end

while #spr.frames < total_frames do
  spr:newFrame()
end

local cur_frame = 1
for _, s in ipairs(specs) do
  local start_f = cur_frame
  for c = 0, s.cols - 1 do
    local f_obj = spr.frames[cur_frame]
    f_obj.duration = (s.dur[c + 1] or 100) / 1000.0

    local ox, oy = -c * cw, -s.row * ch

    local c_img = Image(cw, ch, ColorMode.RGB)
    c_img:drawImage(img_char, Point(ox, oy))
    spr:newCel(char_layer, f_obj, c_img, Point(0, 0))

    local w_img = Image(cw, ch, ColorMode.RGB)
    w_img:drawImage(img_wpn, Point(ox, oy))
    spr:newCel(wpn_layer, f_obj, w_img, Point(0, 0))

    local sm_img = Image(cw, ch, ColorMode.RGB)
    sm_img:drawImage(img_smear, Point(ox, oy))
    spr:newCel(smear_layer, f_obj, sm_img, Point(0, 0))

    -- Silhouette block
    local sil_img = Image(cw, ch, ColorMode.RGB)
    for y = 0, ch - 1 do
      for x = 0, cw - 1 do
        local cp = c_img:getPixel(x, y)
        local wp = w_img:getPixel(x, y)
        if app.pixelColor.rgbaA(cp) > 30 or app.pixelColor.rgbaA(wp) > 30 then
          sil_img:drawPixel(x, y, Color{r=20, g=20, b=30, a=220})
        end
      end
    end
    spr:newCel(sil_layer, f_obj, sil_img, Point(0, 0))

    -- Pivot guide
    local g_img = Image(cw, ch, ColorMode.RGB)
    g_img:drawPixel(32, 40, Color{r=255, g=40, b=40, a=200})
    g_img:drawPixel(31, 40, Color{r=255, g=40, b=40, a=140})
    g_img:drawPixel(33, 40, Color{r=255, g=40, b=40, a=140})
    g_img:drawPixel(32, 39, Color{r=255, g=40, b=40, a=140})
    g_img:drawPixel(32, 41, Color{r=255, g=40, b=40, a=140})
    spr:newCel(guide_layer, f_obj, g_img, Point(0, 0))

    cur_frame = cur_frame + 1
  end
  local end_f = cur_frame - 1
  local tag = spr:newTag(start_f, end_f)
  tag.name = s.name
  tag.color = s.color
end

spr:saveCopyAs(out_path)
print("Berhasil menyimpan Aseprite 6-frame Slynyrd ke: " .. out_path)
