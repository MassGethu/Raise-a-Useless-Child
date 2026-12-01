--!nocheck
-- B6 standalone adapter. When merging B5, keep B5's Main and bind the controller there.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local Controller = require(script.Parent.UI.Feedback.Controller)
local remotes = ReplicatedStorage:WaitForChild("GameRemotes", 15)
if not remotes then
 warn("B6 feedback: GameRemotes unavailable; integrate the server or open the scratch fixture.")
 return
end
local function remote(name)
 local value = remotes:WaitForChild(name, 15)
 return if value and value:IsA("RemoteEvent") then value else nil
end
local actionRequest = remote("ActionRequest")
local actionResult = remote("ActionResult")
local stateUpdate = remote("StateUpdate")
local notice = remote("Notice")
if not actionRequest or not actionResult or not stateUpdate or not notice then
 warn("B6 feedback: v1 RemoteEvents are missing or have the wrong class.")
 return
end
local controller = Controller.new({
 playerGui = player:WaitForChild("PlayerGui"), localUserId = player.UserId,
 -- Runtime audio remains disabled until the owner supplies approved, permitted IDs.
 ids = {},
 resolveName = function(userId, fallback)
  if type(userId) == "number" then
   local known = Players:GetPlayerByUserId(userId)
   if known then return known.DisplayName end
  end
  if type(fallback) == "string" and fallback ~= "" then return fallback end
  return if type(userId) == "number" then "Player " .. tostring(userId) else "A neighbour"
 end,
 serverNow = function() return workspace:GetServerTimeNow() end,
})
local connections = {
 actionResult.OnClientEvent:Connect(controller.onResult),
 stateUpdate.OnClientEvent:Connect(controller.onState),
 notice.OnClientEvent:Connect(controller.onNotice),
}
local sync = { requestId = HttpService:GenerateGUID(false), action = "Sync" }
controller.trackRequest(sync)
actionRequest:FireServer(sync)
script.Destroying:Connect(function()
 for _, connection in ipairs(connections) do connection:Disconnect() end
 controller.destroy()
end)
