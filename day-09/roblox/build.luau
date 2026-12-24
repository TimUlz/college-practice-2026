local r=require("@lune/roblox")
local fs=require("@lune/fs")
local game=r.Instance.new("DataModel")
local function add(class,name,parent)
    local o=r.Instance.new(class);o.Name=name;o.Parent=parent;return o
end
local V,C=r.Vector3.new,r.Color3.fromRGB
local world=game:GetService("Workspace")
local function pad(name,x,y,z,w,h,d,color,neon)
    local p=add(if name=="Start" then "SpawnLocation" else "Part",name,world)
    p.Anchored=true;p.Size=V(w,h,d);p.CFrame=r.CFrame.new(x,y,z);p.Color=color
    p.Material=if neon then r.Enum.Material.Neon else r.Enum.Material.SmoothPlastic
    return p
end
local mint,gold,navy=C(50,246,210),C(255,172,78),C(20,33,60)
pad("Track",0,-1,0,56,2,172,navy,false)
pad("Start",0,0.1,62,34,0.2,12,mint,true).Neutral=true
pad("Finish",0,0.1,-66,54,0.2,5,gold,true)
for i=-1,1 do pad("Lane",i*26,0.04,0,0.4,0.08,170,mint,true) end
for i=0,5 do
    local z=48-i*20
    for _,side in {-1,1} do
        local c=if side==1 then gold else mint
        pad("Pylon",side*27,7,z,1,14,1,c,true)
        pad("Mark",side*21,0.04,z,9,0.08,0.6,c,true)
        pad("Barrier",side*(if i%2==0 then 8 else 18),1.2,z,7,2.4,2, C(82,103,156),false)
    end
    pad("Arch",0,14,z,55,1,1,navy,false)
end
add("RemoteEvent","RequestDash",game:GetService("ReplicatedStorage"))
add("Script","DashServer",game:GetService("ServerScriptService")).Source=fs.readFile("Dash.server.luau")
local client=add("StarterPlayerScripts","StarterPlayerScripts",game:GetService("StarterPlayer"))
add("LocalScript","DashClient",client).Source=fs.readFile("Dash.client.luau")
fs.writeFile("RelayDash.rbxl",r.serializePlace(game))
