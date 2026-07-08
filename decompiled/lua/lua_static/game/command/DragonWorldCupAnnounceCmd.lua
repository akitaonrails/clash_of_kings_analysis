local DragonWorldCupAnnounceCmd = class("DragonWorldCupAnnounceCmd", LuaCommandBase)

function DragonWorldCupAnnounceCmd.create(season, flag, announcement)
  local ret = DragonWorldCupAnnounceCmd.new()
  ret:initWithName("worldcup.announce")
  ret:putParam("season", CCInteger:create(season))
  ret:putParam("flag", CCBool:create(flag))
  ret:putParam("announcement", CCString:create(announcement))
  ret.flag = flag
  return ret
end

function DragonWorldCupAnnounceCmd:handleReceive( dict )
  local tbl, params = self:parseMsg(dict, false)
    Dprint("DragonWorldCupAnnounceCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

  dump(tbl, "DragonWorldCupAnnounceCmd params")

  local postKey = self.flag and "dragon.worldcup.aliAnnounce" or "dragon.worldcup.mineAnnounce"
  CCSafeNotificationCenter:postNotification(postKey, params)

  return true
end

return DragonWorldCupAnnounceCmd