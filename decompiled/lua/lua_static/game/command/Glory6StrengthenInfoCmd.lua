Glory6StrengthenInfoCmd = class("Glory6StrengthenInfoCmd", LuaCommandBase)

function Glory6StrengthenInfoCmd.create()
  local ret = Glory6StrengthenInfoCmd.new()
  ret:initWithName("strengthen.info")
  return ret
end

function Glory6StrengthenInfoCmd:handleReceive(dict)

  local flag, params = self:parseMsg(dict)
  Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
  if (type(flag) == "boolean") then
      return flag
  end
  local Glory6Manager = require("game.Glory6.Glory6Manager")
  Glory6Manager.updateReduceData(flag.monthlyCards)
  Glory6Manager.updateBlessData(flag)
  Glory6Manager.RefreshArmyData(flag.skillInfos,flag.count)
  CCSafeNotificationCenter:postNotification("Glory6_strengthen_info",params) --刷新士兵技能信息
  CCSafeNotificationCenter:postNotification("Glory6_soldier_skill_info",params)
  CCSafeNotificationCenter:postNotification("msg_update_army_data")
  
  return true
end

return Glory6StrengthenInfoCmd