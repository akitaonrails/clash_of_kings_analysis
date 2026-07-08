local DragonBattlePlayOffRoundRewardCmd = class("DragonBattlePlayOffRoundRewardCmd", LuaCommandBase)

function DragonBattlePlayOffRoundRewardCmd:create()
  local ret = DragonBattlePlayOffRoundRewardCmd.new()
  ret:initWithName("dragon.playoff.awards.info")
  return ret
end

function DragonBattlePlayOffRoundRewardCmd:handleReceive( dict )
	Dprint("DragonBattlePlayOffRoundRewardCmd:handleReceive")
	
	local tbl, params = self:parseMsg(dict, true)
    Dprint("DragonBattlePlayOffRoundRewardCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    -- dump(tbl, "DragonBattlePlayOffRoundRewardCmd params")
    CCSafeNotificationCenter:postNotification("DragonBattlePlayOffRewardView:refreshRoundView", params)

	return true
end

return DragonBattlePlayOffRoundRewardCmd