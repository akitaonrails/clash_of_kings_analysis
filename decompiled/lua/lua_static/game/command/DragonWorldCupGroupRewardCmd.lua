local DragonWorldCupGroupRewardCmd = class("DragonWorldCupGroupRewardCmd", LuaCommandBase)

function DragonWorldCupGroupRewardCmd.create()
  local ret = DragonWorldCupGroupRewardCmd.new()
  ret:initWithName("worldcup.scoreReward")
  return ret
end

function DragonWorldCupGroupRewardCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
	CCSafeNotificationCenter:postNotification("PersonlyWLRewardNode:refreshNode", params)
	return true
end

return DragonWorldCupGroupRewardCmd
