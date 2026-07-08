local CiviMiracleCmdHelper = CiviMiracleCmdHelper or {}

------放置
local putMiracleCmd = class("putMiracleCmd", LuaCommandBase)

function putMiracleCmd:create(itemId, index)
  local ret = putMiracleCmd.new()
  ret:initWithName("alliancecivilization.place")
  ret:putParam("itemId", CCString:create(tostring(itemId)))
  ret:putParam("point", CCInteger:create(index))
  return ret
end

function putMiracleCmd:handleReceive( dict )
	Dprint("putMiracleCmd:handleReceive")
	
	local tbl, params = self:parseMsg(dict, true)
    Dprint("putMiracleCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

	dump(tbl, "putMiracleCmd params")

	return true
end


------拆除
local destoryMiracleCmd = class("destoryMiracleCmd", LuaCommandBase)

function destoryMiracleCmd:create(uuid, index)
  local ret = destoryMiracleCmd.new()
  ret:initWithName("alliancecivilization.crash")
  ret:putParam("uuid", CCString:create(uuid))
  ret:putParam("point", CCInteger:create(index))
  return ret
end

function destoryMiracleCmd:handleReceive( dict )
  Dprint("destoryMiracleCmd:handleReceive")
  
  local tbl, params = self:parseMsg(dict, true)
    Dprint("destoryMiracleCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

  dump(tbl, "destoryMiracleCmd params")

  return true
end

--献祭信息
local getSacrificeDataCmd = class("getSacrificeDataCmd", LuaCommandBase)

function getSacrificeDataCmd:create(uuid, index)
  local ret = getSacrificeDataCmd.new()
  ret:initWithName("alliancecivilization.sacrificeInfo")
  return ret
end

function getSacrificeDataCmd:handleReceive( dict )
  Dprint("getSacrificeDataCmd:handleReceive")
  
  local tbl, params = self:parseMsg(dict, true)
    Dprint("getSacrificeDataCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

  dump(tbl, "getSacrificeDataCmd params")

  CCSafeNotificationCenter:postNotification("civiMiracle.data", params)  

  return true
end
--献祭
local sacrificeCmd = class("sacrificeCmd", LuaCommandBase)

function sacrificeCmd:create(sacrificeType, num)
  local ret = sacrificeCmd.new()
  ret:putParam("type", CCInteger:create(atoi(sacrificeType)))
  if num then
    ret:putParam("num", CCInteger:create(atoi(num)))
  end
  ret:initWithName("alliancecivilization.sacrifice")
  return ret
end

function sacrificeCmd:handleReceive( dict )
  Dprint("sacrificeCmd:handleReceive")
  
  local tbl, params = self:parseMsg(dict, true)
    Dprint("sacrificeCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

  dump(tbl, "sacrificeCmd params")

  --recieve reward

  if tbl.reward then
    local rwdArr = luaToArray(tbl.reward)
    PortActController:call("flyReward", rwdArr, false)
    local rwdInfo = RewardController:call("retReward", rwdArr)
    CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
  end

  CCSafeNotificationCenter:postNotification("civiMiracle.sacrifice", params)  
  if tbl.freeTimes then
    local CiviMiracleManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
    CiviMiracleManager.freeTimes = atoi(tbl.freeTimes)
  end
  CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
  return true
end

--星盘升级
local upgradeStarCmd = class("upgradeStarCmd", LuaCommandBase)

function upgradeStarCmd:create(starType, id)
  local ret = upgradeStarCmd.new()
  ret:initWithName("civiMiracle.upgradeStar")
  ret:putParam("type", CCInteger:create(atoi(starType)))
  ret:putParam("id", CCString:create(tostring(id)))
  return ret
end

function upgradeStarCmd:handleReceive( dict )
  Dprint("upgradeStarCmd:handleReceive")
  
  local cmdname = dict:valueForKey("cmd"):getCString()
  if cmdname ~= "civiMiracle.upgradeStar" then
    return false
  end
  
  local params = dict:objectForKey("params")
  if nil == params then
    return true
  end
  if params:objectForKey("errorCode") ~= nil then
    local errorCode = params:valueForKey("errorCode"):getCString()
    if errorCode == "E100334" then
      require("game.allianceTerritory.civiMiracle.CiviMiracleManager").warningResetStarMap(errorCode)
    else
      CCCommonUtilsForLua:call("flyText", getLang(errorCode))
    end

    return true
  end

  local tbl = dictToLuaTable(params)
  dump(tbl, "upgradeStarCmd params")

  --联盟捐献获得积分和荣誉
  if atoi(tbl.infoDic.type) == ALLIANCE_STAR_TYPE then
    require("game.allianceTerritory.civiMiracle.CiviMiracleManager").endDonate(tbl)
  end

  require("game.allianceTerritory.civiMiracle.CiviMiracleManager").updateData(tbl)
  local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
  resourceInfo:call("setResourceData", params)
  CCSafeNotificationCenter:postNotification("civiMiracle.refreshStar")  

  return true
end

--星盘清除cd
local clearCdCmd = class("clearCdCmd", LuaCommandBase)

function clearCdCmd:create()
  local ret = clearCdCmd.new()
  ret:initWithName("civiMiracle.clearCd")
  return ret
end

function clearCdCmd:handleReceive( dict )
  Dprint("clearCdCmd:handleReceive")
  
  local tbl, params = self:parseMsg(dict, true)
    Dprint("clearCdCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

  dump(tbl, "clearCdCmd params")
  
  require("game.allianceTerritory.civiMiracle.CiviMiracleManager").updateData(tbl)
  CCSafeNotificationCenter:postNotification("civiMiracle.donateCDD") 
    
  if params:objectForKey("remainGold") then
    local gold = params:valueForKey("remainGold"):doubleValue()
    local gd = GlobalData:call("shared")
    local playerInfo = gd:call("getPlayerInfo")
    playerInfo:setProperty("gold", gold)
    dump("clearCdCmd  "..tostring(gold))
    CCSafeNotificationCenter:postNotification(MSG_CITY_RESOURCES_UPDATE)
  end

  return true
end

--重置星盘
local resetStarCmd = class("resetStarCmd", LuaCommandBase)

function resetStarCmd:create()
  local ret = resetStarCmd.new()
  ret:initWithName("civiMiracle.resetStar")
  return ret
end

function resetStarCmd:handleReceive( dict )
  Dprint("resetStarCmd:handleReceive")
  
  local tbl, params = self:parseMsg(dict, true)
    Dprint("resetStarCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

  dump(tbl, "resetStarCmd params")

  require("game.allianceTerritory.civiMiracle.CiviMiracleManager").updateData(tbl)
  require("game.allianceTerritory.civiMiracle.CiviMiracleManager").resetStar()
    
  if params:objectForKey("remainGold") then
    local gold = params:valueForKey("remainGold"):doubleValue()
    local gd = GlobalData:call("shared")
    local playerInfo = gd:call("getPlayerInfo")
    playerInfo:setProperty("gold", gold)
    dump("resetStarCmd  "..tostring(gold))
    CCSafeNotificationCenter:postNotification(MSG_CITY_RESOURCES_UPDATE)
  end

  CCSafeNotificationCenter:postNotification("civiMiracle.resetStar")

  return true
end

--获取联盟技能
local getAllianceCiviSkillCmd = class("getAllianceCiviSkillCmd", LuaCommandBase)

function getAllianceCiviSkillCmd:create()
  local ret = getAllianceCiviSkillCmd.new()
  ret:initWithName("allianceCiviSkill.getView")
  return ret
end

function getAllianceCiviSkillCmd:handleReceive( dict )
  Dprint("getAllianceCiviSkillCmd:handleReceive")
  
  local tbl, params = self:parseMsg(dict, true)
    Dprint("getAllianceCiviSkillCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

  dump(tbl, "getAllianceCiviSkillCmd params")

  require("game.allianceTerritory.civiMiracle.CiviMiracleManager").updateAllianceSkills(tbl)

  return true
end

--使用联盟技能
local useAllianceCiviSkillCmd = class("useAllianceCiviSkillCmd", LuaCommandBase)

function useAllianceCiviSkillCmd:create(skillId, targetUid)
  local ret = useAllianceCiviSkillCmd.new()
  ret:initWithName("allianceCiviSkill.useSkill")
  ret:putParam("skillId", CCString:create(tostring(skillId)))
  if targetUid then
    ret:putParam("targetUid", CCString:create(tostring(targetUid)))
  end
  return ret
end

function useAllianceCiviSkillCmd:handleReceive( dict )
  Dprint("useAllianceCiviSkillCmd:handleReceive")
  
  local tbl, params = self:parseMsg(dict, true)
    Dprint("useAllianceCiviSkillCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

  dump(tbl, "useAllianceCiviSkillCmd params")
  CCCommonUtilsForLua:call("flyHint", "", "", getLang("118001"))

  require("game.allianceTerritory.civiMiracle.CiviMiracleManager").updateSkillInfo(tbl.infoDic.skillId, tbl.actTime, tbl.endTime)

  --关闭指定类技能指定页面
  CCSafeNotificationCenter:postNotification("civiMiracle.findPlayerClose")

  return true
end

--使用个人技能
local useSingleCiviSkillCmd = class("useSingleCiviSkillCmd", LuaCommandBase)
function useSingleCiviSkillCmd:create( skillId)
   local ret = useSingleCiviSkillCmd.new()
  ret:initWithName("skill.use")
  ret:putParam("skillId", CCString:create(tostring(skillId)))
  ret.cacheSkillId = skillId
  local ginfo = GlobalData:call("getSelfGeneralInfo")
  if ginfo then
    ret:putParam("gUid", CCString:create(tostring(ginfo:getProperty("uuid"))))
  end
  return ret
end

function useSingleCiviSkillCmd:handleReceive( dict )
  local cmdname = dict:valueForKey("cmd"):getCString()
  if cmdname ~= "skill.use" then
    return false
  end
  MyPrint("useSingleCiviSkillCmd:handleReceive")
  local params = dict:objectForKey("params")
  if nil == params then
    return true
  end
  params:setObject(CCString:create(self.cacheSkillId), "cacheSkillId")
  if params:objectForKey("errorCode") ~= nil then
    local errorCode = params:valueForKey("errorCode"):getCString()
    MyPrint("useSingleCiviSkillCmd:handleReceive ... errorCode .. " .. errorCode)
    CCCommonUtilsForLua:call("flyText", getLang(errorCode))
    CCSafeNotificationCenter:call("postNotification", "msg_useskillcmd_fail", params)
    return true
  end

  local skillId = params:valueForKey("skillId"):getCString()
  if skillId == "" then
    return true
  end

  CCCommonUtilsForLua:call("flyHint", "", "", getLang("118001"))

  GeneralManager:call("updateOneSkillCDInfo", params)

  local effectState = params:objectForKey("effectState")
  if effectState and effectState:objectForKey("501051") then
    local protectTime = effectState:valueForKey("501051"):doubleValue()
    local playerInfo = GlobalData:call("getPlayerInfo")
    playerInfo:setProperty("resourceProtectTimeStamp", protectTime)
  end
  if params:objectForKey("use_item") then
    ToolController:call("pushAddTool", params:objectForKey("use_item"))
  end

  CCSafeNotificationCenter:call("postNotification", "msg_useskillcmd_success", params)
  return true
end

--指定类技能搜索玩家
local searchPlayerCmd = class("searchPlayerCmd", LuaCommandBase)

function searchPlayerCmd:create(type, value, serverId)
  local ret = searchPlayerCmd.new()
  ret:initWithName("king.skill.search.user")
  ret:putParam("type", CCString:create(tostring(type)))
  ret:putParam("value", CCString:create(tostring(value)))
  if serverId then
    ret:putParam("serverid", CCString:create(tostring(serverId)))
  end
  return ret
end

function searchPlayerCmd:handleReceive( dict )
  Dprint("searchPlayerCmd:handleReceive")
  
  local tbl, params = self:parseMsg(dict, true)
    Dprint("searchPlayerCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

  dump(tbl, "searchPlayerCmd params")

  CCSafeNotificationCenter:call("postNotification", "civiMiracle.findPlayer", params)

  return true
end

--推荐星象
local recommendCmd = class("recommendCmd", LuaCommandBase)

function recommendCmd:create(starId)
  local ret = recommendCmd.new()
  ret:initWithName("civiMiracle.recommend")
  ret:putParam("id", CCString:create(tostring(starId)))
  return ret
end

function recommendCmd:handleReceive( dict )
  Dprint("recommendCmd:handleReceive")
  
  local tbl, params = self:parseMsg(dict, true)
    Dprint("recommendCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

  dump(tbl, "recommendCmd params")

  return true
end

--推荐星象
local cancelRecommendCmd = class("cancelRecommendCmd", LuaCommandBase)

function cancelRecommendCmd:create(starId)
  local ret = cancelRecommendCmd.new()
  ret:initWithName("civiMiracle.cancelRecommend")
  ret:putParam("id", CCString:create(tostring(starId)))
  return ret
end

function cancelRecommendCmd:handleReceive( dict )
  Dprint("cancelRecommendCmd:handleReceive")
  
  local tbl, params = self:parseMsg(dict, true)
  Dprint("cancelRecommendCmd:handleReceive | parse tbl=", tbl)
  if (type(tbl) == "boolean") then
      return tbl
  end

  dump(tbl, "cancelRecommendCmd params")
  
  return true
end

function CiviMiracleCmdHelper.putMiracle(itemId, index)
  local cmd = putMiracleCmd:create(itemId, index)
  cmd:send()
end

function CiviMiracleCmdHelper.destoryMiracle(uuid, index)
  local cmd = destoryMiracleCmd:create(uuid, index)
  cmd:send()
end

function CiviMiracleCmdHelper.getSacrificeData()
  local cmd = getSacrificeDataCmd:create()
  cmd:send()
end

function CiviMiracleCmdHelper.sacrifice(sacrificeType, num)
  local cmd = sacrificeCmd:create(sacrificeType, num)
  cmd:send()
end

function CiviMiracleCmdHelper.upgradeStar(starType, id)
  local cmd = upgradeStarCmd:create(starType, id)
  cmd:send()
end

function CiviMiracleCmdHelper.clearCd()
  local cmd = clearCdCmd:create()
  cmd:send()
end

function CiviMiracleCmdHelper.resetStar()
  local cmd = resetStarCmd:create()
  cmd:send()
end

function CiviMiracleCmdHelper.getAllianceCiviSkill()
  local cmd = getAllianceCiviSkillCmd:create()
  cmd:send()
end

function CiviMiracleCmdHelper.useAllianceCiviSkill(skillId, targetUid)
  local cmd = useAllianceCiviSkillCmd:create(skillId, targetUid)
  cmd:send()
end

function CiviMiracleCmdHelper.useSingleCiviSkill(skillId)
  local cmd = useSingleCiviSkillCmd:create(skillId)
  cmd:send()
end

function CiviMiracleCmdHelper.searchPlayer(type, value, serverId)
  local cmd = searchPlayerCmd:create(type, value, serverId)
  cmd:send()
end

function CiviMiracleCmdHelper.recommend(starId)
  local cmd = recommendCmd:create(starId)
  cmd:send()
end

function CiviMiracleCmdHelper.cancelRecommend(starId)
  local cmd = cancelRecommendCmd:create(starId)
  cmd:send()
end

return CiviMiracleCmdHelper