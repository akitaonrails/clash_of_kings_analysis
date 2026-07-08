local DragonBattlePersonalRewardCmd = class("DragonBattlePersonalRewardCmd", LuaCommandBase)

function DragonBattlePersonalRewardCmd:create()
  local ret = DragonBattlePersonalRewardCmd.new()
  ret:initWithName("dragon.battle.personal.reward")
  return ret
end

function DragonBattlePersonalRewardCmd:handleReceive( dict )
	Dprint("DragonBattlePersonalRewardCmd:handleReceive")
	
	local tbl, params = self:parseMsg(dict, true)
    Dprint("DragonBattlePersonalRewardCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

	-- dump(tbl, "DragonBattlePersonalRewardCmd params")
    CCSafeNotificationCenter:postNotification("PersonlyWLRewardNode:refreshNode", params)

	return true
end

return DragonBattlePersonalRewardCmd