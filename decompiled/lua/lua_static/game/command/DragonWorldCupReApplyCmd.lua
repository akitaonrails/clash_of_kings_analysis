local DragonWorldCupReApplyCmd = class("DragonWorldCupReApplyCmd", LuaCommandBase)

function DragonWorldCupReApplyCmd.create(zone)
  local ret = DragonWorldCupReApplyCmd.new()
  ret:initWithName("worldcup.reApply")
  ret:putParam("zone", CCString:create(zone))
  ret.armys = armys
  return ret
end

function DragonWorldCupReApplyCmd:handleReceive( dict )
  local tbl, params = self:parseMsg(dict, true)
  if type(tbl) == "boolean" then return tbl end
  require("game.dragonWorldCup.DragonWorldCupManager").applySuccess(tbl)
  CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201254"))
  CCSafeNotificationCenter:postNotification("msg.worldcup.signup")
  return true
end

return DragonWorldCupReApplyCmd
