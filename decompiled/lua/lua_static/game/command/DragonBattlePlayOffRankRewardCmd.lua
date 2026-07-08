local DragonBattlePlayOffRankRewardCmd = class("DragonBattlePlayOffRankRewardCmd", LuaCommandBase)

function DragonBattlePlayOffRankRewardCmd:create()
  local ret = DragonBattlePlayOffRankRewardCmd.new()
  ret:initWithName("dragonbattle.playoffrankreward")
  return ret
end

function DragonBattlePlayOffRankRewardCmd:handleReceive( dict )
	Dprint("DragonBattlePlayOffRankRewardCmd:handleReceive")
	
	local tbl, params = self:parseMsg(dict, true)
    Dprint("DragonBattlePlayOffRankRewardCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    -- dump(tbl, "DragonBattlePlayOffRankRewardCmd params")
    CCSafeNotificationCenter:postNotification("DragonBattlePlayOffRewardView:refreshView", params)

	return true
end

return DragonBattlePlayOffRankRewardCmd