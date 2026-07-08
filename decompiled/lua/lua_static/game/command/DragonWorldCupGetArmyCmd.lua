local DragonWorldCupGetArmyCmd = class("DragonWorldCupGetArmyCmd", LuaCommandBase)

function DragonWorldCupGetArmyCmd.create(armys)
  local ret = DragonWorldCupGetArmyCmd.new()
  ret:initWithName("worldcup.getArmy")
  ret:putParam("armys", luaToDict4Cmd(armys))
  ret.armys = armys
  return ret
end

function DragonWorldCupGetArmyCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    CCSafeNotificationCenter:postNotification("msg.worldcup.getArmy", params)
    
    local total = 0
    for _, num in pairs(self.armys or {}) do
        total = total + atoi(num)
    end

    CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201265", CC_CMDITOA(total)))

    for k,v in pairs(tbl.armyInfo or {}) do
        local _armyInfo = GlobalData:call("getArmyInfoById", v.armyId)
        if _armyInfo then
            _armyInfo:setProperty("free", atoi(v.num))
        end
    end

    CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)

    return true
end

return DragonWorldCupGetArmyCmd
