-- Export Aseprite/GIF: kiri meleset, kanan benturan; waktu kilatan 60 ms.
local out='/Users/herlambang/Documents/legend-lumina/docs/previews/'
local f=assert(io.open(out..'weapon_combo_123.json','r'));local meta=json.decode(f:read('*a'));f:close()
local C=144
local fullCombo=app.params['full_combo']=='1'
local files={'target','hit_flash','ground_dust','angular_motion_smear','character_sword','smear_front','hit_impact'}
local images={};for _,name in ipairs(files)do images[name]=Image{fromFile=out..'weapon_vfx_'..name..'.png'}end
local color=app.pixelColor.rgba(224,234,243,255)
local font={
 A={'010','101','111','101','101'},B={'110','101','110','101','110'},D={'110','101','101','101','110'},E={'111','100','110','100','111'},
 G={'111','100','101','101','111'},K={'101','101','110','101','101'},L={'100','100','100','100','111'},M={'101','111','111','101','101'},
 N={'101','111','111','111','101'},O={'111','101','101','101','111'},P={'110','101','110','100','100'},R={'110','101','110','101','101'},
 S={'111','100','111','001','111'},T={'111','010','010','010','010'},U={'101','101','101','101','111'},Y={'101','101','010','010','010'},
 F={'111','100','110','100','100'},V={'101','101','101','101','010'},X={'101','101','010','101','101'},I={'111','010','010','010','111'},
 ['1']={'010','110','010','010','111'},['2']={'110','001','010','100','111'},['3']={'110','001','010','001','110'}
}
local function text(im,s,x,y)
 for i=1,#s do local g=font[s:sub(i,i)];if g then for yy=1,5 do for xx=1,3 do if g[yy]:sub(xx,xx)=='1'then im:drawPixel(x+(i-1)*4+xx-1,y+yy-1,color)end end end end end
end
local function phase(kind,stage,t)
 local elapsed,contact=0,0
 for i=1,4 do contact=contact+meta.timings[kind][stage][i]end
 local frame=7
 for i=1,8 do elapsed=elapsed+meta.timings[kind][stage][i];if t<elapsed then frame=i-1;break end end
 return frame,t>=contact and t<contact+.06
end
local function cell(name,kind,stage,frame,view)
 local im=Image(C,C,ColorMode.RGB)
 im:drawImage(images[name],Point(-((stage-1)*8+frame)*C,-((kind-1)*2+view)*C));return im
end
local order={'Background','Target','Hit_Flash','Ground_Dust','Angular_Motion_Smear','Character_Sword','Smear_Front','Hit_Impact','Cloak_Dynamics','Cyber_Lightning'}
local function render(stage,t,peak)
 local result={};for _,name in ipairs(order)do result[name]=Image(C*2,494,ColorMode.RGB)end
 local bg=result.Background;bg:clear(app.pixelColor.rgba(28,34,44,255))
 text(bg,peak and 'AYUNAN' or 'MELESET',52,4);text(bg,'BENTURAN',194,4)
 for kind=1,3 do
  text(bg,({'PEDANG','KAPAK','TOMBAK'})[kind],4,16+(kind-1)*160)
  text(bg,'SERANGAN '..stage,116,16+(kind-1)*160)
  local frame,flash=phase(kind,stage,t)
  for side=0,1 do
   local fi=peak and(side==0 and 3 or 4)or frame
   local pos=Point(side*C,30+(kind-1)*160)
   for _,name in ipairs({'Ground_Dust','Angular_Motion_Smear','Character_Sword','Smear_Front'})do result[name]:drawImage(cell(name:lower(),kind,stage,fi,1),pos)end
   if side==1 then
    result.Target:drawImage(cell('target',kind,stage,fi,1),pos)
    if flash or peak then
     result.Hit_Flash:drawImage(cell('hit_flash',kind,stage,fi,1),pos)
     result.Hit_Impact:drawImage(cell('hit_impact',kind,stage,fi,1),pos)
    end
   end
  end
 end
 return result
end
if not fullCombo then for stage=1,3 do
 local duration=0
 for kind=1,3 do local total=0;for _,d in ipairs(meta.timings[kind][stage])do total=total+d end;duration=math.max(duration,total)end
 local spr=Sprite(C*2,494,ColorMode.RGB);local layers={}
 for i,name in ipairs(order)do local l=i==1 and spr.layers[1]or spr:newLayer();l.name=name;layers[name]=l end
 for step=0,math.ceil((duration+.4)/.02)-1 do
  local fr=step==0 and spr.frames[1]or spr:newEmptyFrame();fr.duration=.02
  local result=render(stage,step*.02,false)
  for _,name in ipairs(order)do spr:newCel(layers[name],fr,result[name],Point(0,0))end
 end
 local windup=0;for i=1,3 do windup=windup+meta.timings[2][stage][i]end
 local activeEnd=windup+meta.timings[2][stage][4]
 local tag=spr:newTag(1,math.floor(windup/.02));tag.name='Ancang_Ancang'
 tag=spr:newTag(math.floor(windup/.02)+1,math.floor(activeEnd/.02));tag.name='Ayunan_Aktif'
 tag=spr:newTag(math.floor(activeEnd/.02)+1,#spr.frames);tag.name='Benturan_Pemulihan'
 spr:resize(C*4,988)
 spr:saveAs(out..'weapon_vfx_stage_'..stage..'.aseprite')
 spr:saveAs(out..'weapon_vfx_stage_'..stage..'.gif')
 spr:close()
 local peak=Sprite(C*2,494,ColorMode.RGB);local result=render(stage,0,true)
 for i,name in ipairs(order)do local l=i==1 and peak.layers[1]or peak:newLayer();l.name=name;peak:newCel(l,peak.frames[1],result[name],Point(0,0))end
 peak:resize(C*4,988);peak:saveAs(out..'weapon_vfx_stage_'..stage..'_peaks.png');peak:close()
end end

if fullCombo then
 local timelines={};local longest=0
 for kind=1,3 do
  local timeline,total={},0
  for stage=1,3 do
   local contact=total
   for fi=1,4 do contact=contact+meta.timings[kind][stage][fi]end
   for fi=1,(stage<3 and meta.chain_last_frame+1 or 8)do
    local duration=meta.timings[kind][stage][fi]
    timeline[#timeline+1]={stage=stage,frame=fi-1,finish=total+duration,contact=contact}
    total=total+duration
   end
  end
  timelines[kind]=timeline;longest=math.max(longest,total)
 end
 local spr=Sprite(C*2,494,ColorMode.RGB)
 spr.layers[1].name='Pratinjau_Kombo_VFX'
 for step=0,math.ceil((longest+.4)/.02)-1 do
  local fr=step==0 and spr.frames[1]or spr:newEmptyFrame();fr.duration=.02
  local im=Image(spr.spec);im:clear(app.pixelColor.rgba(28,34,44,255))
  text(im,'TANPA VFX',54,4);text(im,'DENGAN VFX',194,4)
  text(im,'BENTURAN SIMULASI',108,486)
  for kind=1,3 do
   local timeline=timelines[kind];local p=timeline[#timeline];local t=step*.02
   for _,pose in ipairs(timeline)do if t<pose.finish then p=pose;break end end
   text(im,({'PEDANG','KAPAK','TOMBAK'})[kind],4,16+(kind-1)*160)
   text(im,'SERANGAN '..p.stage,116,16+(kind-1)*160)
   for side=0,1 do
    local pos=Point(side*C,30+(kind-1)*160)
    if side==1 then
     im:drawImage(cell('ground_dust',kind,p.stage,p.frame,1),pos)
     im:drawImage(cell('angular_motion_smear',kind,p.stage,p.frame,1),pos)
    end
    im:drawImage(cell('character_sword',kind,p.stage,p.frame,1),pos)
    if side==1 then
     im:drawImage(cell('smear_front',kind,p.stage,p.frame,1),pos)
     if t>=p.contact and t<p.contact+.06 then im:drawImage(cell('hit_impact',kind,p.stage,p.frame,1),pos)end
    end
   end
  end
  spr:newCel(spr.layers[1],fr,im,Point(0,0))
 end
 spr:resize(C*4,988)
 spr:saveAs(out..'weapon_combo_full_vfx.aseprite')
 spr:saveAs(out..'weapon_combo_full_vfx.gif')
 spr:close()
end
