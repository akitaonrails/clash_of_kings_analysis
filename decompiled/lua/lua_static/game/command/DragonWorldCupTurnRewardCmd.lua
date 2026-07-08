local DragonWorldCupTurnRewardCmd = class("DragonWorldCupTurnRewardCmd", LuaCommandBase)

function DragonWorldCupTurnRewardCmd:create()
  local ret = DragonWorldCupTurnRewardCmd.new()
  ret:initWithName("worldcup.turnReward")
  return ret
end

function DragonWorldCupTurnRewardCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end

    CCSafeNotificationCenter:postNotification("DwcTurnRewardNode:refreshRoundNode", params)
	return true
end

return DragonWorldCupTurnRewardCmd