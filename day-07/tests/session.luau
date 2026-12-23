-- Run actual embedded server scripts with in-memory service doubles (not Studio).
local r=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local place=r.deserializePlace(fs.readFile("RobloxQuest.rbxl"))
local rules=require("../src/Rules")
local config=luau.load(place.ReplicatedStorage.GameConfig.Source,{environment={Color3=r.Color3}})()
local function signal()
    local s={}
    function s:Connect(cb)
        local old=self.fire
        self.fire=function(...) if old then old(...) end;cb(...) end
    end
    return s
end
local now=1000
local pending={}
local function after(delay,cb)
    table.insert(pending,{time=now+delay,cb=cb})
end
local function spawn(cb,...)
    local co=coroutine.create(cb)
    local function step(...)
        local ok,delay=coroutine.resume(co,...)
        assert(ok,delay)
        if coroutine.status(co)~="dead" then after(delay,step) end
    end
    step(...)
end
local function advance(sec)
    local target=now+sec
    while #pending>0 do
        table.sort(pending,function(a,b) return a.time<b.time end)
        if pending[1].time>target then break end
        local task=table.remove(pending,1)
        now=task.time
        task.cb()
    end
    now=target
end
local task={wait=coroutine.yield,delay=after,spawn=spawn,defer=spawn}
local clients={PlayerAdded=signal(),PlayerRemoving=signal()}
function clients:GetPlayers() return {} end
function clients:GetPlayerFromCharacter(c) return c.player end
local function player(id)
    local h={WalkSpeed=16,Health=100}
    local p={UserId=id,Parent=clients,Character={Humanoid=h,HumanoidRootPart={}},messages={}}
    p.Character.player=p
    h.Parent=p.Character
    function p:SetAttribute(name,value) self[name]=value end
    function p:GetAttribute(name) return self[name] end
    function p:FindFirstChild(name) return self[name] end
    p.Character.FindFirstChild=p.FindFirstChild
    p.Character.FindFirstChildOfClass=p.FindFirstChild
    function p.Character:FindFirstAncestorOfClass() return self end
    return p
end
local function create(class)
    return setmetatable({ClassName=class},{__newindex=function(obj,k,v)
        rawset(obj,k,v)
        if k=="Parent" then v[obj.Name]=obj end
    end})
end
local coins={}
for _,part in place.Workspace.Coins:GetChildren() do
    table.insert(coins,{Touched=signal(),Position=part.CFrame.Position,Gleam={},Sparks={}})
end
local w={GetServerTimeNow=function() return now end,Coins={GetChildren=function() return coins end}}
local rep={GameConfig=config,BuySpeed={OnServerEvent=signal()},Notify={}}
function rep.Notify:FireClient(p,msg) table.insert(p.messages,msg) end
local saved={}
local writes=0
local failure=false
local backend={}
function backend:GetAsync(key)
    if failure then error("test read error") end
    return saved[key]
end
function backend:UpdateAsync(key,callback)
    local v=callback(saved[key])
    if v then saved[key]=v;writes+=1 end
    return v
end
local serial=0
local game={GameId=7,Players=clients,ReplicatedStorage=rep,RunService={IsStudio=function() return true end},
    DataStoreService={GetDataStore=function() return backend end},
    HttpService={GenerateGUID=function() serial+=1;return tostring(serial) end}}
function game:GetService(name) return assert(self[name],name) end
function game:BindToClose(f) self.close=f end
local env={game=game,workspace=w,require=function(v) return v end,script={Parent={Rules=rules}},task=task,Instance={new=create}}
for _,name in {"PlayerData","PickupService","ShopServer"} do
    luau.load(place.ServerScriptService[name].Source,{environment=env})()
end
local a,b=player(11),player(22)
local function join(p) spawn(clients.PlayerAdded.fire,p) end
join(a);join(b)
local function touch(p,i)
    p.Character.HumanoidRootPart.Position=coins[i].Position
    coins[i].Touched.fire(p.Character)
end
local buy=rep.BuySpeed.OnServerEvent.fire
for i=1,13 do
    touch(a,i)
    touch(b,i)
    assert(coins[i].Transparency==1 and a.leaderstats.Coins.Value==10*i and a.leaderstats.Score.Value==i)
end
assert(#b.messages==0 and b.leaderstats.Coins.Value==0)
buy(b);assert(#b.messages==1 and b.Character.Humanoid.WalkSpeed==16)
buy(a);buy(a)
assert(a.leaderstats.Coins.Value==80 and a.Character.Humanoid.WalkSpeed==32)
advance(1);buy(a)
assert(a.leaderstats.Coins.Value==80)
advance(4);assert(a.Character.Humanoid.WalkSpeed==16)
advance(7);touch(b,1)
assert(b.leaderstats.Coins.Value==10 and b.leaderstats.Score.Value==1)
print("PASS 13 simulated pickups, competing player, private toasts, respawn, speed and cooldown")
advance(109)
assert(a.leaderstats.Time.Value==0 and a.messages[#a.messages]=="Время вышло")
buy(a);touch(a,2)
assert(a.leaderstats.Coins.Value==80 and a.leaderstats.Score.Value==13)
clients.PlayerRemoving.fire(a);a.Parent=nil
local again=player(11);join(again)
assert(again.leaderstats.Time.Value==120 and again.leaderstats.Coins.Value==80 and again.leaderstats.Score.Value==13)
print("PASS 120s expiry, blocked purchase, save and reload in mocked DataStore")
local old=writes
failure=true
local bad=player(33);join(bad);advance(4);touch(bad,5)
assert(not bad.Cloud and bad.leaderstats.Coins.Value==10)
clients.PlayerRemoving.fire(bad)
assert(writes==old)
failure=false
saved.u11.rev+=1
touch(again,4)
clients.PlayerRemoving.fire(again)
assert(writes==old and saved.u11.coins==80)
print("PASS read failure and conflicting save did not overwrite stored data")
