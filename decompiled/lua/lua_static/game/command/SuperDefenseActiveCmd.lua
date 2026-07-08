local SuperDefenseActiveCmd = class("SuperDefenseActiveCmd", LuaCommandBase)

function SuperDefenseActiveCmd:create(pointId)
    local ret = SuperDefenseActiveCmd.new()
    ret:initWithName("superDefense.active2")
    ret:putParam("pointId", CCInteger:create(pointId))

    return ret
end

function SuperDefenseActiveCmd:handleReceive( dict )
    Dprint("SuperDefenseActiveCmd: handleReceive")

    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then return tbl end

    LuaController:flyHint("", "", getLang("6100048"))

    if tbl.superArmyTimes then
        WorldController:call("getInstance"):setProperty("superRallyCnt", atoi(tbl.superArmyTimes))
    end
   
    CCSafeNotificationCenter:postNotification("msg.super.defense")

    if tbl.superDefense and tbl.superDefense.expireTime then
        local expireTime = math.floor(atoi(tbl.superDefense.expireTime) / 1000)
        local updateTime = math.floor(atoi(tbl.superDefense.updateTime) / 1000)

        local dict = CCDictionary:create()
        dict:setObject(CCString:create(tostring(expireTime)), "expireTime")
        dict:setObject(CCString:create(tostring(updateTime)), "updateTime")
        CCSafeNotificationCenter:postNotification("msg.super.defense.timeStamp", dict)
    end

    return true
end

return SuperDefenseActiveCmd