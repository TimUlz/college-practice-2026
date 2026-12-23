local players=game:GetService("Players")
local rep=game:GetService("ReplicatedStorage")
local cfg=require(rep.GameConfig)
local rules=require(script.Parent.Rules)
for _,coin in workspace.Coins:GetChildren() do
    local taken=false
    coin.Touched:Connect(function(part)
        if taken then return end
        local character=part:FindFirstAncestorOfClass("Model")
        local p=character and players:GetPlayerFromCharacter(character)
        local stats=p and p:FindFirstChild("leaderstats")
        local root=character and character:FindFirstChild("HumanoidRootPart")
        local h=character and character:FindFirstChildOfClass("Humanoid")
        if not stats or not root or not h or h.Health<=0 or (root.Position-coin.Position).Magnitude>7 then return end
        if workspace:GetServerTimeNow()>=p:GetAttribute("Finish") then return end
        taken=true
        coin.Transparency=1
        coin.Gleam.Enabled=false
        coin.Sparks.Enabled=false
        stats.Coins.Value,stats.Score.Value=rules.reward(stats.Coins.Value,stats.Score.Value,cfg.PICKUP_VALUE,cfg.MAX_COINS)
        rep.Notify:FireClient(p,"+10 золота   ·   +1 к счёту")
        task.delay(12,function()
            coin.Transparency=0
            coin.Gleam.Enabled=true
            coin.Sparks.Enabled=true
            taken=false
        end)
    end)
end
