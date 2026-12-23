local fs=require("@lune/fs")
local r=require("@lune/roblox")
local luau=require("@lune/luau")
local game=r.deserializePlace(fs.readFile("RobloxQuest.rbxl"))
local w=game.Workspace
local rep=game.ReplicatedStorage
local hud=game.StarterGui.HUD
local rules=require("../src/Rules")
local sources=0
for _,o in game:GetDescendants() do
    if o:IsA("LuaSourceContainer") then
        local ext=if o.ClassName=="LocalScript" then ".client" elseif o.ClassName=="Script" then ".server" else ""
        assert(o.Source==fs.readFile("src/"..o.Name..ext..".luau"),o.Name)
        assert(luau.compile(o.Source))
        sources+=1
    end
end
assert(sources==10,tostring(sources))
print("PASS 10 embedded sources, compile and byte comparison")
assert(w.StreamingEnabled and w.Level.PrimaryPart==w.Level.Platform1)
assert(hud.ResetOnSpawn==false and hud.BuySpeed:IsA("TextButton") and hud.Toast.Visible==false)
for _,n in {"CoinsLabel","ScoreLabel","TimeLabel"} do assert(hud.TopBar[n]:IsA("TextLabel")) end
for _,n in {"Notify","BuySpeed","ChangeColor","ChangeColor2"} do assert(rep[n]:IsA("RemoteEvent")) end
print("PASS streaming, HUD, 4 remote events")
local count,high=0,0
for _,coin in w.Coins:GetChildren() do
    assert(coin.Anchored and coin.CanTouch and not coin.CanCollide)
    assert(coin.Size.X==2 and coin.Shape==r.Enum.PartType.Ball)
    local p=coin.CFrame.Position
    local floor=false
    for _,obj in w:GetDescendants() do
        if obj:IsA("BasePart") and obj.CanCollide and obj.Anchored then
            local q=obj.CFrame:PointToObjectSpace(p)
            if math.abs(q.X)<=obj.Size.X/2 and math.abs(q.Z)<=obj.Size.Z/2 then
                local gap=q.Y-obj.Size.Y/2
                if gap>1 and gap<3 then floor=true end
            end
        end
    end
    assert(floor,coin.Name)
    if coin:GetAttribute("HighRoute") then high+=1 end
    count+=1
end
assert(count==13 and high==5)
print("PASS 13 coin triggers with supporting surfaces, including 5 high")
local n=w.NPC
assert(n.PrimaryPart==n.HumanoidRootPart and n.Humanoid.RigType==r.Enum.HumanoidRigType.R15)
local joints=0
for _,v in n:GetDescendants() do
    if v:IsA("BasePart") then assert(not v.Anchored,v.Name) end
    if v:IsA("Motor6D") then assert(v.Part0 and v.Part1);joints+=1 end
end
assert(joints==15 and #w.Patrol:GetChildren()==2)
assert(rules.mode(16,false)=="CHASE" and rules.mode(17,false)=="PATROL")
assert(rules.mode(24,true)=="CHASE" and rules.mode(25,true)=="PATROL")
print("PASS R15 joints, 2 patrol points, chase thresholds 16/24")
assert(rules.buy(49,120,false,50)==49)
assert(rules.buy(50,1,false,50)==0)
assert(rules.buy(50,0,false,50)==50)
assert(rules.buy(120,50,true,50)==120)
assert(rules.reward(9995,0,10,9999)==9999)
assert(not rules.valid({version=2}))
print("PASS economy boundaries and unknown save schema")
