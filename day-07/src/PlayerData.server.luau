local players=game:GetService("Players")
local rep=game:GetService("ReplicatedStorage")
local cfg=require(rep.GameConfig)
local rules=require(script.Parent.Rules)
local profiles={}
local store
if game.GameId~=0 then
    local ok,result=pcall(function()
        local prefix=if game:GetService("RunService"):IsStudio() then "Test" else "Live"
        return game:GetService("DataStoreService"):GetDataStore("LanternQuest7_"..prefix)
    end)
    if ok then store=result end
end
local function retry(f)
    for i=1,3 do
        local ok,value=pcall(f)
        if ok then return true,value end
        if i<3 then task.wait(i) end
    end
    return false,nil
end
local function save(p)
    local s=profiles[p]
    if not s or not s.cloud then return end
    while s.saving do task.wait() end
    if not s.cloud or (s.lastCoins==s.coins.Value and s.lastScore==s.score.Value) then return end
    s.saving=true
    local data={version=1,rev=s.rev+1,coins=s.coins.Value,score=s.score.Value,stamp=game:GetService("HttpService"):GenerateGUID(false)}
    local ok,result=retry(function()
        return store:UpdateAsync(s.key,function(old)
            if not rules.valid(old) then return nil end
            if old and old.stamp==data.stamp then return old end
            if (if old then old.rev else 0)~=s.rev then return nil end
            return data
        end)
    end)
    if ok and result and result.stamp==data.stamp then
        s.rev=data.rev
        s.lastCoins=data.coins
        s.lastScore=data.score
    else
        if ok then s.cloud=false end
        warn("[Quest7] save skipped",p.UserId)
        if p.Parent then rep.Notify:FireClient(p,"Не удалось сохранить прогресс") end
    end
    s.saving=false
end
local function join(p)
    if profiles[p] then return end
    local s={key="u"..p.UserId,cloud=false}
    profiles[p]=s
    local ok,data=false,nil
    if store and p.UserId>0 then ok,data=retry(function() return store:GetAsync(s.key) end) end
    if not p.Parent or profiles[p]~=s then return end
    s.cloud=ok and rules.valid(data)
    if not s.cloud then data=nil end
    s.rev=if data then data.rev else 0
    local stats=Instance.new("Folder")
    stats.Name="leaderstats"
    local function stat(name,value)
        local n=Instance.new("IntValue")
        n.Name=name
        n.Value=value
        n.Parent=stats
        return n
    end
    s.coins=stat("Coins",if data then data.coins else 0)
    s.score=stat("Score",if data then data.score else 0)
    s.lastCoins,s.lastScore=s.coins.Value,s.score.Value
    local clock=stat("Time",cfg.ROUND)
    local finish=workspace:GetServerTimeNow()+cfg.ROUND
    p:SetAttribute("Finish",finish)
    p:SetAttribute("Cloud",s.cloud)
    stats.Parent=p
    print("[Quest7] ready",p.UserId,s.cloud,clock.Value)
    local nextSave=finish-cfg.ROUND+45
    while p.Parent and profiles[p]==s do
        local now=workspace:GetServerTimeNow()
        clock.Value=math.max(0,math.ceil(finish-now))
        if clock.Value==0 then
            rep.Notify:FireClient(p,"Время вышло")
            save(p)
            break
        end
        if now>=nextSave then nextSave+=45;task.spawn(save,p) end
        task.wait(1/5)
    end
end
players.PlayerAdded:Connect(join)
for _,p in players:GetPlayers() do task.spawn(join,p) end
players.PlayerRemoving:Connect(function(p)
    save(p)
    profiles[p]=nil
end)
game:BindToClose(function()
    local pending=0
    for p in profiles do
        pending+=1
        task.defer(function() save(p); pending-=1 end)
    end
    while pending>0 do task.wait() end
end)
