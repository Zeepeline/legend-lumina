-- Efek dasar Arka. Acuan gerak dari pemilik, 68 bingkai × 40 ms:
-- https://i.pinimg.com/originals/d9/72/b1/d972b1ae81550109ce897834a7dd5d70.gif
-- Satu sapuan memanjang, menggulung di muka, lalu lepas menjadi kepingan.
-- Kontak tetap mengikuti jam klip. Seluruh gambar dibuat pada kisi asli.
local pi, sin, cos, sqrt = math.pi, math.sin, math.cos, math.sqrt
local min,max,abs,floor = math.min,math.max,math.abs,math.floor
local rgba=app.pixelColor.rgba
local white=rgba(254,254,254,255)
local mist=rgba(209,218,234,255)
local shade=rgba(155,169,196,255)
local function round(v) return floor(v+.5) end
local function clamp(v) return min(1,max(0,v)) end
local function dot(im,x,y,color)
  x,y=round(x),round(y)
  if x>0 and x<103 and y>0 and y<95 then im:drawPixel(x,y,color) end
end
local function puff(im,x,y,r)
  if r<.52 then return end
  for dy=-floor(r),floor(r) do
    local w=sqrt(r*r-dy*dy)
    for dx=-floor(w),floor(w) do
      dot(im,x+dx,y+dy,dy>r*.4-dx*.22 and shade or white)
    end
  end
end

-- Kepala debu menggulung ke dalam, lalu rongga di tengah terbuka.
-- Dua lintasan dengan ukuran berbeda membentuk sisi teduh dan puncak putih.
local function curl(im,x,y,dx,dy,r,phase,side)
  if r<1.15 then return end
  local start=.45+phase*1.21
  local span=pi*(.71+.67*phase)
  local nx,ny=-dy*side,dx*side
  local function at(u)
    local a=start-span*u
    local wide=1+.27*cos(u*9+phase*3)
    local w=r*.51*wide*(sin(pi*u)^.68)*(1-u*.47)
    local h=r*(1-.25*u)
    return x+h*(dx*cos(a)+nx*sin(a)),y+h*(dy*cos(a)+ny*sin(a)),w
  end
  for pass=0,1 do
    for i=0,40 do
      local u=i/40
      local px,py,w=at(u)
      if w>.2 and (phase<.72 or abs(u-.53)>(phase-.72)*.25) then
        local shift=pass*.74
        local r2=w*(1-pass*.23)
        for j=-floor(r2),floor(r2) do
          local hw=floor(sqrt(r2*r2-j*j))
          for k=-hw,hw do
            dot(im,px+k,py+j-shift,pass==0 and shade or white)
          end
        end
      end
    end
  end
end

-- Bagian bawah sapuan mengikuti lengkung dan diberi bayangan dingin.
local function brush(im,x,y,dx,dy,length,bend,r,roll,ground,flip)
  if r<.31 or length<1 then return end
  local nx,ny=-dy,dx
  local function mark(t,u,ink)
    local off=bend*4*t*(1-t)+u
    dot(im,x+dx*t*length+nx*off,y+dy*t*length+ny*off,ink)
  end
  local steps=math.ceil((length+abs(bend)*2)*2.4)
  for i=0,steps do
    local t=i/steps
    -- Dua gundukan berbeda ukuran, dipisahkan takik tajam.
    local wave=t+.24*roll
    local crest=1-.48*max(0,1-abs(wave-.58)*13)-.53*max(0,1-abs(wave-.32)*19)
    local profile=t^.86*sqrt(max(0,1-t)) * 2.32
    local wide=r*profile
    local roof=wide*crest
    local base=ground and 0 or -wide*.72
    local sweep=wave*2.6%1
    local shadow=base+(roof-base)*(.14+.4*sqrt(max(0,1-((sweep-.59)/.39)^2)))
    for j=base,roof,.42 do
      local ink=j<shadow and shade or white
      if j<shadow and shadow-j<.33 then ink=mist end
      mark(t,j*flip,ink)
    end
    if roof>.25 then mark(t,roof*flip,white) end
    -- Guratan pendek terlepas sejajar dengan lengkung utama.
    if not ground and r>2.4 and ((t>.22 and t<.43) or (t>.76 and t<.92)) then
      mark(t,flip*(wide+1.65),white)
    end
  end
end

-- Tumpuan tertinggal di tanah walau badan sudah naik. Jejak pada arah
-- vertikal membuka ke dua sisi agar tidak menghilang tepat di bawah Arka.
local function dust(im,s)
  local age=s.age
  if age<0 or age>=194 then return end
  local a=age/194
  local dx,dy=s.dir[1],s.dir[2]
  local dash=s.name=="bahu" or s.name=="terkam" or s.name=="dorong"
  local jump=s.name=="gunting" or s.name=="belah" or s.name=="akrobat"
  local compact=s.name=="sikut" or s.name=="lutut" or s.name=="kait"
  local size=dash and 1.15 or (jump and 1.05 or (compact and .65 or .85))
  local spread=abs(dx)<.1
  local side=dx>0 and -1 or 1
  local rise=min(1,.16+a*3.3)
  local fade=clamp((1-a)*1.95)
  for j=1,(spread and 2 or 1) do
    local sign=side*(j==1 and 1 or -1)
    local skew=-dy*(spread and .25 or .38)
    local vx=sign*sqrt(1-skew*skew)
    local px=52+(s.push[1]-52)*(.29+a*.5)+vx*1.2
    local py=s.ground+(s.push[2]-s.ground)*(.36+a*.53)+skew*2
    local len=size*(spread and 14 or 23)*(.58+.5*rise)*(1-a*.25)
    local r=(jump and 7.9 or dash and 5.1 or 6.8)*size*rise*fade
    if a<.77 then
      brush(im,px,py,vx,skew,len,.2,r,a,true,-sign)
      if a<.41 then
        brush(im,px+vx*4,py-2,vx,skew,len*.62,0,r*.48,a,true,-sign)
      end
    end
    if a>.18 then
      local u=(a-.18)/.82
      local x=px+vx*len*.84
      local y=py+skew*len*.84
      curl(im,x-sign*(1-3*u),y-r*.59-4*u,sign,0,r*.59,u,sign)
      if u>.43 then
        puff(im,x+sign*u*6,y-2-u*6,r*.41)
        puff(im,x-sign*3,y-u*6,fade*1.6)
        puff(im,x-sign*(6+5*u),y-1-u*3,fade*1.28)
        dot(im,x-sign*7,y-8*u,white)
      end
    end
  end
end

-- Panjang, tebal, kelengkungan dan kecenderungan vertikal tiap gerak.
-- Nilai positif untuk gerak turun. Angka terakhir mengarahkan jejak
-- ketika proyeksi tangan atau kaki memendek karena sudut kamera.
local profiles={
  gesit={17,3.2,0,0}, akrobat={24,4.1,7,-.1}, naik={19,4,4,-1.1},
  kait={19,3.8,6,0}, sikut={15,3.6,-4,0}, dorong={21,3,0,0},
  sapu={26,4.2,5,.12}, lutut={16,3.6,2,-1}, tumit={24,4.3,7,-.66},
  sisi={22,4,2,0}, gunting={23,4.6,-6,-.4}, belah={24,3.4,5,-.4},
  rentak={16,3.7,1,0}, balur={23,4.1,-6,.48}, kapak={24,3.5,2,1.35},
  bahu={26,4.5,0,0}, balik={23,4.2,-6,0}, terkam={24,3.2,2,.12},
  dasar_lumina={22,3.8,5,-.15}, dasar_pendekar={23,4.0,-5,.25},
  dasar_kilat={22,3.6,3,0}, dasar_langit={25,4.2,7,-.45},
  dasar_naga={21,3.9,4,-.1}, dasar_gema={20,3.7,-4,0},
  dasar_meteor={24,4.2,3,.85}, dasar_bangkit={24,4.1,6,-.55}
}
local function sweep(im,s,p,index,front)
  local age=s.m
  if age<=-88 or age>=138 then return end
  local length,r,bow,lift=table.unpack(profiles[s.name])
  local head,prev,tail=p.head,p.prev,p.tail
  local fx,fy=s.dir[1],s.dir[2]
  local dx=head[1]-.68*prev[1]-.32*tail[1]
  local dy=head[2]-.68*prev[2]-.32*tail[2]
  local side=index==1 and s.sign or -s.sign
  local bias=abs(bow)>=4 and 3 or 9
  dx,dy=dx+fx*bias,dy+fy*bias+lift*8
  local dist=sqrt(dx*dx+dy*dy)
  if dist<2 then dx,dy,dist=fx,fy,sqrt(fx*fx+fy*fy) end
  dx,dy=dx/dist,dy/dist
  local k=clamp((age+88)/74)
  local exit=clamp(age/138)
  local breakoff=clamp((age-34)/104)
  local tip=(index==1 and 5.5 or 4.5)*k+exit*7
  local x,y=head[1]+dx*tip,head[2]+dy*tip
  local len=length*k*(1-.68*exit)
  local w=r*1.14*k*(1-breakoff)
  local bend=side*bow*k*(1-exit)
  local flip=dx>=0 and -1 or 1
  if abs(dx)<.3 then flip=side end
  if front then
    -- Hanya ujung sapuan melintas di depan tubuh.
    if age< -39 then return end
    if fy<0 then return end
    local reach=math.min(len,5.3+exit*3)
    if breakoff<.73 then
      brush(im,x-dx*reach,y-dy*reach,dx,dy,reach,0,w*.51,exit,false,flip)
    end
    if age>=0 then
      for j=-1,1,2 do
        local off=j*(1+exit*6)
        local bx,by=x-dy*off,y+dx*off
        if exit<.56 then
          brush(im,bx,by,dx,dy,(j==1 and 5 or 3)*(1-exit),j*.7,1.2*(1-exit),0,false,flip)
        elseif exit<.9 then dot(im,bx,by-j,white) end
      end
    end
  else
    if breakoff<.76 then
      brush(im,x-dx*len,y-dy*len,dx,dy,len,bend,w,exit,false,flip)
    end
    if index==1 and age>=-28 then
      local size=(abs(bow)>=4 and 6.8 or 5.3)*k*(1-breakoff*.83)
      if abs(fx)<.1 and fy<0 then size=size*1.45 end
      curl(im,x-dx*.42*size,y-dy*.42*size,dx,dy,size,.16+.79*exit,-flip)
    end
    if breakoff>.05 then
      local u=breakoff
      local px=x-dx*len*.6-dy*bend
      local py=y-dy*len*.6+dx*bend
      puff(im,px-dy*side*u*5,py+dx*side*u*5-u*4,w*.7)
      puff(im,px-dx*4+dy*side*3,py-dy*4-dx*side*3-u*4,w*.43)
    end
  end
end
return function(im,s,front)
  if not front then dust(im,s) end
  for j,p in ipairs(s.paths) do sweep(im,s,p,j,front) end
end
