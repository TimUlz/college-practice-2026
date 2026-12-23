-- Run from day-06 with "lune run tests/verify".
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local luau = require("@lune/luau")
local place = r.deserializePlace(fs.readFile("RobloxQuest.rbxl"))
local w = place.Workspace
local level = w.Level
assert(level:IsA("Model") and level.PrimaryPart == level.Platform1)
local count = 0
for _, p in w:GetDescendants() do
    if p:IsA("BasePart") then
        assert(p.Anchored, "Loose part: " .. p.Name)
        count += 1
    end
    assert(not p:IsA("LuaSourceContainer"))
end
local v = r.Vector3.new
local function part(p, size, pos)
    assert(p:IsA("BasePart") and p.CanCollide)
    assert(p.Size == size and p.CFrame.Position == pos, p.Name)
end
part(w.Floor,v(60,1,60),v(0,-.5,-18))
part(level.Platform1,v(16,1,16),v(0,1,-12))
part(level.Platform2,v(10,1,10),v(0,4,-30))
part(level.Platform3,v(10,1,10),v(14,7,-30))
part(w.ColorBlock,v(4,4,4),v(0,7,-30))
part(w.ColorBlock2,v(4,4,4),v(14,10,-30))
assert(w.SpawnLocation:IsA("SpawnLocation") and w.SpawnLocation.Neutral)
local previous = level.Platform2
for _, p in {level.Step1, level.Step2, level.Step3, level.Platform3} do
    assert(p.CanCollide and p.CFrame.Y - previous.CFrame.Y == .75)
    assert(math.abs(p.CFrame.X - previous.CFrame.X - (p.Size.X + previous.Size.X)/2) < .001)
    previous = p
end
print("PASS: " .. count .. " anchored parts, platforms, three steps, spawn, both blocks")
local storage = place.ReplicatedStorage
local server = place.ServerScriptService
assert(storage.ChangeColor:IsA("RemoteEvent") and storage.ChangeColor2:IsA("RemoteEvent"))
local function source(inst, file, class)
    assert(inst.ClassName == class and inst.Source == fs.readFile(file), file)
    luau.compile(inst.Source)
end
source(storage.GameConfig, "src/GameConfig.luau", "ModuleScript")
source(server.ColorController, "src/ColorController.luau", "ModuleScript")
source(server.ColorServer, "src/ColorServer.server.luau", "Script")
source(place.StarterPlayer.StarterPlayerScripts.ColorClient, "src/ColorClient.client.luau", "LocalScript")
local example = r.deserializePlace(fs.readFile("exercises/FirstPlay.rbxl"))
source(example.ServerScriptService.WelcomeScript,"exercises/WelcomeScript.server.luau","Script")
part(example.Workspace.TestBlock,v(4,4,4),v(0,4,-10))
print("PASS: script types, paths, compilation, embedded sources, introductory place")
local config = luau.load(storage.GameConfig.Source, {environment={Color3=r.Color3}})()
local factory = luau.load(server.ColorController.Source)()
assert(config.COLOR_CHANGE_COOLDOWN == .5 and config.INPUT_COOLDOWN == .25)
assert(config.formatCoins(10) == "Монеты: 10")
for _, c in config.COLORS do assert(config.isValidColor(c)) end
local function controller(block)
    return factory.new(block, config.COLORS, config.COLOR_CHANGE_COOLDOWN)
end
local a, b = controller(w.ColorBlock), controller(w.ColorBlock2)
local p1, p2 = {}, {}
local function expect(ctrl,user,time,accepted,index)
    local result, actual = ctrl.press(user,time)
    assert(result == accepted and index == actual, "mismatch at t=" .. tostring(time))
end
expect(a,p1,0,true,2)
expect(a,p1,.499,false,2)
expect(b,p1,.1,true,4)
expect(a,p2,.2,true,3)
expect(a,p1,.5,true,4)
expect(a,p1,.9,false,4)
expect(a,p1,1,true,1)
a.remove(p1)
expect(a,p1,1.1,true,2)
assert(w.ColorBlock.Color==config.COLORS[2] and w.ColorBlock2.Color==config.COLORS[4])
print("PASS: per-player and per-block cooldown, 499/500 ms, palette loop, disconnect cleanup")

-- Execute the introductory script with a deterministic clock and a touch signal.
local hit
local block = {Name="TestBlock", Touched={Connect=function(_, callback) hit=callback end}}
local services={Workspace={WaitForChild=function(_,name)
    assert(name=="TestBlock")
    return block
end}}
local waited=0
local logged={}
local function record(...) table.insert(logged,{...}) end
local exampleEnv={
    game={GetService=function(_,name) return services[name] end},
    task={wait=function(t) waited+=t end},
    Color3=r.Color3, Enum=r.Enum, print=record, warn=record,
}
luau.load(example.ServerScriptService.WelcomeScript.Source,{environment=exampleEnv})()
assert(waited==1 and block.Color==r.Color3.fromRGB(0,190,255) and block.Material==r.Enum.Material.Neon)
hit({Name="Foot"})
assert(#logged==3 and logged[3][2]=="Foot")
print("PASS: introductory script with simulated time and Touched event")
