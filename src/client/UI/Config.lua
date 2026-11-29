--!strict
-- Client-side tunables for the Raise a Useless Child interface.
-- Values marked "contract" mirror the frozen tunables in docs/CONTRACTS.md.
-- If Integration changes src/server/Integration/Config.lua, update these too.

local Config = {}

Config.DesignWidth = 1280
Config.DesignHeight = 720
-- A 393px viewport cannot fit the 1280px design at the desktop floor.
Config.ScaleMin = 0.28
Config.ScaleMax = 1.6
Config.TopBarClearance = 44
Config.UiRefreshHz = 6
Config.TargetScanSeconds = 0.5
Config.RequestTimeout = 10
Config.ToastSeconds = 2.8
Config.NoticeSeconds = 7
Config.NoticeWideSeconds = 9
Config.MaxFeedNotices = 4
-- First-minute guidance IDs mirror the frozen shared catalog.
Config.FirstPurchaseId = "textbook"
Config.StarterSabotageId = "suspicious_candy"

-- contract: attack range and attacker cooldown from the frozen tunables
Config.AttackRange = 12
Config.AttackerCooldown = 15

Config.Keybinds = table.freeze({
	shop = Enum.KeyCode.E,
	sabotage = Enum.KeyCode.F,
	close = Enum.KeyCode.Escape,
})

return table.freeze(Config)
