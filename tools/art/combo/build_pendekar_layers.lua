-- Dua lapisan transparan khusus busana modular, mengikuti koordinat V3.2.
local root = app.params["root"] .. "/"
local file = assert(io.open(root .. "eksperimen/arka_v32/atlas/gerak.json"))
local dirs = json.decode(file:read("*a")).dua
file:close()
local base = root .. "godot/assets/"
local blade = Image{fromFile=base .. "rig/weapons/crystal_sword_hand_rot.png"}
local grip = Image{fromFile=base .. "rig_3d_v2/v2_hand_grip_fist.png"}
for side,name in ipairs({"belakang","depan"}) do
  local sheet = Image(32*80,8*80,ColorMode.RGB)
  for d,row in ipairs(dirs) do
    for f,m in ipairs(row) do
      if m[11] == side-1 then
        local cell = Image(80,80,ColorMode.RGB)
        local tile = Image(blade,Rectangle((m[10]%6)*64,(m[10]//6)*64,64,64))
        cell:drawImage(tile,Point(8+m[4],27+m[5]))
        for _,i in ipairs({6,4}) do
          cell:drawImage(grip,Point(37+m[i],56+m[i+1]))
        end
        sheet:drawImage(cell,Point(80*(f-1),80*(d-1)))
      end
    end
  end
  sheet:saveAs(base .. "rig_3d_v2/layers/pendekar_" .. name .. ".png")
end
