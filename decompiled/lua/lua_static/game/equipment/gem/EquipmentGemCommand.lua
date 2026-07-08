--[[ 
    装备宝石：消息类
    2019.11.7   Awen
 ]]
local EquipmentGemCommand = class("EquipmentGemCommand")
----------------------------------------------------
-- 打开挖掘界面
local EquipmentGemOpenDigCmd = class("EquipmentGemOpenDigCmd", LuaCommandBase)
function EquipmentGemOpenDigCmd.req(isLogin)
    Dprint('EquipmentGemCommand-EquipmentGemOpenDigCmd.req')
    local ret = EquipmentGemOpenDigCmd.new()
    ret:initWithName("gem.getDigView")
    if isLogin then
        ret:putParam("isLogin", CCInteger:create(1))
    end
    ret:send()
end
 
function EquipmentGemOpenDigCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end
 
    require("game.equipment.gem.EquipmentGemController").getInstance():ackOpenDig(data)
    return true
end

function EquipmentGemCommand.reqOpenDig(isLogin)
    EquipmentGemOpenDigCmd.req(isLogin)
end


----------------------------------------------------
-- 挖掘
local EquipmentGemDigCmd = class("EquipmentGemDigCmd", LuaCommandBase)
    -- times：挖掘次数
    -- isAuto：自动使用全部剩余次数，值为true时times为1
function EquipmentGemDigCmd.req(times, isAuto, adType)
    local ret = EquipmentGemDigCmd.new()
    ret:initWithName("gem.dig")
    ret:putParam("times", CCInteger:create(times))
    if isAuto then
        ret:putParam("isAuto", CCBool:create(isAuto))
    end
    if adType then
        ret:putParam("isVideo", CCInteger:create(1))
        ret:putParam("videoType", CCInteger:create(atoi(adType)))
    end
    ret:send()
end
 
function EquipmentGemDigCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        require("game.city.CityAssistController").getInstance():curTaskPass()
        return data
    end
 
    require("game.equipment.gem.EquipmentGemController").getInstance():ackDig(data)
    return true
end

function EquipmentGemCommand.reqDig(times, isAuto)
    if atoi(times) == 0 then
        times = 1
    end
    EquipmentGemDigCmd.req(times, isAuto)
end

function EquipmentGemCommand.reqDigByAd(adType)
    EquipmentGemDigCmd.req(1, false, adType)
end

----------------------------------------------------
-- 升级
local EquipmentGemUpgradeCmd = class("EquipmentGemUpgradeCmd", LuaCommandBase)
function EquipmentGemUpgradeCmd.req(uuid, costUuids)
    Dprint('EquipmentGemCommand-EquipmentGemUpgradeCmd.req',uuid)
    local ret = EquipmentGemUpgradeCmd.new()
    ret:initWithName("gem.upgrade")
    ret:putParam("gemUuid", CCString:create(uuid))
    ret:putParam("materialArr", luaToArray(costUuids))
    ret:send()
end
 
function EquipmentGemUpgradeCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end
 
    require("game.equipment.gem.EquipmentGemController").getInstance():ackUpgrade(data)
    return true
end

function EquipmentGemCommand.reqUpgrade(uuid, costUuids)
    EquipmentGemUpgradeCmd.req(uuid, costUuids)
end


----------------------------------------------------
-- 开孔
local EquipmentGemOpenHoleCmd = class("EquipmentGemOpenHoleCmd", LuaCommandBase)
function EquipmentGemOpenHoleCmd.req(uuid, pos)
    Dprint('EquipmentGemCommand-EquipmentGemOpenHoleCmd.req', uuid, pos)
    local ret = EquipmentGemOpenHoleCmd.new()
    ret:initWithName("gem.openHole")
    ret:putParam("equipUuid", CCString:create(uuid))
    ret:putParam("pos", CCInteger:create(atoi(pos)))
    ret:send()
end
 
function EquipmentGemOpenHoleCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end
 
    require("game.equipment.gem.EquipmentGemController").getInstance():ackOpenHole(data)
    return true
end

function EquipmentGemCommand.reqHole(uuid, pos)
    EquipmentGemOpenHoleCmd.req(uuid, pos)
end


----------------------------------------------------
-- 镶嵌
local EquipmentGemOpenInlayCmd = class("EquipmentGemOpenInlayCmd", LuaCommandBase)
function EquipmentGemOpenInlayCmd.req(equipUuid, pos, gemUuid)
    Dprint('EquipmentGemCommand-EquipmentGemOpenInlayCmd.req', equipUuid, pos, gemUuid)
    local ret = EquipmentGemOpenInlayCmd.new()
    ret:initWithName("gem.inlay")
    ret:putParam("equipUuid", CCString:create(equipUuid))
    ret:putParam("pos", CCInteger:create(pos))
    ret:putParam("gemUuid", CCString:create(gemUuid))
    ret:send()
end
 
function EquipmentGemOpenInlayCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end
 
    require("game.equipment.gem.EquipmentGemController").getInstance():ackInlay(data)
    return true
end

function EquipmentGemCommand.reqInlay(equipUuid, pos, gemUuid)
    EquipmentGemOpenInlayCmd.req(equipUuid, pos, gemUuid)
end


----------------------------------------------------
-- 摘下
local EquipmentGemTakeOffCmd = class("EquipmentGemTakeOffCmd", LuaCommandBase)
function EquipmentGemTakeOffCmd.req(equipUuid, pos, gemUuid)
    Dprint('EquipmentGemCommand-EquipmentGemTakeOffCmd.req', equipUuid, pos, gemUuid)
    local ret = EquipmentGemTakeOffCmd.new()
    ret:initWithName("gem.takeOff")
    ret:putParam("equipUuid", CCString:create(equipUuid))
    ret:putParam("pos", CCInteger:create(pos))
    ret:putParam("gemUuid", CCString:create(gemUuid))
    ret:send()
end
 
function EquipmentGemTakeOffCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end
 
    require("game.equipment.gem.EquipmentGemController").getInstance():ackTakeOff(data)
    return true
end

function EquipmentGemCommand.reqTakeOff(equipUuid, pos, gemUuid)
    EquipmentGemTakeOffCmd.req(equipUuid, pos, gemUuid)
end

----------------------------------------------------
-- 加锁/解锁
local EquipmentGemLockCmd = class("EquipmentGemLockCmd", LuaCommandBase)
function EquipmentGemLockCmd.req(gemUuid, lock)
    local ret = EquipmentGemLockCmd.new()
    ret:initWithName("gem.lock")
    ret:putParam("uuid", CCString:create(gemUuid))
    ret:putParam("lock", CCInteger:create(lock))
    ret:send()
end
 
function EquipmentGemLockCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end
 
    require("game.equipment.gem.EquipmentGemController").getInstance():ackLock(data)
    return true
end

function EquipmentGemCommand.reqLock(gemUuid, lock)
    EquipmentGemLockCmd.req(gemUuid, lock)
end

----------------------------------------------------
-- 图鉴
local EquipmentGemBookCmd = class("EquipmentGemBookCmd", LuaCommandBase)
function EquipmentGemBookCmd.req(quality, first)
    local ret = EquipmentGemBookCmd.new()
    ret:initWithName("gem.book")
    ret:putParam("quality", CCString:create(quality))
    ret:putParam("first", CCBool:create(first))
    ret:send()
end
 
function EquipmentGemBookCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end
 
    require("game.equipment.gem.EquipmentGemController").getInstance():ackBook(data)
    return true
end

function EquipmentGemCommand.reqBook(quality, first)
    EquipmentGemBookCmd.req(quality, first)
end

----------------------------------------------------
-- 图鉴奖励
local EquipmentGemBookRewardCmd = class("EquipmentGemBookRewardCmd", LuaCommandBase)
function EquipmentGemBookRewardCmd.req(groupId)
    local ret = EquipmentGemBookRewardCmd.new()
    ret:initWithName("gem.reward")
    ret:putParam("group_Id", CCString:create(groupId))
    ret:send()
end
 
function EquipmentGemBookRewardCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end
 
    require("game.equipment.gem.EquipmentGemController").getInstance():ackBookReward(data)
    return true
end

function EquipmentGemCommand.reqBookReward(groupId)
    EquipmentGemBookRewardCmd.req(groupId)
end

return EquipmentGemCommand