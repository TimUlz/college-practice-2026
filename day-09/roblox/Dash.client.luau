local Players=game:GetService("Players")
local remote=game:GetService("ReplicatedStorage"):WaitForChild("RequestDash",10)
local input=game:GetService("UserInputService")
local gui=Instance.new("ScreenGui")
gui.Name="Relay"
gui.ResetOnSpawn=false
gui.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
local button=Instance.new("TextButton")
button.AnchorPoint=Vector2.new(0.5,1)
button.Position=UDim2.fromScale(0.5,0.93)
button.Size=UDim2.fromOffset(284,55)
button.Font=Enum.Font.GothamBold
button.TextSize=17
button.Parent=gui
Instance.new("UICorner",button)
local serial=0
local waiting=false
local nextTime=0
local function show(label,color)
    button.Text=label
    button.TextColor3=color
    button.BackgroundColor3=Color3.fromRGB(9,24,44)
end
local function ready() show("RELAY   /   Q    DASH",Color3.fromRGB(94,255,215)) end
if not remote then show("OFFLINE",Color3.new(1,0.5,0.3));return end
ready()
local function request()
    if waiting or os.clock()<nextTime then return end
    waiting=true
    serial+=1
    local token=serial
    show("CONNECTING ...",Color3.new(1,1,1))
    remote:FireServer()
    task.delay(2,function()
        if token==serial and waiting then
            waiting=false
            show("NO REPLY   /   RETRY",Color3.new(1,0.5,0.3))
        end
    end)
end
remote.OnClientEvent:Connect(function(ok,reason)
    print("RELAY client",Players.LocalPlayer.UserId,ok,reason)
    serial+=1
    local token=serial
    waiting=false
    local delayTime=if ok then 1 else 0.3
    nextTime=os.clock()+delayTime
    show(if ok then "BOOST   /   1 s" else string.upper(reason),Color3.new(1,1,1))
    button.BackgroundColor3=if ok then Color3.fromRGB(0,160,129) else Color3.fromRGB(172,65,56)
    task.delay(delayTime,function() if serial==token then ready() end end)
end)
button.Activated:Connect(request)
input.InputBegan:Connect(function(key,consumed)
    if not consumed and key.KeyCode==Enum.KeyCode.Q then request() end
end)
