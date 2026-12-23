local rep=game:GetService("ReplicatedStorage")
local cfg=require(rep.GameConfig)
local rules=require(script.Parent.Rules)
local last={}
game:GetService("Players").PlayerRemoving:Connect(function(p) last[p]=nil end)
rep.BuySpeed.OnServerEvent:Connect(function(p)
    local now=workspace:GetServerTimeNow()
    if now-(last[p] or 0)<1/2 then return end
    last[p]=now
    local stats=p:FindFirstChild("leaderstats")
    local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if not stats or not h or h.Health<=0 then return end
    local coins,msg=rules.buy(stats.Coins.Value,p:GetAttribute("Finish")-now,(p:GetAttribute("BoostEnd") or 0)>now,cfg.BUY_SPEED_COST)
    if msg~="OK" then rep.Notify:FireClient(p,msg);return end
    stats.Coins.Value=coins
    local speed=h.WalkSpeed
    h.WalkSpeed=cfg.SPEED_BOOST
    p:SetAttribute("BoostEnd",now+cfg.SPEED_DURATION)
    rep.Notify:FireClient(p,"Рывок на 5 секунд!")
    task.delay(cfg.SPEED_DURATION,function()
        if h.Parent and h.WalkSpeed==cfg.SPEED_BOOST then h.WalkSpeed=speed end
    end)
end)
