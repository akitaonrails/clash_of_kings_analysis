local DragonWorldCupHallOfFameCmd = class("DragonWorldCupHallOfFameCmd", LuaCommandBase)

function DragonWorldCupHallOfFameCmd.create(season)
  local ret = DragonWorldCupHallOfFameCmd.new()
  ret:initWithName("worldcup.falloffame")
  ret:putParam("season", CCInteger:create(season))
  return ret
end

function DragonWorldCupHallOfFameCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
    Dprint("DragonWorldCupHallOfFameCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

	dump(tbl, "DragonWorldCupHallOfFameCmd params")

	CCSafeNotificationCenter:postNotification("dragon.worldcup.halloffame", params)

	return true
end

return DragonWorldCupHallOfFameCmd
