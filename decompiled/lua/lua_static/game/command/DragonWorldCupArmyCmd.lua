local DragonWorldCupArmyCmd = class("DragonWorldCupArmyCmd", LuaCommandBase)

function DragonWorldCupArmyCmd.create()
  local ret = DragonWorldCupArmyCmd.new()
  ret:initWithName("worldcup.army")
  return ret
end

function DragonWorldCupArmyCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
	CCSafeNotificationCenter:postNotification("msg.worldcup.army", params)
	return true
end

return DragonWorldCupArmyCmd
