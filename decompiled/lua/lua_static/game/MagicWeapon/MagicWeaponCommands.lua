local MagicWeaponCommands = class("MagicWeaponCommands")
local MagicWeaponController = require("game.MagicWeapon.MagicWeaponController").getInstance()
local MagicWeaponDataCmd = class("MagicWeaponDataCmd", LuaCommandBase)
local MagicWeaponUpgradeCmd = class("MagicWeaponUpgradeCmd", LuaCommandBase)
local MagicWeaponRuneUpgradeCmd = class("MagicWeaponRuneUpgradeCmd", LuaCommandBase)


-- 初始化
function MagicWeaponDataCmd:create(open)
    local cmd = MagicWeaponDataCmd.new()
    cmd:initWithName("magic_weapon.data")
    cmd:send()
    self.m_open = open
end

function MagicWeaponDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    MagicWeaponController:initServerData(tbl)

    if self.m_open then
        MagicWeaponController:openMagicWeaponView()
    end

    CCSafeNotificationCenter:postNotification("ImperialScene_showMagicWeaponIcon")
    return true
end


-- 神器升级
function MagicWeaponUpgradeCmd:create(weaponId)
    local cmd = MagicWeaponUpgradeCmd.new()
    cmd:initWithName("magic_weapon.part_level_up")
    cmd:putParam("weaponId", CCString:create(weaponId))
    cmd:send()
end

function MagicWeaponUpgradeCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    MagicWeaponController:updateWeaponData(tbl)

    return true
end

-- 符文升级
function MagicWeaponRuneUpgradeCmd:create(weaponId, runeId)
    local cmd = MagicWeaponRuneUpgradeCmd.new()
    cmd:initWithName("magic_weapon.rune_level_up")
    cmd:putParam("weaponId", CCString:create(weaponId))
    cmd:putParam("runeId", CCString:create(runeId))
    cmd:send()
end

function MagicWeaponRuneUpgradeCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    MagicWeaponController:updateRuneData(tbl)

    return true
end


function MagicWeaponCommands:reqInitData()
    MagicWeaponDataCmd:create()
end

function MagicWeaponCommands:reqInitDataAndOpenView()
    MagicWeaponDataCmd:create(true)
end

function MagicWeaponCommands:reqWeaponUpgrade(weaponId)
    MagicWeaponUpgradeCmd:create(weaponId)
end

function MagicWeaponCommands:reqRuneUpgrade(weaponId, pos)
    MagicWeaponRuneUpgradeCmd:create(weaponId, pos)
end


return MagicWeaponCommands