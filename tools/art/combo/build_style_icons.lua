-- Ikon pose untuk gaya tambahan, dari atlas asli Arka. Jalankan lewat Aseprite -b.
local root=app.params.root.."/"
local atlas=root.."godot/assets/rig_3d_v2/v3_jurus/"
local file=assert(io.open(atlas.."lintasan.json"))
local paths=json.decode(file:read("*a"))
file:close()
local poses={{"sabit","pendekar",20,1},{"topan","langit",13,1},{"gerhana","bangkit",26,1},{"komet","meteor",29,1},{"sanca","naga",30,6}}
local sheet=Image(240,48,ColorMode.RGB)
for i,p in ipairs(poses) do
  local name,key,f,d=table.unpack(p)
  local pos=paths[key][d+1][f+1]
  local out=Image(48,48,ColorMode.RGB)
  for _,suffix in ipairs({"_belakang","","_depan"}) do
    local img=Image{fromFile=atlas.."arka_"..key..suffix..".png"}
    local w,h,x,y=104,96,52+pos[1],73+pos[2]-pos[3]
    if suffix=="" then w,h,x,y=80,80,40,59 end
    local cell=Image(img,Rectangle(f*w,d*h,w,h))
    out:drawImage(cell,Point(24-x,(name=="sabit" and 44 or (name=="sanca" and 43 or 40))-y))
  end
  sheet:drawImage(out,Point((i-1)*48,0))
  if app.params.build=="1" then
    local spr=Sprite(48,48,ColorMode.RGB)
    spr.cels[1].image=out
    spr.layers[1].name="Pamungkas"
    spr:saveAs(root.."tools/art/combo/combo_"..name..".aseprite")
    spr:saveCopyAs(root.."godot/assets/art/ui/combo/combo_"..name..".png")
    spr:close()
  end
end
if app.params.out then sheet:saveAs(app.params.out) end
