--@author: mm
--@date: 2016-12-26

--pre decl
local Dprint = Dprint

local GlobalData = GlobalData
local tonumber = tonumber
local CC_ITOA = CC_ITOA
local CCSafeNotificationCenter = CCSafeNotificationCenter

--const
local SACRIFICE_BUY = "user.pray"
local MSG_CITY_RESOURCES_UPDATE = MSG_CITY_RESOURCES_UPDATE

--class
local SacrificeBuyCommand = class("SacrificeBuyCommand", LuaCommandBase)

--fields

--functions
function SacrificeBuyCommand:create(type, gold, num) --cmd|int,int,int
    local ret = SacrificeBuyCommand.new()
    ret:initWithName(SACRIFICE_BUY)

    ret:putParam("gold", CCInteger:create(gold))
    ret:putParam("resource", CCInteger:create(type))
    ret:putParam("num", CCInteger:create(num))

    Dprint("SacrificeBuyCommand | create")
    return ret
end

function SacrificeBuyCommand:handleReceive( dict )
    Dprint("SacrificeBuyCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("SacrificeBuyCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        local info = GlobalData:call("shared"):getProperty("sacrificeInfo")
        info:setProperty("isDataReturn", true)
        return flag
    end

    local gd = GlobalData:call("shared")
    local sacrificeInfo = gd:getProperty("sacrificeInfo")
    sacrificeInfo:call("parse", params)

    local playerInfo = gd:getProperty("playerInfo")
    local resourceInfo = gd:getProperty("resourceInfo")
    if (flag["goldRemain"] ~= nil) then
        playerInfo:setProperty("gold", tonumber(flag["goldRemain"]))
    end
    if(flag["WOOD"] ~= nil) then
        local str = flag["isBind"] == "1" and "lWood_bind" or "lWood"
        resourceInfo:setProperty(str, tonumber(flag["WOOD"]))
    end
    if(flag["FOOD"] ~= nil) then
        local str = flag["isBind"] == "1" and "lFood_bind" or "lFood"
        resourceInfo:setProperty(str, tonumber(flag["FOOD"]))
    end
    if(flag["IRON"] ~= nil) then
        local str = flag["isBind"] == "1" and "lIron_bind" or "lIron"
        resourceInfo:setProperty(str, tonumber(flag["IRON"]))
    end
    if(flag["STONE"] ~= nil) then
        local str = flag["isBind"] == "1" and "lStone_bind" or "lStone"
        resourceInfo:setProperty(str, tonumber(flag["STONE"]))
    end
    if(flag["SILVER"] ~= nil) then
        resourceInfo:setProperty("lMoney", tonumber(flag["SILVER"]))
    end
    local objDict = CCDictionary:create()
    if (flag["hit"] ~= nil) then
        local hint = tonumber(flag["hit"])
        objDict:setObject(CCString:create(CC_ITOA(hint)), "hint")
        local resource = tonumber(flag["resource"])
        objDict:setObject(CCString:create(CC_ITOA(resource)), "resource")
        local num = tonumber(flag["num"])
        objDict:setObject(CCString:create(CC_ITOA(num)), "num")
    end

    --reward作用号返道具
    if flag.rewardArray then createTableFlyReward(flag.rewardArray, false) end

    CCSafeNotificationCenter:postNotification(MSG_CITY_RESOURCES_UPDATE)
    CCSafeNotificationCenter:postNotification(SACRIFICE_BUY, objDict)

    if flag["multiple"] ~= nil then
        local multiple = atoi(flag["multiple"])
        local multipleStr = flag["multResTypes"]
        local passer = CCDictionary:create()
        passer:setObject(CCString:create(CC_ITOA(multiple)), "multiple")
        passer:setObject(CCString:create(multipleStr), "multResTypes")
        passer:setObject(CCString:create(flag.infoDic.resource), "resource")
        CCSafeNotificationCenter:postNotification("sacrifice_multiple", passer)
    end

    return true
end

return SacrificeBuyCommand


