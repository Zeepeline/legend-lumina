-- Jalankan dari akar proyek: aseprite -b --script tools/art/buildings_50deg/build_kbw_village.lua
-- Kota Bawah, ortogonal 50°. Satuan koordinat = piksel asli, tanpa interpolasi.
local dir = "tools/art/buildings_50deg/"
local png = dir .. "../../../godot/assets/art/buildings/layered/"
local keys = {"porch_floor","body","front_railing","roof"}
local layers = {"PorchFloor","Body","FrontRailing","Roof"}
local function read(name)
  local a = {}
  for i,k in ipairs(keys) do a[i] = Image{fromFile=png..name.."_"..k..".png"} end
  return a
end
local arka,cot = read("house_arka"),read("house_cottage")
local function rgb(n) return app.pixelColor.rgba(n>>16,(n>>8)&255,n&255,255) end
local ink,deep,beam,grain,oak,wood,light,sand = rgb(0x360501),rgb(0x2e1e22),rgb(0x5d2214),
  rgb(0x673827),rgb(0x70462e),rgb(0x9d5532),rgb(0xa06a51),rgb(0xb28a6b)
local plaster,shade,chalk = rgb(0xe6cca7),rgb(0xd6b892),rgb(0xfeeed8)
local red,terra,sun,clay,rust = rgb(0x8f3015),rgb(0xc4552c),rgb(0xe39163),rgb(0xa94322),rgb(0xd56f4d)
local dark,stone,umber,ash = rgb(0x4a4648),rgb(0x6e686a),rgb(0x74574a),rgb(0xa2988e)
local iron,steel,silver = rgb(0x3a3c44),rgb(0x60646e),rgb(0x8c909a)
local gold,lit,scarlet,wine = rgb(0xd58f3a),rgb(0xf2c668),rgb(0xba3e2e),rgb(0x7e241e)
local slate = {[red]=rgb(0x1c2a38),[clay]=rgb(0x2a3e52),[terra]=rgb(0x3a5268),
  [rust]=rgb(0x526c82),[sun]=rgb(0x708a9e),[rgb(0x570200)]=deep}
local function pix(im,x,y,c)
  assert(x>=0 and y>=0 and x<im.width and y<im.height,"Piksel di luar kanvas")
  im:drawPixel(x,y,c)
end
local function fill(im,x,y,w,h,c)
  for j=y,y+h-1 do for i=x,x+w-1 do pix(im,i,j,c) end end
end
local function box(im,x,y,w,h,c,edge)
  fill(im,x,y,w,h,edge or ink)
  fill(im,x+1,y+1,w-2,h-2,c)
end
local function stamp(im,src,x,y,w,h,dx,dy)
  for j=0,h-1 do for i=0,w-1 do
    local c=src:getPixel(x+i,y+j)
    if app.pixelColor.rgbaA(c)==255 then pix(im,dx+i,dy+j,c) end
  end end
end
local function bar(im,x,y,w,h)
  box(im,x,y,w,h,beam)
  fill(im,x+1,y+1,w-2,1,wood)
  for i=4,w-5,13 do fill(im,x+i,y+2,3,1,grain) end
end
local function post(im,x,y,h,w)
  w=w or 7
  box(im,x,y,w,h,beam)
  fill(im,x+1,y+1,1,h-2,oak)
  for j=3,h-6,11 do fill(im,x+2,y+j,1,4,grain) end
end
local function brace(im,x,y,d,n)
  for i=0,n-1 do
    fill(im,x+d*i,y+i,1,5,ink)
    fill(im,x+d*i,y+i+1,1,3,beam)
    pix(im,x+d*i,y+i+1,oak)
  end
end
local function masonry(im,x,y,w,h)
  fill(im,x,y,w,h,deep)
  for j=0,h-2,6 do
    local k=j//6
    for i=-(k%2)*7,w-1,14 do
      local a,b=math.max(i+1,1),math.min(i+13,w-2)
      local c=({umber,stone,stone,umber,stone})[(i//14+k*2)%5+1]
      fill(im,x+a,y+j+1,b-a+1,math.min(5,h-j-2),c)
      if b-a>2 and j<h-2 then
        fill(im,x+a,y+j+1,b-a,1,c==stone and ash or sand)
        if b-a>=8 and h-j>=7 then
          local dx=(k+i)%5
          fill(im,x+a+2+dx,y+j+2,2,1,c==stone and ash or light)
          pix(im,x+b,y+j+5,dark)
        end
      end
    end
  end
end
-- Piksel garis terhubung untuk tali, jeruji dan ruas penopang.
local function stroke(im,x,y,u,v,c)
  local n=math.max(math.abs(u-x),math.abs(v-y),1)
  for i=0,n do
    pix(im,x+math.floor((u-x)*i/n+0.5),y+math.floor((v-y)*i/n+0.5),c)
  end
end
-- Semua jalur berawal di nok yang sama, termasuk perpanjangan di bengkel.
local function roof(im,x,y,w,rows,pitch,blue,shed)
  local base,shadow,mid,hi,glint=terra,red,clay,rust,sun
  if blue then
    base,shadow,mid,hi,glint=slate[terra],slate[red],slate[clay],slate[rust],slate[sun]
  end
  local right=x+w-1
  assert(rows>=8 and rows<=10)
  local start=y+6
  local edge=start+rows*pitch
  local foot=edge+(shed and 3*pitch or 0)
  for row=0,rows-1+(shed and 3 or 0) do
    local t=start+row*pitch
    local left=row<rows and x+3 or shed
    fill(im,left,t,right-left-2,pitch,blue and deep or ink)
    local step=blue and 11 or 10
    for i=x+7-(row%2)*(step//2),right-4,step do
      local a,b=math.max(left,i),math.min(i+step-2,right-3)
      local k=(i*17+row*23+i*row*7)%31
      if a<=b then
        local c=k<4 and mid or base
        fill(im,a,t,b-a+1,pitch-1,c)
        fill(im,a,t,b-a+1,1,shadow)
        fill(im,a,t+1,1,pitch-2,mid)
        if b>a+2 then
          fill(im,a+1,t+pitch-2,b-a-1,1,k<4 and base or (blue and hi or base))
          fill(im,a+1,t+1,1,blue and 1 or pitch-3,blue and base or hi)
          if k%4==1 then fill(im,a+1,t+pitch-2,2,1,glint) end
          if blue and k%7==2 then fill(im,a+2,t+2,3,1,hi) end
          if k%5==2 then fill(im,b-2,t+2,2,1,mid) end
          if not blue then pix(im,b,t+pitch-2,shadow) end
        end
      end
    end
  end
  -- Lis kayu berbayang dan pertemuan ujung kasau.
  post(im,x+2,y+4,edge-y-4,6)
  post(im,right-7,y+4,foot-y-4,6)
  if shed then
    post(im,shed,edge,foot-edge,5)
    bar(im,shed,foot,right-shed,5)
  end
  bar(im,x+1,edge,(shed or right)-x-1,5)
  box(im,x,y+1,w,6,beam)
  fill(im,x+1,y+2,w-2,2,wood)
  fill(im,x+3,y+1,w-6,1,light)
  for _,d in ipairs({-1,1}) do
    for i=0,31 do
      local a=d==1 and x+i or right-i
      local b=y+i//16
      fill(im,a,b,1,5,wood)
      pix(im,a,b,ink)
      pix(im,a,b+1,light)
      if i==0 then fill(im,a,b,1,6,ink) end
    end
  end
end

-- Batu potong dengan tepi terang, nat berselang-seling dan muka undakan.
local pale,slab=rgb(0xd2c6b9),rgb(0xb7aca3)
local function course(im,x,y,w,h,n,shift)
  fill(im,x,y,w,h,dark)
  for i=-shift,w-1,n do
    local a,b=math.max(i+1,1),math.min(i+n-1,w-2)
    local len=b-a+1
    if len>2 then
      local face=(i+y)%5<2 and ash or slab
      fill(im,x+a,y+1,len,h-2,face)
      fill(im,x+a+1,y+1,len-2,1,pale)
      fill(im,x+a,y+2,1,h-3,slab)
      fill(im,x+a,y+h-1,len,1,stone)
      pix(im,x+b,y+h-2,stone)
      if len>12 and h>6 then
        local k=(i*7+y)%9
        fill(im,x+a+2+k,y+3,3,1,face==ash and slab or ash)
        pix(im,x+a+5+k,y+4,ash)
        if k<4 then
          pix(im,x+b-1,y+h-3,stone)
          pix(im,x+b-2,y+h-3,pale)
        end
      end
    end
  end
end
local function apron(im,s)
  local x,y,w,h=s.left,s.top,s.w-s.left*2+1,s.h-1-s.top
  if s.ground=="gravel" then
    -- Ballast tanpa bibir atau undakan melintang di jalur lori.
    fill(im,x,y,w,h,umber)
    for j=0,h-1 do
      for i=0,w-1 do
        local k=(i*53+j*31+i*j*3)%83
        if k<6 and i<w-2 then
          fill(im,x+i,y+j,2,1,k<3 and stone or dark)
          if j>0 then pix(im,x+i,y+j-1,k<3 and ash or sand) end
        end
      end
    end
    return
  end
  if s.ground=="steps" then
    -- Palier batu di muka gerbang dan empat anak tangga diapit tembok pipi.
    for j=0,2 do course(im,x,y+j*7,w,7,17,(j%2)*8) end
    masonry(im,x,y+21,w,h-21)
    for j=0,3 do course(im,46,y+21+j*4,69,4,18,j%2*9) end
    return
  end
  if s.ground=="forge" then
    fill(im,x,y,w,h,stone)
    for j=0,4 do
      local a=x
      local t=y+j*h//5
      while a<x+w do
        local n=math.min(x+w-a,9+(a*3+j*5)%12)
        if n>3 then
          local b=y+(j+1)*h//5-1
          local c=(j+a)%3==0 and ash or slab
          fill(im,a+1,t+1,n-2,b-t,c)
          fill(im,a+2,t,n-4,1,pale)
          if n>6 then
            fill(im,a+n-2,b-1,1,2,stone)
            fill(im,a+2,t+2,n//3,1,ash)
            pix(im,a+1,b,stone)
          end
        end
        a=a+n
      end
    end
    return
  end
  local rise=s.ground=="dock" and 5 or 2
  local depth=h-rise
  for j=0,3 do
    local dy=j*depth//4
    course(im,x,y+dy,w,(j+1)*depth//4-dy,17,(j%2)*8)
  end
  if rise>2 then
    masonry(im,x,y+depth,w,rise)
    course(im,(s.w-s.gap)//2,y+depth-4,s.gap+1,9,24,0)
  else
    fill(im,x,y+depth,w,1,stone)
    fill(im,x,y+depth+1,w,1,deep)
  end
end
local barrels=Image{fromFile=png.."industrial_row_front_railing.png"}
local function barrel(im,x,y,water)
  stamp(im,barrels,16,192,18,23,x,y)
  if water then
    fill(im,x+2,y+2,14,4,deep)
    fill(im,x+3,y+2,12,3,slate[terra])
    fill(im,x+5,y+3,5,1,slate[sun])
    fill(im,x+4,y+4,2,1,chalk)
    fill(im,x+11,y+3,2,1,silver)
  end
end
local function doors(im,x,y,w,h)
  box(im,x,y,w,h,ink)
  for d=0,1 do
    local a=x+2+d*(w//2)
    local n=w//2-3
    for i=0,n-1 do
      fill(im,a+i,y+3,1,h-4,i%5==0 and grain or wood)
      if i%5==1 then fill(im,a+i,y+6+i%8,1,6,light) end
    end
    for _,b in ipairs({y+6,y+h-7}) do
      local p=d==0 and a-2 or a+4
      box(im,p,b,n-2,4,iron,deep)
      fill(im,p+1,b+1,n-4,1,steel)
      for _,u in ipairs({p+2,p+n-5}) do pix(im,u,b+1,slab) end
    end
    if h>30 then
      local handle=d==0 and a+n-6 or a+1
      box(im,handle,y+h//2,5,6,steel,deep)
      pix(im,handle+2,y+h//2+1,pale)
      fill(im,handle+2,y+h//2+2,1,2,deep)
    end
  end
  bar(im,x-3,y-2,w+6,6)
end

-- Kisi gelas, bingkai luar dan ambang jendela.
local function lattice(im,x,y,panes,h)
  local w=panes*7+5
  box(im,x,y,w,h,grain)
  for j=0,panes-1 do
    local a=x+2+7*j
    box(im,a,y+2,8,h-4,slate[terra],deep)
    for k=0,4 do
      pix(im,a+1+k,y+8-k,slate[sun])
      pix(im,a+1+k,y+9-k,slate[rust])
    end
    fill(im,a+4,y+3,1,h-6,deep)
    for v=y+6,y+h-4,4 do fill(im,a+1,v,6,1,deep) end
  end
  bar(im,x-1,y+h-2,w+2,4)
end
local function knee(im,x,y,d,n)
  for i=0,n do
    local b=y+n-i-math.floor(0.9*i*(n-i)/n)-1
    fill(im,x+d*i,b,1,5,ink)
    fill(im,x+d*i,b+1,1,3,beam)
    pix(im,x+d*i,b+1,wood)
  end
end
local function jetty(im,cx,y,posts)
  local x=cx-69
  box(im,x,y,139,28,shade)
  fill(im,x+2,y+4,135,22,plaster)
  bar(im,x,y+14,139,4)
  for _,dx in ipairs(posts) do post(im,cx+dx-2,y,27,5) end
  for _,d in ipairs({-1,1}) do
    brace(im,cx+d*64,y+2,-d,21)
  end
  for i=-4,4 do
    local a=cx+i*15
    box(im,a-3,y+26,7,7,beam)
    fill(im,a-2,y+27,4,4,oak)
    fill(im,a-2,y+28,4,1,light)
  end
  bar(im,x-1,y+24,141,5)
end
local function crest(im,x,y)
  for _,d in ipairs({-1,1}) do
    for i=-12,12 do
      local a=x+d*i
      fill(im,a,y+i,1,4,deep)
      fill(im,a,y+i+1,1,2,i<8 and steel or wood)
      pix(im,a,y+i+1,i<8 and chalk or gold)
    end
    for i=-3,3 do fill(im,x+d*(8+i),y+8-i,1,3,ink) end
    for i=-3,3 do pix(im,x+d*(8+i),y+9-i,lit) end
    box(im,x+d*12-1,y+12,3,3,gold)
  end
  for i=-8,8 do
    local a=math.abs(i)
    local t=y-8+math.min(3,a//2)
    local b=y+10-math.floor(a*a*0.13)
    fill(im,x+i,t,1,b-t+1,ink)
    if a<8 then fill(im,x+i,t+1,1,b-t-1,i<=0 and lit or gold) end
    if a<6 then fill(im,x+i,t+3,1,b-t-5,i<=0 and scarlet or wine) end
  end
  for j=-4,5 do
    local d=math.max(0,2-math.abs(j)//2)
    fill(im,x-d,y+j,2*d+1,1,lit)
  end
  fill(im,x,y-2,1,5,chalk)
end
local function arch(im,x,y)
  -- Batu baji mengikuti lingkaran luar dan dalam busur.
  for i=-20,20 do
    local a=math.abs(i)
    for j=-20,17 do
      local r=math.sqrt(i*i+math.min(0,j)^2)
      local angle=math.atan(j,i)
      local seam=j<0 and (angle*11/math.pi)%1<0.085 or j>=0 and j%6==0
      local c
      if r<=14 then
        c=a==0 and deep or (a%4==0 and grain or wood)
        if r>13 or j==17 then c=ink
        elseif a%4==1 and j%9<5 then c=light end
      elseif r<=20 then
        c=ash
        if seam or r>=19.5 or r<15.5 then c=deep
        elseif r>18.5 then c=pale elseif r<16.5 then c=stone end
      end
      if c then pix(im,x+i,y+j,c) end
    end
  end
  for _,d in ipairs({-1,1}) do
    local a=x+d*17
    box(im,a-4,y-1,9,4,slab,deep)
    box(im,a-4,y+13,9,5,ash,deep)
    for _,b in ipairs({y-4,y+9}) do
      local s=d<0 and x-14 or x+4
      box(im,s,b,11,3,iron,deep)
      for i=1,9,4 do pix(im,s+i,b+1,silver) end
    end
    box(im,x+d*4-2,y+2,5,5,steel,deep)
    pix(im,x+d*4,y+4,deep)
    pix(im,x+d*4,y+3,slab)
    for i=3,11,4 do pix(im,x+d*i,y,deep) end
  end
end
local function cheek(im,x)
  masonry(im,x-7,143,15,21)
  for j=0,2 do course(im,x-7,139+j*5,15,6,16,0) end
  box(im,x-8,152,17,5,slab,deep)
  fill(im,x-7,153,15,1,pale)
  -- Keranjang besi tempa dan tiga lidah api.
  for i,v in ipairs({3,6,8,6,4,7,10,13,9,7,6,8,6,4,2}) do
    fill(im,x+i-8,143-v,1,v,terra)
    fill(im,x+i-8,143-v*2//3,1,v*2//3,lit)
    fill(im,x+i-8,143-v//3,1,v//3,chalk)
  end
  for j=0,8 do
    local r=8-j//3
    fill(im,x-r,142+j,2*r+1,1,deep)
    for k=-1,1 do fill(im,x+k*4-1,142+j,2,1,j<3 and lit or j<6 and terra or iron) end
  end
  for _,j in ipairs({141,147,151}) do
    local r=j==141 and 10 or 7
    box(im,x-r,j,2*r+1,3,steel,deep)
  end
end
local function arena(pf,bd,fr,rf)
  roof(rf,3,1,155,9,7,true)
  masonry(bd,14,100,133,42)
  jetty(bd,80,75,{-67,-48,-24,-15,0,15,24,48,67})
  for _,d in ipairs({-1,1}) do
    lattice(bd,80+37*d-12,78,3,19)
    brace(bd,80+d*13,78,d,9)
    local a=80+d*26
    masonry(bd,a-4,106,9,36)
    for _,y in ipairs({106,135}) do
      box(bd,a-6,y,13,7,ash,deep)
      fill(bd,a-5,y+1,11,2,slab)
    end
    cheek(fr,80+d*41)
  end
  crest(bd,80,86)
  arch(bd,80,124)
end

local function hearth(im,x,y)
  masonry(im,x-18,y,37,43)
  for i=-14,14 do
    local h=math.floor(math.sqrt(196-i*i))
    fill(im,x+i,y+21-h,1,15+h,deep)
    if math.abs(i)<13 then fill(im,x+i,y+23-h,1,12+h,red) end
    if math.abs(i)<11 then fill(im,x+i,y+26-h,1,8+h,ink) end
  end
  local flames={4,7,9,13,10,9,12,14,19,18,16,13,11,7,9,12,11,8,6,4,3}
  for i,h in ipairs(flames) do
    local a=x-11+i
    fill(im,a,y+35-h,1,h,terra)
    fill(im,a,y+36-h,1,h-1,gold)
    fill(im,a,y+35-h//2,1,h//2,lit)
    fill(im,a,y+35-h//3,1,h//3,chalk)
  end
  box(im,x-20,y+34,41,6,stone,deep)
  fill(im,x-19,y+35,39,1,ash)
  fill(im,x-10,y+35,21,1,sun)
  fill(im,x-7,y+35,13,1,lit)
  box(im,x-20,y,41,5,stone,deep)
  fill(im,x-19,y+1,39,1,ash)
end
local function anvil(im,x,y)
  box(im,x-8,y+9,18,10,oak)
  for i=-6,7,4 do fill(im,x+i,y+11,1,7,light) end
  fill(im,x-6,y+18,14,2,ink)
  fill(im,x-5,y+18,12,1,grain)
  fill(im,x-7,y+11,16,2,sand)
  for j,w in ipairs({25,24,22,20,16,12,10,10,12,16,18}) do
    local a=x+1-w//2-math.max(0,5-j)
    fill(im,a,y+j-1,w,1,deep)
    if j>1 and j<11 then fill(im,a+1,y+j-1,w-2,1,j==2 and ash or iron) end
    if j>2 and j<10 then fill(im,a+1,y+j-1,3,1,steel) end
  end
end
local function chimney(im,x)
  -- Sumbu asap sejajar mulut tungku. Kaki batu melebar di atas pelat timah.
  box(im,x-17,54,35,7,steel,deep)
  fill(im,x-16,58,33,1,silver)
  for j=0,7 do
    local r=9+j//2
    local y=10+j*6
    masonry(im,x-r,y,2*r+1,7)
    fill(im,x-r+1,y+1,2,4,ash)
    fill(im,x+r-3,y+1,3,5,dark)
    if j%2==0 then
      fill(im,x-4,y+1,1,5,deep)
      fill(im,x+1,y+1,1,5,stone)
      fill(im,x,y+1,4,1,ash)
    end
  end
  box(im,x-12,2,25,11,ash,deep)
  fill(im,x-11,3,23,5,slab)
  fill(im,x-11,9,23,1,stone)
  box(im,x-8,4,17,4,deep,ink)
  fill(im,x-6,7,13,1,grain)
  fill(im,x-9,3,19,1,pale)
end
local function open_leaf(im,x,y,d,w,h,drop)
  for i=0,w-1 do
    local a=x+d*i
    local b=y+i*drop//w
    fill(im,a,b,1,h,ink)
    if i>0 and i<w-1 then
      fill(im,a,b+1,1,h-2,i%3==0 and grain or wood)
      for _,v in ipairs({2,h-6,3+(h-9)*i//w}) do
        fill(im,a,b+v,1,4,beam)
        pix(im,a,b+v,light)
      end
      if i==2 then fill(im,a,b+2,1,h-4,oak) end
    end
  end
end
local function blacksmith(pf,bd,fr,rf)
  local cx=52
  roof(rf,3,12,162,10,7,false)
  chimney(rf,cx)
  masonry(bd,9,92,150,52)
  -- Pintu lipat membingkai ruang tungku yang lebih dalam dari fasad.
  box(bd,21,95,52,49,deep)
  fill(bd,22,132,50,12,dark)
  for i=0,2 do fill(bd,24,134+i*5,44,1,stone) end
  hearth(bd,cx,94)
  -- Ububan kulit berlipat dengan pipa menuju api.
  for j=0,15 do
    local w=16-math.abs(j-7)
    fill(bd,23,105+j,w,1,ink)
    fill(bd,24,105+j,w-2,1,j%4==0 and sand or grain)
  end
  for j=0,2 do stroke(bd,34,111+j,42,115+j,j==0 and steel or iron) end
  stroke(bd,26,102,34,109,light)
  stroke(bd,26,103,34,110,wood)
  stroke(bd,27,119,35,114,light)
  post(bd,21,102,35,4)
  for _,x in ipairs({21,69}) do post(bd,x,97,47,5) end
  bar(bd,18,93,59,6)
  open_leaf(bd,25,99,-1,17,43,6)
  open_leaf(bd,69,99,1,17,43,6)
  -- Jendela perkakas di atas dinding bawah dari batu.
  box(bd,85,93,73,32,plaster)
  bar(bd,85,122,74,4)
  for _,x in ipairs({84,123,153}) do post(bd,x,93,51,6) end
  box(bd,129,99,24,45,beam)
  for i=0,4 do
    fill(bd,131+4*i,103,3,39,wood)
    fill(bd,131+4*i,105+i*3,1,14,light)
  end
  bar(bd,127,97,28,6)
  for _,y in ipairs({108,134}) do
    box(bd,139,y,14,4,iron,deep)
    fill(bd,141,y+1,10,1,steel)
    pix(bd,149,y+1,silver)
  end
  box(bd,132,121,5,6,steel,deep)
  pix(bd,134,123,slab)
  box(bd,95,99,22,22,deep)
  bar(bd,92,97,28,4)
  bar(bd,93,119,26,4)
  open_leaf(bd,96,101,-1,8,18,0)
  open_leaf(bd,115,101,1,8,18,0)
  fill(bd,97,104,17,2,oak)
  for _,x in ipairs({100,106}) do
    fill(bd,x,103,2,13,light)
    box(bd,x-2,x==100 and 109 or 106,6,5,steel,iron)
    fill(bd,x-1,x==100 and 110 or 107,4,1,silver)
  end
  stroke(bd,110,106,114,116,silver)
  stroke(bd,114,106,110,116,steel)
  -- Bak batu bara, tong celup dan paron di luar bukaan tengah.
  masonry(fr,8,144,28,17)
  box(fr,8,141,28,12,slab,deep)
  fill(fr,10,143,24,8,deep)
  for i=0,10 do
    local a,b=10+i%5*4,142+i//5*3-(i%3)
    box(fr,a,b,6,5,iron,deep)
    fill(fr,a+1,b+1,3,1,steel)
  end
  fill(fr,9,151,26,1,pale)
  barrel(fr,39,136,true)
  anvil(fr,125,142)
end

local function timber(im,x,y)
  for j=0,2 do
    local a,b=x+j*2,y-j*5
    local w=35-j*3
    box(im,a,b,w,6,wood)
    fill(im,a+1,b+1,w-2,1,sun)
    fill(im,a+4+j*3,b+3,8,1,oak)
    box(im,a+w-7,b,7,6,sand)
    fill(im,a+w-6,b+1,5,1,shade)
    pix(im,a+w-4,b+3,oak)
  end
end
local function wheel(im,x,y)
  for j=-10,10 do
    for i=-10,10 do
      local r=i*i+j*j
      if r<=110 and r>=53 then
        local c=(r>89 or r<63) and deep or (j<0 and sand or wood)
        pix(im,x+i,y+j,c)
      end
    end
  end
  for _,v in ipairs({{0,8},{6,6},{8,0},{6,-6}}) do
    local a,b=v[1],v[2]
    stroke(im,x-a+1,y-b+1,x+a+1,y+b+1,ink)
    stroke(im,x-a,y-b,x+a,y+b,light)
  end
  box(im,x-2,y-2,5,5,wood,deep)
  pix(im,x,y,slab)
end
local function carpenter(pf,bd,fr,rf)
  roof(rf,1,1,154,9,6,false,101)
  box(bd,8,65,97,47,shade)
  fill(bd,10,69,90,34,plaster)
  masonry(bd,8,102,97,10)
  bar(bd,8,97,45,6)
  for _,x in ipairs({8,49,99}) do post(bd,x,65,47,7) end
  for _,x in ipairs({12,52}) do
    local d=x==12 and 1 or -1
    knee(bd,x,66,d,14)
    brace(bd,x,88,d,11)
  end
  lattice(bd,19,76,3,19)
  doors(bd,56,71,43,41)
  -- Papan kering di belakang meja, dalam naungan kanopi.
  fill(bd,105,81,42,29,deep)
  fill(bd,106,108,40,7,umber)
  timber(bd,107,102)
  for _,a in ipairs({114,137}) do post(bd,a,105,12,4) end
  bar(bd,110,101,32,6)
  fill(bd,111,102,30,2,sand)
  fill(bd,112,102,25,1,shade)
  box(bd,130,104,7,6,wood)
  fill(bd,132,106,3,1,silver)
  box(bd,118,97,11,5,wood)
  fill(bd,121,96,4,2,iron)
  for _,x in ipairs({101,142}) do
    post(bd,x,83,36,7)
    knee(bd,x+3,84,x==101 and 1 or -1,10)
    box(bd,x-1,114,9,6,stone,deep)
    fill(bd,x,115,7,1,slab)
  end
  -- Papan panjang di atas pengganjal, kuda-kuda dan roda berjeruji.
  for _,x in ipairs({15,42}) do post(fr,x,114,14,5) end
  for i=0,3 do
    local a=9+i%3*2
    local b=121-i*4
    box(fr,a,b,41-i,5,wood)
    fill(fr,a+1,b+1,39-i,1,shade)
    fill(fr,a+6+i*4,b+2,9,1,light)
    fill(fr,a+35-i,b+1,3,3,sand)
  end
  bar(fr,108,122,20,4)
  for _,x in ipairs({108,126}) do
    for _,d in ipairs({-1,1}) do
      for i=0,12 do
        local a=x+d*(i//3)
        fill(fr,a-1,115+i,4,1,ink)
        fill(fr,a,115+i,2,1,d<0 and light or grain)
      end
    end
  end
  box(fr,103,112,29,6,wood)
  fill(fr,104,113,27,2,sand)
  wheel(fr,138,119)
end

local function crate(im,x,y,n)
  box(im,x,y,n,n,oak)
  for i=2,n-3,4 do fill(im,x+i,y+1,1,n-2,grain) end
  for i=1,n-2 do
    fill(im,x+i,y+n-i-2,1,3,ink)
    pix(im,x+i,y+n-i-1,sand)
  end
  for _,i in ipairs({1,n-3}) do
    fill(im,x+1,y+i,n-2,2,wood)
    fill(im,x+i,y+1,2,n-2,wood)
    fill(im,x+1,y+i,n-2,1,sand)
    pix(im,x+2,y+i,ink)
    pix(im,x+n-3,y+i,ink)
  end
end
local function hoist(im,x,y)
  box(im,x-5,y,11,8,sand)
  box(im,x-3,y+2,7,4,wood)
  -- Roda besi pada sepasang pelat gantung.
  for j=-5,5 do
    local r=math.floor(math.sqrt(29-j*j))
    fill(im,x-r,y+10+j,2*r+1,1,deep)
    if r>2 then fill(im,x-r+1,y+10+j,2*r-1,1,j<0 and silver or steel) end
    if r>3 then fill(im,x-r+2,y+10+j,2*r-3,1,iron) end
  end
  box(im,x-2,y+8,5,5,gold,deep)
  pix(im,x-1,y+9,lit)
  fill(im,x-1,y+15,3,9,ink)
  for j=15,23 do pix(im,x,y+j,j%3==0 and oak or lit) end
  box(im,x-3,y+21,7,4,steel,deep)
  local hook={{0,24},{1,25},{2,26},{2,27},{1,28},{0,29},{-1,29},{-2,29},{-3,28},{-4,27},{-4,26}}
  for _,p in ipairs(hook) do fill(im,x+p[1]-1,y+p[2]-1,3,3,deep) end
  for _,p in ipairs(hook) do
    pix(im,x+p[1],y+p[2],silver)
  end
end
local function sack(im,x,y)
  for j,r in ipairs({4,3,2,3,5,6,7,7,8,8,8,8,8,7,6}) do
    fill(im,x-r,y+j,2*r+1,1,grain)
    if j<15 then
      fill(im,x-r+1,y+j,2*r-1,1,sand)
      if j>3 and j<13 then fill(im,x-r+2,y+j,r+1,1,shade) end
      if j>5 and j<11 then fill(im,x-r+3,y+j,2,1,plaster) end
    end
  end
  fill(im,x-3,y+3,7,1,beam)
  fill(im,x+1,y+6,1,4,light)
end
local function warehouse(pf,bd,fr,rf)
  roof(rf,3,1,151,9,7,true)
  masonry(bd,12,98,133,37)
  jetty(bd,78,75,{-67,-51,-36,-19,19,36,51,67})
  doors(bd,55,103,47,32)
  for _,x in ipairs({38,118}) do
    box(bd,x-8,110,17,15,ash,deep)
    box(bd,x-6,112,13,12,deep,stone)
    for i=-4,4,4 do fill(bd,x+i,113,1,10,silver) end
    fill(bd,x-5,117,11,1,steel)
    fill(bd,x-8,124,17,1,slab)
  end
  doors(bd,62,76,33,24)
  bar(bd,56,99,45,5)
  -- Potongan melintang balok pendek yang keluar tepat dari tritisan.
  post(bd,74,75,8,9)
  fill(bd,76,75,3,6,wood)
  hoist(bd,78,78)
  for j=0,2 do
    stroke(bd,83,85+j,101,99+j,j==1 and sand or grain)
  end
  crate(fr,10,132,19)
  crate(fr,28,133,18)
  crate(fr,12,117,16)
  barrel(fr,128,128)
  barrel(fr,112,126)
  sack(fr,122,134)
  sack(fr,112,137)
end

-- Batu bersegi dengan tiga tingkat pencahayaan.
local moss,leaf,grass=rgb(0x3d5b1e),rgb(0x7d9255),rgb(0x566b39)
-- Bidang pecahan batu dibatasi poligon piksel, diisi sepanjang garis mendatar.
local function facet(im,c,pts)
  local lo,hi=im.height,0
  for _,p in ipairs(pts) do lo=math.min(lo,p[2]); hi=math.max(hi,p[2]) end
  for y=lo,hi-1 do
    local cuts={}
    local prev=pts[#pts]
    for _,p in ipairs(pts) do
      if (prev[2]>y)~=(p[2]>y) then
        cuts[#cuts+1]=math.floor(p[1]+(prev[1]-p[1])*(y-p[2])/(prev[2]-p[2])+0.5)
      end
      prev=p
    end
    table.sort(cuts)
    for i=1,#cuts,2 do fill(im,cuts[i],y,cuts[i+1]-cuts[i]+1,1,c) end
  end
end
local granite,loam,lichen=rgb(0x847873),rgb(0x56463e),rgb(0xa5b569)
local function crag(im,x,y,w,h,seed)
  local a,b=x+w,y+h
  local m=x+w//2+seed%5-2
  local t=y+h//3
  local v=seed%4
  facet(im,deep,{{x,t},{x+5,y+3},{a-7,y},{a-1,t-2},{a,b-6},{a-6,b},{x+3,b-2}})
  facet(im,v==2 and loam or dark,{{x+1,t},{a-6,y+3},{a-1,b-6},{a-7,b-1},{x+4,b-3}})
  facet(im,v==1 and umber or stone,{{x+1,t},{m,y+2},{a-5,t-2},{m+4,b-6},{x+4,b-4}})
  facet(im,granite,{{x+1,t},{m,y+2},{m-3,t+3},{x+4,b-5}})
  facet(im,ash,{{x+1,t},{x+6,y+4},{a-8,y+1},{a-4,t-3},{m,t+1}})
  stroke(im,x+5,t-2,m,y+3,slab)
  stroke(im,m+1,t,m+3,t+3,dark)
  stroke(im,m+3,t+3,m,t+6,dark)
  if v~=1 then
    stroke(im,a-4,t,a-3,t+4,granite)
    stroke(im,x+6,b-6,m-1,b-8,ash)
  end
  if seed%3~=0 then
    for i=3,w-5 do
      local dy=math.max(0,(w-6-i)//5,5-i,i-w+8)
      local u=x+i
      local top=y+dy
      local len=3+(i+seed)%7//2+(i//5+seed)%3
      fill(im,u,top,1,len,moss)
      fill(im,u,top+1,1,len-2,grass)
      fill(im,u,top+1,1,i%3==0 and 2 or 1,leaf)
      if (i+seed)%7==0 then pix(im,u,top+1,lichen) end
    end
  end
end

local function lamp(im,x,y)
  fill(im,x-1,y,3,7,ink)
  box(im,x-5,y+6,11,13,clay,deep)
  box(im,x-4,y+7,9,11,gold)
  fill(im,x-2,y+9,5,7,lit)
  fill(im,x-1,y+10,2,5,chalk)
  box(im,x-6,y+4,13,4,steel,deep)
  box(im,x-5,y+17,11,4,iron,deep)
end
local function rails(im,top,bottom)
  for j=top,bottom do
    local k=(j-96)%7
    local dim=j<101
    if k<4 then
      fill(im,55,j,39,1,({ink,dim and oak or light,grain,ink})[k+1])
    end
    for _,x in ipairs({62,83}) do
      if k==1 then fill(im,x-2,j,8,2,iron) end
      fill(im,x,j,4,1,deep)
      pix(im,x+1,j,dim and stone or slab)
      pix(im,x+2,j,dim and dark or steel)
    end
  end
end
local function log_end(im,x,y)
  for j=-3,3 do
    local r=math.floor(math.sqrt(12-j*j))
    fill(im,x-r,y+j,2*r+1,1,deep)
    if r>=2 then fill(im,x-r+1,y+j,2*r-1,1,j<0 and shade or sand) end
  end
  fill(im,x-1,y,2,2,oak)
end
local function mine(pf,bd,fr,rf)
  -- Tebing memeluk portal. Bagian bibir batu di depan ujung atas gelondongan.
  facet(rf,dark,{{7,72},{17,40},{38,21},{65,8},{105,17},{133,42},{143,70},{111,75},{34,75}})
  for _,p in ipairs({{29,18,36,28,1},{46,9,29,32,6},{65,3,36,30,4},
      {91,12,26,28,5},{105,22,24,30,3},{16,31,29,38,2},{7,47,24,31,6},
      {117,42,25,38,7}}) do crag(rf,table.unpack(p)) end
  fill(rf,35,34,79,26,deep)
  for i=-5,5 do
    local a=74+7*i
    for j=0,19 do
      local x=a+math.floor(i*(j-19)/11)
      local y=38+j
      fill(rf,x-4,y,8,1,deep)
      fill(rf,x-3,y,6,1,j<7 and grain or oak)
      fill(rf,x-2,y,3,1,j<7 and oak or light)
      if j>8 and (j+i)%9<7 then pix(rf,x-2,y,sand) end
    end
    log_end(rf,a,57)
  end
  for _,p in ipairs({{28,23,25,26,3},{46,16,34,29,5},{72,14,27,27,3},
      {93,24,23,22,1},{108,36,23,34,6},{18,41,22,35,7}}) do
    crag(rf,table.unpack(p))
  end
  -- Sisakan ambang utuh di Body, termasuk saat tebing memudar.
  fill(rf,32,58,85,18,0)
  fill(bd,16,62,117,46,dark)
  for _,p in ipairs({{4,64,30,30,4},{23,65,26,37,6},{6,89,24,22,3},
      {23,94,28,20,5},{102,63,25,35,5},{119,72,24,27,3},
      {100,86,26,28,6},{119,93,21,18,1}}) do crag(bd,table.unpack(p)) end
  local abyss,depth,shadow=rgb(0x15141b),rgb(0x211a20),rgb(0x422b24)
  fill(bd,43,64,63,50,abyss)
  -- Tiga bingkai makin gelap ke dalam. Rel tetap sejajar.
  for i=0,2 do
    local a=48+i*6
    local b=68+i*5
    local c=({light,oak,shadow})[i+1]
    local e=({grain,shadow,depth})[i+1]
    box(bd,a,b,149-2*a,46-i*6,abyss,e)
    for _,d in ipairs({-1,1}) do
      local x=d<0 and a or 148-a
      for k=0,4 do
        fill(bd,x-d*k,b,1,45-i*6,k==1 and c or e)
        stroke(bd,x-d*12,b+k,x,b+k+12,k==1 and c or e)
      end
    end
    fill(bd,a,b,149-2*a,5,e)
    fill(bd,a+1,b+1,147-2*a,1,c)
  end
  fill(bd,48,104,53,10,loam)
  for j=0,4 do
    for _,d in ipairs({-1,1}) do
      stroke(bd,74+d*25,82+j*5,74+d*17,84+j*4,shadow)
    end
  end
  rails(bd,92,113)
  rails(pf,100,134)
  for _,x in ipairs({36,101}) do
    post(bd,x,62,51,12)
    fill(bd,x+2,65,7,43,wood)
    fill(bd,x+2,67,2,40,light)
    fill(bd,x+6,83,1,17,oak)
    box(bd,x-1,106,14,8,stone,deep)
    fill(bd,x,107,12,2,ash)
    brace(bd,x==36 and 61 or 87,66,x==36 and -1 or 1,15)
  end
  bar(bd,32,58,85,10)
  fill(bd,33,60,83,4,wood)
  fill(bd,35,60,78,1,sand)
  fill(bd,56,63,16,1,oak)
  for _,x in ipairs({41,107}) do
    box(bd,x-3,60,7,12,iron,deep)
    for _,y in ipairs({62,69}) do fill(bd,x-1,y,2,1,silver) end
    lamp(bd,x,71)
  end
  -- Peti terbuka dengan pecahan bijih tembaga.
  box(fr,10,106,36,23,grain)
  fill(fr,12,108,32,8,deep)
  for i=0,7 do
    local x=13+i*4
    local y=109-(i*7)%5
    facet(fr,iron,{{x-1,y+4},{x+2,y},{x+6,y+2},{x+5,117},{x,117}})
    stroke(fr,x,y+3,x+2,y,ash)
    fill(fr,x+2,y+2,3,3,i%2==0 and terra or steel)
    fill(fr,x+2,y+2,2,1,i%2==0 and lit or slab)
  end
  for j=0,2 do bar(fr,10,115+j*4,36,5) end
  for _,x in ipairs({11,39}) do
    post(fr,x,113,16,6)
    for _,y in ipairs({115,125}) do pix(fr,x+3,y,silver) end
  end
  -- Gelondongan mengarah serong ke belakang, ujung bulat terlihat di depan.
  for j=0,2 do
    for i=0,3-j do
      local a=112+7*i+j*3
      local b=126-j*6
      for k=-3,3 do
        local c=({deep,sand,light,wood,oak,grain,deep})[k+4]
        stroke(fr,a+k-11,b-13,a+k,b,c)
        stroke(fr,a+k-11,b-14,a+k,b-1,c)
      end
    end
    for i=0,3-j do
      log_end(fr,112+7*i+j*3,126-j*6)
    end
  end
end

local specs = {
  {name="kbw_arena",w=160,h=166,left=6,top=128,gap=48,ground="steps",draw=arena},
  {name="kbw_blacksmith",w=168,h=168,left=6,top=130,gap=48,ground="forge",draw=blacksmith},
  {name="kbw_carpenter",w=156,h=136,left=6,top=98,gap=44,draw=carpenter},
  {name="kbw_mine",w=148,h=136,left=8,top=100,gap=44,ground="gravel",draw=mine},
  {name="kbw_warehouse",w=156,h=158,left=6,top=121,gap=48,ground="dock",draw=warehouse},
  {name="industrial_row",w=224,h=220},
}
local function build(s)
  local spr=Sprite(s.w,s.h,ColorMode.RGB)
  local a={}
  for i=1,4 do a[i]=Image(s.w,s.h,ColorMode.RGB) end
  apron(a[1],s)
  s.draw(table.unpack(a))
  -- Pisahkan siluet atap dari dinding agar tidak tergambar dua kali saat memudar.
  for px in a[4]:pixels() do
    if app.pixelColor.rgbaA(px())==255 then pix(a[2],px.x,px.y,0) end
  end
  -- Celah akses dan batas lantai harus cocok dengan data adegan.
  local file=assert(io.open(dir.."../../../godot/maps/buildings/layered_"..s.name..".tscn"))
  local scene=file:read("*a")
  file:close()
  local l,r=(s.w-s.gap)//2,(s.w+s.gap)//2
  assert(scene:find(("stairs_gap_x = Vector2(%d, %d)"):format(l,r),1,true))
  assert(scene:find(("polish_bounds = Rect2(%d, %d, %d, %d)"):format(
    s.left,s.top,s.w-2*s.left,s.h-2-s.top),1,true))
  -- Periksa keempat tapak benda depan pada koordinat gambar asli.
  local footprints=0
  for x,y,id in scene:gmatch('position = Vector2%((%-?%d+), (%-?%d+)%)%s+shape = SubResource%("RectangleShape2D_([%w_]+)"%)') do
    if id:match("^rail_") or id:match("^side_") then
      local w,h=scene:match('id="RectangleShape2D_'..id..'"%]%s+size = Vector2%((%d+), (%d+)%)')
      local cx,cy=s.w//2+tonumber(x),s.h-7+tonumber(y)
      local hw,hh=tonumber(w)//2,tonumber(h)//2
      assert(cx+hw<=l or cx-hw>r,s.name.." akses terhalang")
      local hit=false
      for i=cx-hw,cx+hw-1 do
        if app.pixelColor.rgbaA(a[3]:getPixel(i,cy))==255 then hit=true end
      end
      assert(hit,s.name.." tapak tabrakan kosong "..id)
      footprints=footprints+1
      -- Bayangan kontak di lantai mengikuti tapak, tanpa menambah semi-alpha.
      for j=cy+hh-2,cy+hh do
        for i=cx-hw+1,cx+hw-1 do
          local c=a[1]:getPixel(i,j)
          pix(a[1],i,j,(c==ash or c==pale or c==slab) and stone or dark)
        end
      end
    end
  end
  assert(footprints==4,s.name.." jumlah tapak tidak sesuai")
  for px in a[1]:pixels() do
    local inside=px.x>=s.left and px.x<=s.w-s.left and px.y>=s.top and px.y<=s.h-2
    assert(inside==(app.pixelColor.rgbaA(px())==255),s.name)
  end
  for px in a[3]:pixels() do
    if px.x>=l and px.x<=r then assert(app.pixelColor.rgbaA(px())==0,s.name) end
  end
  for i,name in ipairs(layers) do
    local layer=i==1 and spr.layers[1] or spr:newLayer()
    layer.name=name
    spr:newCel(layer,1,a[i],Point(0,0))
  end
  spr:saveAs(dir..s.name..".aseprite")
  for i,k in ipairs(keys) do a[i]:saveAs(png..s.name.."_"..k..".png") end
  spr:close()
end
local function composite(a)
  local im=Image(a[1].width,a[1].height,ColorMode.RGB)
  for _,layer in ipairs(a) do im:drawImage(layer,Point(0,0)) end
  return im
end
local function audit(im)
  local colors,count,semi,loose={},0,0,0
  for px in im:pixels() do
    local c=px()
    local alpha=app.pixelColor.rgbaA(c)
    if alpha>0 then
      assert(c~=rgb(0x000000),"Piksel hitam murni")
      colors[c]=true
      count=count+1
      if alpha~=255 then semi=semi+1 end
      local linked=false
      for y=math.max(0,px.y-1),math.min(im.height-1,px.y+1) do
        for x=math.max(0,px.x-1),math.min(im.width-1,px.x+1) do
          if (x~=px.x or y~=px.y) and app.pixelColor.rgbaA(im:getPixel(x,y))>0 then linked=true end
        end
      end
      if not linked then loose=loose+1 end
    end
  end
  local n=0
  for _ in pairs(colors) do n=n+1 end
  assert(count>0 and semi==0 and loose==0,("isi %d semi %d lepas %d"):format(count,semi,loose))
  return n,count,semi,loose
end
local function sheet(w,h)
  local im=Image(w,h,ColorMode.RGB)
  im:clear(Color{r=182,g=190,b=151,a=255})
  return im
end
-- Huruf dari atlas proyek, hanya di lembar perbandingan dan rincian lapisan.
local ui=dir.."../../../godot/assets/art/ui/lumina_pixel."
local font=Image{fromFile=ui.."png"}
local glyphs={}
for line in io.lines(ui.."fnt") do
  local id,x,y,w,h,adv=line:match("^char id=(%d+) x=(%d+) y=(%d+) width=(%d+) height=(%d+) .-xadvance=(%d+)")
  if id then glyphs[tonumber(id)]={x=x+0,y=y+0,w=w+0,h=h+0,adv=adv+0} end
end
local function label(im,cx,y,text,c,scale)
  local k=scale or 1
  local width=0
  for i=1,#text do width=width+glyphs[text:byte(i)].adv*k end
  local dx=cx-width//2
  for i=1,#text do
    local g=glyphs[text:byte(i)]
    for j=0,g.h-1 do for u=0,g.w-1 do
      if app.pixelColor.rgbaA(font:getPixel(g.x+u,g.y+j))>127 then
        fill(im,dx+u*k,y+j*k,k,k,c)
      end
    end end
    dx=dx+g.adv*k
  end
end
local labels={"Arena tarung","Pandai besi","Bengkel kayu","Mulut tambang","Gudang","Rumah deret"}
local comp=sheet(950,624)
local split=sheet(960,1214)
local line=rgb(0x939e7a)
fill(comp,0,0,950,38,deep)
fill(comp,322,38,1,586,line)
label(comp,161,11,"Desa Lumina",plaster,2)
label(comp,635,11,"Kota Bawah   /   1:1",plaster,2)
fill(comp,0,351,950,1,line)
fill(split,0,0,960,36,deep)
for i,name in ipairs(layers) do
  label(split,i*240-120,10,name,plaster,2)
  if i<4 then fill(split,i*240,36,1,1178,line) end
end
local report={"bangunan,lapisan,lebar,tinggi,warna_opak,piksel_isi,semi_alpha,piksel_lepas"}
local function place(im,src,cx,bottom)
  im:drawImage(src,Point(cx-src.width//2,bottom-src.height))
end
for i,s in ipairs(specs) do
  if s.draw then build(s) end
  local a=read(s.name)
  local flat=composite(a)
  local function check(im,k)
    assert(im.width==s.w and im.height==s.h)
    report[#report+1]=table.concat({s.name,k,s.w,s.h,audit(im)},",")
  end
  local rowBottom=({212,410,576,742,930,1180})[i]
  for j,layer in ipairs(a) do
    check(layer,layers[j])
    place(split,layer,j*240-120,rowBottom)
  end
  fill(split,0,rowBottom+4,960,19,line)
  label(split,480,rowBottom+9,labels[i].."   /   "..s.w.." x "..s.h,deep)
  check(flat,"Gabungan")
  if s.draw then
    local n=audit(flat)
    assert(n>=25 and n<=40,s.name.." di luar palet 25-40 warna")
    for px in a[2]:pixels() do
      assert(px()==0 or a[4]:getPixel(px.x,px.y)==0,s.name.." dinding menimpa atap")
    end
  end
  local x=({423,614,817,423,614,817})[i]
  local y=i<=3 and 328 or 588
  place(comp,flat,x,y)
  label(comp,x,y+11,labels[i],deep)
end
place(comp,composite(arka),161,328)
place(comp,composite(cot),161,588)
label(comp,161,339,"Rumah Arka",deep)
label(comp,161,599,"Pondok desa",deep)
comp:saveAs(dir.."kbw_perbandingan_1to1.png")
split:saveAs(dir.."kbw_empat_layer.png")
local file=assert(io.open(dir.."kbw_audit.csv","w"))
file:write(table.concat(report,"\n"),"\n")
file:close()
