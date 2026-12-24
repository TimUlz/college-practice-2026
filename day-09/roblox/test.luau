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
-- Load each LocalScript separately, with its own player, UI and keyboard.
local function connectClient(p)
    local button
    local callbacks={}
    local keyboard={InputBegan=signal()}
    local link={OnClientEvent=signal()}
    local user={UserId=p.UserId,WaitForChild=function() return {} end}
    local services={Players={LocalPlayer=user},UserInputService=keyboard,ReplicatedStorage={WaitForChild=function() return link end}}
    function services:GetService(key) return self[key] end
    function link:FireServer(...)
        if not self.offline then remote.OnServerEvent.send(p,...) end
    end
    p.link=link
    local instance={new=function(class)
        local o={}
        if class=="TextButton" then o.Activated=signal();button=o end
        return o
    end}
    local env={game=services,Enum=r.Enum,Vector2=r.Vector2,UDim2=r.UDim2,Color3=r.Color3,Instance=instance,
        os={clock=function() return now end},task={delay=function(t,f)table.insert(callbacks,{at=now+t,fn=f})end}}
    luau.load(client,{environment=env})()
    local function press()
        keyboard.InputBegan.send({KeyCode=r.Enum.KeyCode.Q},false)
    end
    local function step()
        for i=#callbacks,1,-1 do
            if callbacks[i].at<=now then table.remove(callbacks,i).fn() end
        end
    end
    return {button=button,press=press,step=step}
end
function remote:FireClient(p,ok,reason)
    p.link.OnClientEvent.send(ok,reason)
end
local p1,p2=player(33),player(44)
local c1,c2=connectClient(p1),connectClient(p2)
now=10;c1.press();c2.button.Activated.send()
assert(c1.button.Text=="BOOST   /   1 s" and c2.button.Text==c1.button.Text)
now=11.2;c1.step();c2.step()
p1.link.offline=true;c1.press()
now=13.3;c1.step()
assert(c1.button.Text=="NO REPLY   /   RETRY")
p1.link.offline=false;c1.press()
assert(c1.button.Text=="BOOST   /   1 s")
now=14;remote.OnServerEvent.send(p2,"forged")
assert(c2.button.Text=="BAD ARGUMENTS")
print("PASS two embedded LocalScripts, keyboard, touch, timeout, retry, rejection")
