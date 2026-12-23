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
fs.writeFile("RobloxQuest.rbxl",r.serializePlace(game))
print("RobloxQuest.rbxl", #w:GetDescendants(), "Workspace descendants")

-- Keep the very first exercise separate so it cannot change the final level.
local lesson = r.Instance.new("DataModel")
local training = lesson:GetService("Workspace")
box(training,"Floor",0,-.5,0,60,1,60,grey,"Concrete",true)
piece(training,"SpawnLocation",V(6,1,6),V(0,.5,0),light,"SmoothPlastic",true,"SpawnLocation")
box(training,"TestBlock",0,4,-10,4,4,4,C(239,68,68),"Neon",true)
source(lesson:GetService("ServerScriptService"),"Script","WelcomeScript","exercises/WelcomeScript.server.luau")
fs.writeFile("exercises/FirstPlay.rbxl",r.serializePlace(lesson))
