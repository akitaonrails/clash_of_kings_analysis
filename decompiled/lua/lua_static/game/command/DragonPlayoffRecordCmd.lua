local DragonPlayoffRecordCmd = class("DragonPlayoffRecordCmd", LuaCommandBase)

function DragonPlayoffRecordCmd:create()
  local ret = DragonPlayoffRecordCmd.new()
  ret:initWithName("dragon.off.battle.exploits")
  return ret
end

function DragonPlayoffRecordCmd:handleReceive( dict )
	Dprint("DragonPlayoffRecordCmd:handleReceive")
	
	local tbl, params = self:parseMsg(dict, true)
    Dprint("DragonPlayoffRecordCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    -- dump(tbl, "DragonPlayoffRecordCmd params")
    CCSafeNotificationCenter:postNotification("DragonPlayoffRewcordView:refreshView", params)

	return true
end

return DragonPlayoffRecordCmd