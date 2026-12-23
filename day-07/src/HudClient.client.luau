local players=game:GetService("Players")
local rep=game:GetService("ReplicatedStorage")
local input=game:GetService("UserInputService")
local player=players.LocalPlayer
local hud=player:WaitForChild("PlayerGui"):WaitForChild("HUD")
local toast=hud.Toast
local token=0
local function message(text)
    token+=1
    local current=token
    toast.Text=text
    toast.Visible=true
    task.delay(2,function()
        if token==current then toast.Visible=false end
    end)
end
rep:WaitForChild("Notify").OnClientEvent:Connect(message)
local bar=hud.TopBar
local buy=hud.BuySpeed
local cfg=require(rep:WaitForChild("GameConfig"))
local stats=player:WaitForChild("leaderstats")
local coins=stats:WaitForChild("Coins")
local score=stats:WaitForChild("Score")
local clock=stats:WaitForChild("Time")
local function refresh()
    local t=clock.Value
    bar.CoinsLabel.Text="Золото  "..coins.Value
    bar.ScoreLabel.Text="Счёт  "..score.Value
    bar.TimeLabel.Text=string.format("%02d:%02d",math.floor(t/60),t%60)
    bar.TimeLabel.TextColor3=if t<=15 then Color3.fromRGB(255,132,100) else Color3.fromRGB(230,242,250)
    bar.Track.Fill.Size=UDim2.fromScale(t/cfg.ROUND,1)
    local active=math.ceil((player:GetAttribute("BoostEnd") or 0)-workspace:GetServerTimeNow())
    buy.Text=if t==0 then "Время вышло" elseif active>0 then "Рывок   ·   "..active.." с" else "Рывок   /   50"..(if input.KeyboardEnabled then "   [R]" else "")
    buy.BackgroundColor3=if t==0 then Color3.fromRGB(145,161,178) elseif active>0 then Color3.fromRGB(83,241,199) else Color3.fromRGB(255,195,57)
    buy.Active=t>0
end
for _,v in {coins,score,clock} do v.Changed:Connect(refresh) end
player:GetAttributeChangedSignal("BoostEnd"):Connect(refresh)
refresh()
local function request()
    if clock.Value>0 then rep.BuySpeed:FireServer() else message("Время вышло") end
end
buy.Activated:Connect(request)
input.InputBegan:Connect(function(key,processed)
    if not processed and not input:GetFocusedTextBox() and key.KeyCode==Enum.KeyCode.R then request() end
end)
message("Собери 5 монет для рывка!")
print("[Quest7] HUD ready",clock.Value,buy.Text)
