local r=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local place=r.deserializePlace(fs.readFile("RelayDash.rbxl"))
assert(place.ReplicatedStorage.RequestDash.ClassName=="RemoteEvent")
local client=place.StarterPlayer.StarterPlayerScripts.DashClient.Source
local server=place.ServerScriptService.DashServer.Source
assert(client==fs.readFile("Dash.client.luau") and luau.compile(client))
assert(server==fs.readFile("Dash.server.luau") and luau.compile(server))
local function signal() return {Connect=function(self,f) self.send=f end} end
local now=0
local remote={OnServerEvent=signal()}
function remote:FireClient(player,ok,why)
    player.reply=why
    print("simulated reply",player.UserId,ok,why)
end
local players={PlayerRemoving=signal()}
local fake={Players=players,ReplicatedStorage={WaitForChild=function() return remote end}}
function fake:GetService(name) return self[name] end
luau.load(server,{environment={game=fake,Enum=r.Enum,Vector3=r.Vector3,os={clock=function() return now end}}})()
local function player(id)
    local hum={Health=100,FloorMaterial=r.Enum.Material.Concrete}
    local root={CFrame=r.CFrame.new()}
    return {UserId=id,Character={FindFirstChild=function() return root end,FindFirstChildOfClass=function() return hum end},root=root,hum=hum}
end
local a,b=player(11),player(22)
local function check(p,t,expected,...)
    now=t;p.reply=nil;remote.OnServerEvent.send(p,...);assert(p.reply==expected,expected)
end
check(a,0,"dash");check(b,0,"dash")
assert(a.root.AssemblyLinearVelocity.Z==-78)
check(a,0.2,"cooldown");check(b,0.3,"bad arguments",99999)
check(a,1,"dash");b.hum.FloorMaterial=r.Enum.Material.Air
check(b,1,"ground required");b.hum.Health=0;check(b,2,"inactive")
players.PlayerRemoving.send(a);check(a,2,"dash")
for i=1,100 do check(a,2.01,nil) end
print("PASS embedded scripts, 2 simulated players, 100 throttled repeats")
