ChangeFortSetting = class("ChangeFortSetting", LuaCommandBase)

function ChangeFortSetting.create(isDuelSkill)
    local ret = ChangeFortSetting.new()
    ret:initWithName("fort.useWall")
    -- isDuelSkill   (int)    0表示  使用陷阱   |    1表示  不使用陷阱
    ret:putParam("isDuelSkill", CCInteger:create(isDuelSkill))
    return ret
end

function ChangeFortSetting:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end

    local data = dictToLuaTable(params)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	playerInfo:setProperty("isDuelSkill", data["infoDic"]["isDuelSkill"])
    CCSafeNotificationCenter:postNotification("ProductionSoldierView:setFortSetting")
    return true
end

return ChangeFortSetting