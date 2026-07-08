local DragonBattleRankRewardCmd = class("DragonBattleRankRewardCmd", LuaCommandBase)

function DragonBattleRankRewardCmd:create()
  local ret = DragonBattleRankRewardCmd.new()
  ret:initWithName("dragonbattle.rankreward")
  return ret
end

function DragonBattleRankRewardCmd:handleReceive( dict )
	Dprint("DragonBattleRankRewardCmd:handleReceive")
	
	local tbl, params = self:parseMsg(dict, true)
    Dprint("DragonBattleRankRewardCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    -- dump(tbl, "DragonBattleRankRewardCmd params")
    CCSafeNotificationCenter:postNotification("GroupRankRewardNode:refreshNode", params)

	return true
end

return DragonBattleRankRewardCmd