-- Kompilasi preview kombo dari sheet bake. Senjata/tubuh tidak digambar ulang.
local root='/Users/herlambang/Documents/legend-lumina/docs/previews/'
local sheet=Image{fromFile=root..'weapon_combo_123.png'}
local f=assert(io.open(root..'weapon_combo_123.json','r'))
local meta=json.decode(f:read('*a'));f:close()
local font={
 P={'110','101','110','100','100'},E={'111','100','110','100','111'},D={'110','101','101','101','110'},A={'010','101','111','101','101'},N={'101','111','111','111','101'},G={'111','100','101','101','111'},
 K={'101','101','110','101','101'},T={'111','010','010','010','010'},O={'111','101','101','101','111'},M={'101','111','111','101','101'},B={'110','101','110','101','110'},
 S={'111','100','111','001','111'},R={'110','101','110','101','101'},['1']={'010','110','010','010','111'},['2']={'110','001','010','100','111'},['3']={'110','001','010','001','110'}
}
local ink=app.pixelColor.rgba(229,237,247,255)
local function text(im,s,x,y)
 for i=1,#s do local g=font[s:sub(i,i)];if g then for yy=1,5 do for xx=1,3 do if g[yy]:sub(xx,xx)=='1' then im:drawPixel(x+(i-1)*4+xx-1,y+yy-1,ink) end end end end end
end
local timelines,maxDuration={},0
for kind=1,3 do
 local tl,total={},0
 for stage=1,3 do
  for frame=1,(stage<3 and 6 or 8) do
   local duration=meta.timings[kind][stage][frame]
   table.insert(tl,{stage=stage,frame=frame,d=duration});total=total+duration
  end
 end
 timelines[kind]={frames=tl,duration=total};maxDuration=math.max(maxDuration,total)
end
maxDuration=maxDuration+.4
local spr=Sprite(336,140,ColorMode.RGB)
local layer=spr.layers[1];layer.name='Character_Weapon'
for step=0,math.ceil(maxDuration/.04)-1 do
 local fr=step==0 and spr.frames[1] or spr:newEmptyFrame();fr.duration=.04
 local im=Image(spr.spec);im:clear(app.pixelColor.rgba(28,34,44,255))
 for kind=1,3 do
  local tl=timelines[kind];local t=step*.04;local p=tl.frames[#tl.frames]
  for _,v in ipairs(tl.frames) do if t<v.d then p=v;break end;t=t-v.d end
  text(im,({'PEDANG','KAPAK','TOMBAK'})[kind],(kind-1)*112+4,3)
  text(im,'SERANGAN '..p.stage,(kind-1)*112+4,13)
  local cell=Image(112,112,ColorMode.RGB)
  cell:drawImage(sheet,Point(-((p.stage-1)*8+p.frame-1)*112,-((kind-1)*2+1)*112))
  im:drawImage(cell,Point((kind-1)*112,25))
 end
 spr:newCel(layer,fr,im,Point(0,0))
end
for _,name in ipairs({'Angular_Motion_Smear','Cloak_Dynamics','Cyber_Lightning'}) do local l=spr:newLayer();l.name=name end
spr:resize(672,280)
spr:saveAs(root..'weapon_combo_123.aseprite')
spr:saveAs(root..'weapon_combo_123.gif')

local peaks=Sprite(336,380,ColorMode.RGB)
local im=Image(peaks.spec);im:clear(app.pixelColor.rgba(28,34,44,255))
for stage=1,3 do text(im,'SERANGAN '..stage,(stage-1)*112+4,3) end
for kind=1,3 do
 text(im,({'PEDANG','KAPAK','TOMBAK'})[kind],4,16+(kind-1)*122)
 for stage=1,3 do
  local cell=Image(112,112,ColorMode.RGB)
  local frame=(kind==1 and stage==1) and 3 or 4
  cell:drawImage(sheet,Point(-((stage-1)*8+frame)*112,-((kind-1)*2+1)*112))
  im:drawImage(cell,Point((stage-1)*112,24+(kind-1)*122))
 end
end
peaks:newCel(peaks.layers[1],peaks.frames[1],im,Point(0,0))
peaks:resize(672,760)
peaks:saveAs(root..'weapon_combo_123_peaks.png')

-- Perbandingan langsung serangan pertama dan finisher, tanpa mencari tahap GIF.
local comparison=Sprite(224,380,ColorMode.RGB)
for step=0,37 do
 local fr=step==0 and comparison.frames[1] or comparison:newEmptyFrame();fr.duration=.04
 local im=Image(comparison.spec);im:clear(app.pixelColor.rgba(28,34,44,255))
 text(im,'SERANGAN 1',4,3);text(im,'SERANGAN 3',116,3)
 for kind=1,3 do
  text(im,({'PEDANG','KAPAK','TOMBAK'})[kind],4,16+(kind-1)*122)
  for side=0,1 do
   local stage=side==0 and 1 or 3
   local frame,acc=7,0
   for f=1,8 do acc=acc+meta.timings[kind][stage][f];if step*.04<acc then frame=f-1;break end end
   local cell=Image(112,112,ColorMode.RGB)
   cell:drawImage(sheet,Point(-((stage-1)*8+frame)*112,-((kind-1)*2+1)*112))
   im:drawImage(cell,Point(side*112,24+(kind-1)*122))
  end
 end
 comparison:newCel(comparison.layers[1],fr,im,Point(0,0))
end
comparison:resize(448,760)
comparison:saveAs(root..'weapon_finishers_1_vs_3.aseprite')
comparison:saveAs(root..'weapon_finishers_1_vs_3.gif')
