-- Build from the project root using Lune 0.11.2.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local V, C, CF, E = r.Vector3.new, r.Color3.fromRGB, r.CFrame, r.Enum
local function new(kind, name, parent, props)
    local inst = r.Instance.new(kind)
    inst.Name = name
    for key, value in props or {} do inst[key] = value end
    inst.Parent = parent
    return inst
end

local game = r.Instance.new("DataModel")
local w = game:GetService("Workspace")
local rep = game:GetService("ReplicatedStorage")
local server = game:GetService("ServerScriptService")
local starter = new("StarterPlayerScripts", "StarterPlayerScripts", game:GetService("StarterPlayer"))
game:GetService("StarterPlayer").CameraMinZoomDistance = 11
local level = new("Model", "Level", w)
local details = new("Folder", "Garden", w)
local function group(name) return new("Model", name, details) end
local function piece(parent,name,size,pos,colour,material,solid,kind,rotation)
    return new(kind or "Part", name, parent, {
        Anchored = true, CanCollide = solid == true, CanTouch = solid == true,
        Size = size, CFrame = CF.new(pos) * (rotation or CF.new()),
        Color = colour, Material = E.Material[material or "SmoothPlastic"],
        TopSurface = E.SurfaceType.Smooth, BottomSurface = E.SurfaceType.Smooth,
    })
end
local function box(parent,name,x,y,z,a,b,c,col,mat,solid,yaw)
    return piece(parent,name,V(a,b,c),V(x,y,z),col,mat,solid,nil,CF.Angles(0,math.rad(yaw or 0),0))
end
local jade, amber, blue = C(71,190,126), C(255,201,60), C(85,171,219)
local ink,stone,light,trim = C(42,57,79),C(106,122,142),C(211,219,218),C(255,202,111)
local wood,red,lamp = C(99,60,54), C(185,55,47), C(255,206,125)
local dark,leaf,green = C(22,87,82),C(33,131,109),C(100,166,112)
local grey = C(140,148,155)
box(w,"Floor",0,-.5,-18,60,1,60,grey,"Slate",true)
local spawn = piece(w,"SpawnLocation",V(8,1,8),V(0,.5,5),light,"SmoothPlastic",true,"SpawnLocation")
spawn.Neutral = true
spawn.Duration = 0
local first=box(level,"Platform1",0,1,-12,16,1,16,jade,"SmoothPlastic",true)
level.PrimaryPart=first
box(level,"Platform2",0,4,-30,10,1,10,amber,"SmoothPlastic",true)
box(level,"Platform3",14,7,-30,10,1,10,blue,"SmoothPlastic",true)
for i=1,3 do
    box(level,"Step"..i,5+(i-.5)*4/3,4+i*.75,-30,4/3,1,6,light,"Concrete",true)
end
local function signal(suffix,x,y,color)
    local block=box(w,"ColorBlock"..suffix,x,y,-30,4,4,4,color,"Neon",true)
    new("PointLight","Glow",block,{Color=light,Brightness=.48,Range=9})
    new("RemoteEvent","ChangeColor"..suffix,rep)
end
signal("",0,7,C(239,68,68))
signal("2",14,10,C(59,130,246))

-- Shadows, plinths and trim follow the playable pieces.
local plinths=group("Plinths")
for _,p in {first,level.Platform2,level.Platform3} do
    local x,y,z = p.CFrame.X,p.CFrame.Y,p.CFrame.Z
    local a=p.Size.X
    box(plinths,"Stone",x,(y-.5)/2,z,a-.42,y-.5,a-.42,ink,"Slate",true)
    box(plinths,"Brass",x,y-.68,z,a-.18,.18,a-.18,trim,"Metal")
    if p~=first then
        box(plinths,"Socket",x,y+.75,z,4.6,.5,4.6,ink,"Metal",true)
        for _,k in {-1,1} do
            box(plinths,"Rib",x+k*3.65,y/2,z+4.85,.72,y-.48,.45,stone,"Slate")
        end
    end
end
-- Narrow stones leave the two main jumps optional.
for i=0,3 do
    box(plinths,"Crossing"..i,-3,1.35+.64*i,-20.625-1.25*i,3.8,.65,1.25,light,"Concrete",true)
end
for i=1,3 do
    box(plinths,"EntryStone",0,.14,1.65-i*1.6,5,.28,1.47,light,"Concrete",true)
end
for _,k in {-1,1} do
    box(plinths,"Runway",k*7.5,1.52,-12,.14,.045,15,light,"SmoothPlastic")
    for j=0,2 do
        box(plinths,"Arrow",k*.64,1.55,-8-j*4,.28,.05,1.83,light,"SmoothPlastic",-k*46)
    end
end
local court=group("Courtyard")
box(court,"Foundation",0,-2.55,-18,59.9,3.15,59.9,ink,"Slate")
for _,k in {-1,1} do
    box(court,"Wall",k*29,.85,-18,2,1.7,60,ink,"Slate",true)
    box(court,"Coping",k*29,1.78,-18,2.1,.22,60,stone,"Concrete",true)
    box(court,"EndWall",0,.85,-18+29*k,56,1.7,2,ink,"Slate",true)
    box(court,"EndCap",0,1.78,-18+29*k,56,.22,2.1,stone,"Concrete",true)
    for i=0,6 do
        box(court,"Paving",k*9.8,.055,5-i*7.5,2.9,.11,7.2,stone,"Concrete")
    end
end
for _,pool in {{-19,-16,15,39},{19,-7,15,26},{-2,-41,39,7}} do
    local x,z,a,c=table.unpack(pool)
    box(court,"Pool",x,.075,z,a,.15,c,C(63,164,183),"Glass").Transparency=.12
    for _,k in {-1,1} do
        box(court,"Rim",x+k*a/2,.12,z,.36,.25,c,light,"Concrete")
        box(court,"Rim",x,.12,z+k*c/2,a,.25,.36,light,"Concrete")
    end
    for i=1,9 do
        box(court,"Ripple",x+math.sin(5*i)*a*.31,.166,z+math.cos(i*13)*c*.39,1+i%3,.03,.13,C(167,227,220),"SmoothPlastic",false,i*11)
    end
end

local function lantern(x,z)
    local f=group("Lantern")
    box(f,"Foot",x,.27,z,1.65,.54,1.65,ink,"Slate",true)
    box(f,"Stem",x,1.45,z,.65,2.3,.65,wood,"Wood",true)
    box(f,"Bowl",x,2.56,z,1.45,.29,1.45,ink)
    local wick=box(f,"Flame",x,3.27,z,1,1.25,1,lamp,"Neon")
    new("PointLight","Warm",wick,{Color=lamp,Brightness=1.1,Range=8})
    box(f,"Eave",x,4,z,1.8,.32,1.8,ink)
    box(f,"Cap",x,4.3,z,1.18,.32,1.18,stone)
    box(f,"Finial",x,4.67,z,.38,.42,.38,trim,"Metal")
end
for _,k in {-1,1} do
    for _,z in {2,-7,-18} do lantern(k*8.95,z) end
end
lantern(-8,-33)
lantern(22,-30)

local function gate(x,z,scale)
    local f=group("VermilionGate")
    local function g(n,px,py,a,b,c,col)
        box(f,n,x+px*scale,py*scale,z,a*scale,b*scale,c*scale,col,"Wood",true)
    end
    for _,k in {-1,1} do
        g("Pillar",k*6,7,1.05,14,1.05,red)
        g("Foot",k*6,1.2,1.52,2.4,1.52,ink)
        g("Band",k*6,2.55,1.38,.29,1.38,trim)
        g("Cap",k*6,13.4,1.65,.48,1.65,ink)
        g("Wing",k*9.1,15.2,2,.56,2.15,ink)
        g("Pendant",k*4.45,9,.54,1.9,.54,trim)
    end
    g("Beam",0,10.6,16,.68,.85,red)
    g("Tablet",0,12.12,1.8,2.7,.74,ink)
    g("Lintel",0,14.05,19.5,1,1.65,red)
    g("Roof",0,14.82,20.2,.56,2.2,ink)
    g("Crown",0,15.2,16,.27,1.8,trim)
end
gate(0,-38,1.22)
gate(-19,-24,.72)

local function tree(x,z,s,pink)
    local f=group(pink and "Cherry" or "Cypress")
    box(f,"Island",x,.4,z,s*5,.8,s*4.5,green,"Grass",true,22)
    box(f,"Trunk",x,3*s,z,s,6*s,s,wood,"Wood",true)
    if pink then
        for i,col in {C(185,77,112),C(242,130,151),C(255,171,184),C(255,206,203),C(245,153,182)} do
            local dx=({-2,2,0,-1.2,2.8})[i]
            box(f,"Blossoms",x+dx*s,(5+i*.86)*s,z+math.cos(i*4)*1.5*s,(7-i*.48)*s,2.7*s,5.4*s,col,"SmoothPlastic",false,i*33)
        end
    else
        for i,col in {dark,leaf,green} do
            local a=(8-i*1.6)*s
            box(f,"Needles",x,(3.4+2*i)*s,z,a,s*2.35,a,col,"Grass",false,20*i)
        end
    end
end
for _,v in {{-21,0,1.28,true},{-18,-14,1,false},{-24,-34,1.65,true},{-13,-41,.93,false},{24,-40,1.65,false},{24,-17,1.18,true},{18,0,.9,false},{-17,7,.64,false},{23,6,1.3,true}} do
    tree(table.unpack(v))
end
local cliffs=group("DistantPeaks")
for i=1,28 do
    local a=math.rad(i*360/28)
    local d=62+10*math.sin(6*i)
    local h=24+20*math.cos(3*i)^2
    local x,z=math.sin(a)*d,-18+math.cos(a)*d
    box(cliffs,"Basalt",x,h/2-24,z,12,h,12,C(83,120,139),"Slate",false,i*29)
    box(cliffs,"Moss",x,h-23,z,12.15,2,12.15,C(66,126,125),"Grass",false,i*29)
end
local lighting=game:GetService("Lighting")
lighting.Brightness=2.05
lighting.TimeOfDay="15:45:00"
lighting.Ambient=C(110,111,135)
lighting.OutdoorAmbient=C(145,151,167)
lighting.GlobalShadows=true
lighting.FogColor=C(184,216,226)
lighting.FogStart=67
lighting.FogEnd=143
new("BloomEffect","LanternBloom",lighting,{Intensity=.23,Size=14,Threshold=1.32})
local camera=new("Camera","Camera",w,{
    CameraType=E.CameraType.Custom,
    CFrame=CF.lookAt(V(-18,29,30),V(2,2,-17)),Focus=CF.new(1,3,-17),FieldOfView=55,
})
w.CurrentCamera=camera

local function source(parent,kind,name,path)
    new(kind,name,parent,{Source=fs.readFile(path)})
end
source(rep,"ModuleScript","GameConfig","src/GameConfig.luau")
source(server,"ModuleScript","ColorController","src/ColorController.luau")
source(server,"Script","ColorServer","src/ColorServer.server.luau")
source(starter,"LocalScript","ColorClient","src/ColorClient.client.luau")
w.StreamingEnabled=true
local coins=new("Folder","Coins",w)
local mint=C(83,241,199)
local gold=C(255,195,57)
local pads={{-9,6,-34},{-15,8,-36},{-21,10,-32}}
for i,p in pads do
    box(level,"CloudStep"..i,p[1],p[2]-.5,p[3],5,1,5,ink,"Slate",true)
    box(level,"Rim"..i,p[1],p[2],p[3],4.8,.12,4.8,mint,"Neon",true)
    for _,k in {-1,1} do
        box(level,"Fin",p[1]+k*1.5,p[2]-1,p[3],.3,1.8,3,trim,"Metal")
    end
end
local locations={{0,1,0},{0,1.5,-7},{0,1.5,-13},{-3,1.5,-18},{8,0,3},{13,0,-6},{-12,0,-11},{-11,0,2},
    {-3,4.5,-29},{14,7.5,-26.5},pads[1],pads[2],pads[3]}
for i,p in locations do
    local coin=piece(coins,string.format("Coin%02d",i),V(2,2,2),V(p[1],p[2]+1.6,p[3]),gold,"Neon",false)
    coin.CanTouch=true
    coin.Shape=E.PartType.Ball
    coin:SetAttribute("HighRoute",i>8)
    new("PointLight","Gleam",coin,{Brightness=.6,Color=gold,Range=5})
    local spark=new("Sparkles","Sparks",coin,{SparkleColor=gold})
end
local patrol=new("Folder","Patrol",w)
for i,p in {{-13,3,-17},{13,3,-12}} do
    local marker=box(patrol,"Point"..i,p[1],p[2],p[3],1,1,1,ink,"SmoothPlastic")
    marker.Transparency=1
    marker.CanQuery=false
end
local npc=new("Model","NPC",w)
local function limb(name,x,y,z,a,b,c,col,solid)
    local obj=box(npc,name,13+x,3.2+y,-15+z,a,b,c,col,"SmoothPlastic",solid)
    obj.Anchored=false
    obj.CanTouch=false
    return obj
end
local root=limb("HumanoidRootPart",0,0,0,2,2,1,ink,false)
root.Transparency=1
root.RootPriority=127
npc.PrimaryPart=root
local function attach(a,b,name,offset)
    new("Motor6D",name,a,{Part0=a,Part1=b,C0=CF.new(offset),C1=b.CFrame:ToObjectSpace(a.CFrame*CF.new(offset))})
end
local low=limb("LowerTorso",0,-.55,0,1.8,.5,1,ink,true)
local high=limb("UpperTorso",0,.44,0,2,1.48,1,red,true)
local head=limb("Head",0,1.81,0,1.7,1.18,1.24,ink,true)
attach(root,low,"Root",V(0,0,0))
attach(low,high,"Waist",V(0,.25,0))
attach(high,head,"Neck",V(0,.78,0))
for _,k in {-1,1} do
    local s=if k==-1 then "Left" else "Right"
    local a=limb(s.."UpperArm",k*1.42,.58,0,.8,1,.92,red)
    local b=limb(s.."LowerArm",k*1.42,-.22,0,.7,.6,.82,ink)
    local c=limb(s.."Hand",k*1.42,-.74,0,.69,.44,.75,trim)
    local d=limb(s.."UpperLeg",k*.5,-1.23,0,.88,.86,.9,ink)
    local e=limb(s.."LowerLeg",k*.5,-2.14,0,.76,.96,.8,stone)
    local f=limb(s.."Foot",k*.5,-2.8,-.13,.91,.36,1.18,ink)
    attach(high,a,s.."Shoulder",V(k, .48,0))
    attach(a,b,s.."Elbow",V(0,-.5,0))
    attach(b,c,s.."Wrist",V(0,-.3,0))
    attach(low,d,s.."Hip",V(k*.5,-.25,0))
    attach(d,e,s.."Knee",V(0,-.43,0))
    attach(e,f,s.."Ankle",V(0,-.48,0))
end
for i,p in {{2.5,0,3,.18,2.1,trim},{2.74,0,2,.34,1.55,red},{1.85,-.65,1.25,.25,.12,mint},{.48,-.55,.65,.65,.15,gold}} do
    local obj=limb("Ornament"..i,0,p[1],p[2],p[3],p[4],p[5],p[6])
    if i>=3 then obj.Material=E.Material.Neon end
    new("WeldConstraint","Join",obj,{Part0=if i==4 then high else head,Part1=obj})
end
local hum=new("Humanoid","Humanoid",npc,{RigType=E.HumanoidRigType.R15,HipHeight=2,WalkSpeed=10,DisplayName="Хранитель"})
for _,name in {"BuySpeed","Notify"} do new("RemoteEvent",name,rep) end

local U,A=r.UDim2.new,r.Vector2.new
local hud=new("ScreenGui","HUD",game:GetService("StarterGui"),{ResetOnSpawn=false,DisplayOrder=5})
local function skin(o,accent)
    new("UICorner","Round",o,{CornerRadius=r.UDim.new(0,14)})
    new("UIStroke","Edge",o,{Color=accent,Thickness=1.5,Transparency=.28,ApplyStrokeMode=E.ApplyStrokeMode.Border})
end
local function label(parent,name,value,x,y,width,h,color,kind)
    local obj=new(kind or "TextLabel",name,parent,{BackgroundTransparency=1,Position=U(x,0,0,y),Size=U(width,0,0,h),
        FontFace=r.Font.new("rbxasset://fonts/families/GothamSSm.json",E.FontWeight.Bold,E.FontStyle.Normal),Text=value,TextScaled=true,TextColor3=color,BorderSizePixel=0})
    new("UITextSizeConstraint","Fit",obj,{MinTextSize=9,MaxTextSize=18})
    return obj
end
local bar=new("Frame","TopBar",hud,{Size=U(1,-28,0,58),Position=U(.5,0,0,10),AnchorPoint=A(.5,0),BackgroundColor3=ink,BackgroundTransparency=.05})
new("UISizeConstraint","Limit",bar,{MaxSize=A(510,58)})
skin(bar,trim)
label(bar,"CoinsLabel","Золото  0",.015,6,.32,43,gold)
label(bar,"ScoreLabel","Счёт  0",.335,6,.31,43,mint)
label(bar,"TimeLabel","02:00",.655,6,.33,43,light)
local line=new("Frame","Track",bar,{Position=U(.045,0,1,-7),Size=U(.91,0,0,3),BackgroundColor3=stone,BorderSizePixel=0})
new("Frame","Fill",line,{Size=U(1,0,1,0),BackgroundColor3=mint,BorderSizePixel=0})
local toast=label(hud,"Toast","",.5,79,.87,39,light)
toast.AnchorPoint=A(.5,0);toast.Visible=false;toast.BackgroundColor3=ink;toast.BackgroundTransparency=.08
new("UISizeConstraint","Limit",toast,{MaxSize=A(460,40)})
skin(toast,mint)
local buy=label(hud,"BuySpeed","Рывок   /   50",.5,0,.53,48,ink,"TextButton")
buy.AnchorPoint=A(.5,1);buy.Position=U(.5,0,1,-24);buy.BackgroundColor3=gold;buy.BackgroundTransparency=0
new("UISizeConstraint","Limit",buy,{MaxSize=A(232,50)})
skin(buy,light)
for _,n in {"PlayerData","PickupService","ShopServer","NpcController"} do
    source(server,"Script",n,"src/"..n..".server.luau")
end
source(server,"ModuleScript","Rules","src/Rules.luau")
source(starter,"LocalScript","HudClient","src/HudClient.client.luau")
fs.writeFile("RobloxQuest.rbxl",r.serializePlace(game))
print("Day 7",#coins:GetChildren(),"coins",#w:GetDescendants(),"objects")
