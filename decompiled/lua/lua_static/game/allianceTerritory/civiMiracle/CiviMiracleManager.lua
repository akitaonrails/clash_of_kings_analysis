--献祭
SACRIFICE_SHOW = 1
--联盟星盘
ALLIANCE_STAR_SHOW = 2
--个人星盘
SOLO_STAR_SHOW = 3
--技能
STAR_SKILL_SHOW = 4

--联盟星象
ALLIANCE_STAR_TYPE = 1
--个人星象
SOLO_STAR_TYPE = 2

--联盟技能类型
ALLIANCE_SKILL_TYPE = 0
--个人技能类型
GENERAL_SKILL_TYPE = 1

--属性星象
PROPERTY_STAR = 1
--个人技能星象
SOLO_SKILL_STAR = 2
--联盟技能星象
ALLI_SKILL_STAR = 3

--星盘最大推荐数
local ALLI_STAR_MAX_RECOMMEND = 3

local CiviMiracleManager = class("CiviMiracleManager")

function CiviMiracleManager.initConfig(params)
	if params == nil then return end

  	local civiMiracle = params:objectForKey("civiMiracle")
    if civiMiracle then
        civiMiracle = tolua.cast(civiMiracle, "CCDictionary")

        civiMiracle = dictToLuaTable(civiMiracle)

        CiviMiracleManager.allianceStars = CiviMiracleManager.allianceStars or {}
        CiviMiracleManager.soloStars = CiviMiracleManager.soloStars or {}
        -- CiviMiracleManager.allianceStars = {}
        -- CiviMiracleManager.soloStars = {}
        CiviMiracleManager.effects = {}
        CiviMiracleManager.allianceSkills = {}
        CiviMiracleManager.skillEffects = {}
        CiviMiracleManager.recommend = {}

        CiviMiracleManager.updateData(civiMiracle)
    end
    -- 奇迹石月卡 是否有免费次数
    if not CiviMiracleManager.canRewardNum then
        CiviMiracleManager.canRewardNum = 0
    end
    local MirStoneData = params:objectForKey("MirStoneData")
    if MirStoneData then
        MirStoneData = tolua.cast(MirStoneData, "CCDictionary")
        MirStoneData = dictToLuaTable(MirStoneData)
        if MirStoneData.canReward and CiviMiracleManager.canRewardNum == 0 then
            CiviMiracleManager.canRewardNum = tonumber(MirStoneData.canReward)
            Dprint("canRewardNum ", CiviMiracleManager.canRewardNum)
        end
    end
end


--填充星盘
function CiviMiracleManager.fullStars()
    CiviMiracleManager.allianceStars = CiviMiracleManager.allianceStars or {}
    CiviMiracleManager.soloStars = CiviMiracleManager.soloStars or {}
    CiviMiracleManager.civiType = CiviMiracleManager.civiType or 4
    CiviMiracleManager.civiType = CiviMiracleManager.civiType > 0 and CiviMiracleManager.civiType or 1

    local fullStars = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "wonders_star_map"))
    for k, v in pairs(fullStars) do
        if v.civilization == tostring(CiviMiracleManager.civiType) then
            if CiviMiracleManager.allianceStars[v.id] == nil then
                CiviMiracleManager.allianceStars[v.id] = {
                    ["lv"] = 0,
                    ["maxLv"] = atoi(v.maxlevel),
                    ["np"] = 0,
                    ["mp"] = v.allianceres_max,
                }
            end

            if CiviMiracleManager.soloStars[v.id] == nil then
                CiviMiracleManager.soloStars[v.id] = {
                    ["lv"] = 0,
                    ["maxLv"] = 0,
                }
            end 
        end
    end
end

function CiviMiracleManager.clearStarMap()
    CiviMiracleManager.allianceStars = {}
    CiviMiracleManager.soloStars = {}
end

function CiviMiracleManager.updateData(data)
    if data.civiType then
        CiviMiracleManager.civiType = atoi(data.civiType)
    end

    if data.time2gold then
        CiviMiracleManager.time2gold = atoi(data.time2gold)
    end

    if data.tconfigId then
        CiviMiracleManager.tconfigId = data.tconfigId
    end

    if data.pointIndex then
        CiviMiracleManager.pointIndex = data.pointIndex
    end

    if data.exponent then
        CiviMiracleManager.exponent = atoi(data.exponent)
    end

    if data.resetGold then
        CiviMiracleManager.resetGold = atoi(data.resetGold)
    end

    if data.cdTime then
        CiviMiracleManager.cdTime = atoi(data.cdTime) / 1000
    end

    if data.cdHours then
        CiviMiracleManager.cdHours = atoi(data.cdHours)
    end

    if data.allianceStars then
        for index, value in ipairs(data.allianceStars) do
            CiviMiracleManager.allianceStars[value.id] = value
        end
    end

    if data.soloStars then
        for index, value in ipairs(data.soloStars) do
            CiviMiracleManager.soloStars[value.id] = value
        end
    end

    --星盘buff
    if data.effects then
        CiviMiracleManager.effects = {}
        for index, value in ipairs(data.effects) do
            CiviMiracleManager.effects[value.k] = atoi(value.v)
        end
    end

    --联盟技能buff
    if data.alliCiviEffs then
        CiviMiracleManager.skillEffects = {}
        for index, value in ipairs(data.alliCiviEffs) do
            CiviMiracleManager.skillEffects[value.effectId] = {}
            CiviMiracleManager.skillEffects[value.effectId].value = atoi(value.effectValue)
            CiviMiracleManager.skillEffects[value.effectId].actTime = atoi(value.actTime) / 1000
        end
    end

    --星盘推荐
    if data.recommend then
        CiviMiracleManager.recommend = {}
        for index, value in ipairs(data.recommend) do
            CiviMiracleManager.recommend[value.id] = 1
        end
    end

    --完成分享
    if data.finishinfo then
        CiviMiracleManager.shareCiviMiracleFinish(data.finishinfo)
    end

    --免费献祭次数
    CiviMiracleManager.freeTimes = 0
    if data.freeTimes then
        CiviMiracleManager.freeTimes = tonumber(data.freeTimes)
        Dprint("cjy CiviMiracleManager.freeTimes ", CiviMiracleManager.freeTimes)
    end
end

--联盟成员升级联盟星盘推送
function CiviMiracleManager.updateAllianceStar(data)
    if CiviMiracleManager.allianceStars == nil then
        CiviMiracleManager.allianceStars = {}
    end

    if CiviMiracleManager.soloStars == nil then
        CiviMiracleManager.soloStars = {}
    end

    if data.id then
        CiviMiracleManager.allianceStars[data.id] = data

        --提高个人星盘上限
        if CiviMiracleManager.soloStars[data.id] then
            CiviMiracleManager.soloStars[data.id].maxLv = atoi(data.lv)
        end
    end

    CCSafeNotificationCenter:postNotification("civiMiracle.refreshStar")
end

--联盟奇迹是否存在
function CiviMiracleManager.isCiviMiracleExist(dict)
    if dict then
        if atoi(CiviMiracleManager.pointIndex) > 0 and atoi(CiviMiracleManager.civiType) > 0 then
            dict:setObject(CCString:create("true"), "exist")
        end
    end
end

--联盟奇迹是否存在，lua调用
function CiviMiracleManager.isCiviMiracleExistForLua()
    if atoi(CiviMiracleManager.pointIndex) > 0 and atoi(CiviMiracleManager.civiType) > 0 then
        return true
    end

    return false
end

function CiviMiracleManager.shareCiviMiracleBuild(buildData)
    local itemId = atoi(buildData.item) + 1
    local point = tostring(buildData.point)

    local param = {
        {
            type = 2,
            dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_building", tostring(itemId), "name"),
            textColor = "0:0:255"
        },
        {
            type = 2,
            dialog= "250084",
            textColor = "0:0:255"
        }
    }

    local chat = require("game.controller.ChatSharedController")
    chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, "221057", param, "civiMiracleShare", point)
end

function CiviMiracleManager.shareCiviMiracleHelp(helpData)
    local helpType = helpData.helpType or 1
    local dialogId = "250082"
    if helpType == 2 then
        dialogId = "250083"
    end

    local point = CiviMiracleManager.pointIndex
    local itemId = atoi(CiviMiracleManager.tconfigId) + 1


    local param = {
        {
            type = 2,
            dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_building", tostring(itemId), "name"),
            textColor = "0:0:255"
        },
        {
            type = 2,
            dialog= "250084",
            textColor = "0:0:255"
        }
    }

    local chat = require("game.controller.ChatSharedController")
    chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, dialogId, param, "civiMiracleShare", point)

    CCCommonUtilsForLua:call("flyHint", "", "", getLang("250086")) --250086=请求成功
end

function CiviMiracleManager.shareCiviMiracleFinish(finishData)
    local itemId = finishData.item
    local point = finishData.point
    local level = finishData.level

    local param1 = {
        {
            type = 2,
            dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_building", tostring(itemId), "name"),
            textColor = "0:0:255"
        },
    } 

    local param2 = {
        {
            type = 2,
            dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_building", tostring(atoi(itemId) + 1), "name"),
            textColor = "0:0:255"
        },
        {
            type = 2,
            dialog= "250084",
            textColor = "0:0:255"
        }
    }

    local chat = require("game.controller.ChatSharedController")
    
    --刚放上去就是1级
    if atoi(level) > 1 then 
        chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, "221077", param1, "civiMiracleShare", point)
    end

    --小于4级代表没有完全建好
    if atoi(level) < 4 then
        chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, "221076", param2, "civiMiracleShare", point)
    end
end

function CiviMiracleManager.resetStar()
    for k, v in pairs(CiviMiracleManager.soloStars or {}) do
        CiviMiracleManager.soloStars[k].lv = 0
    end

    --清除星盘buff
    CiviMiracleManager.effects = { }
    --重置个人技能类型
    GeneralManager:call("resetSkillCDMapType")
end

function CiviMiracleManager.getEffectValueByNum(num)
    local effects = CiviMiracleManager.effects
    if not effects then return 0 end

    local skillEffects = CiviMiracleManager.skillEffects
    if not skillEffects then return 0 end
    local numStr = tostring(num)
    local ret = atoi(effects[numStr])
    
    --退盟联盟技能作用号不生效
    -- if GlobalData:call("getPlayerInfo"):call("isInAlliance") then
    if PlayerInfoController:isInAlliance() then
        if skillEffects[numStr] then
            local nowTime = getTimeStamp()
            if nowTime < skillEffects[numStr].actTime then
                ret = ret + skillEffects[numStr].value
            end
        end
    end

    return ret
end

function CiviMiracleManager.updateAllianceSkills(data)
    if data and data.skillArray then
        for index, value in ipairs(data.skillArray) do
            CiviMiracleManager.updateSkillInfo(value.skillId, value.actTime, value.endTime)
        end
    end
end

function CiviMiracleManager.updateSkillInfo(skillId, actTime, endTime)
    CiviMiracleManager.allianceSkills[tostring(skillId)] = {}
    CiviMiracleManager.allianceSkills[tostring(skillId)].skillId = skillId
    CiviMiracleManager.allianceSkills[tostring(skillId)].actTime = atoi(actTime) / 1000
    CiviMiracleManager.allianceSkills[tostring(skillId)].endTime = atoi(endTime) / 1000
end

function CiviMiracleManager.getStarsByType(starType)
    if starType == ALLIANCE_STAR_TYPE then
        return CiviMiracleManager.allianceStars or {}
    else
        return CiviMiracleManager.soloStars or {}
    end
end

function CiviMiracleManager.getAllPoints(starType)
    local allPoints = 0
     if starType == ALLIANCE_STAR_TYPE then
        for k, v in pairs(CiviMiracleManager.allianceStars or {}) do
            allPoints = allPoints + atoi(v.lv)
        end
    else
        for k, v in pairs(CiviMiracleManager.soloStars or {}) do
            local pType = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", k, "type"))
            --联盟技能不算加点
            if pType ~= ALLI_SKILL_STAR then
                allPoints = allPoints + atoi(v.lv)
            end
        end
    end

    return allPoints
end

function CiviMiracleManager.getItemCostNum(starType, base)
    local allPoints = CiviMiracleManager.getAllPoints(starType)
    if allPoints == 0 or allPoints == 1 then
        return base
    end

    local exponent = atoi(CiviMiracleManager.exponent)
    return base * math.pow(allPoints, exponent)
end

--获取星盘增强的领主技能信息
function CiviMiracleManager.getSkillCiviBase(skillId)
    if CCCommonUtilsForLua:isFunOpenByKey("civilazation_wonders_skill") then  
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        if not playerInfo:call("isInAlliance") then return end

        local skillInfos = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "wonders_skill"))
        for k, v in pairs(skillInfos) do
            if atoi(v.category) == GENERAL_SKILL_TYPE and v.skill == tostring(skillId) then
                return v.base
            end
        end
    end
end

--个人技能是否激活(星盘)
function CiviMiracleManager.isSoloSkillActive(skillId)
    for starId, data  in pairs(CiviMiracleManager.soloStars) do
        local skill = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", starId, "skill")
        if skill == skillId then
            return atoi(data.lv) > 0
        end
    end
    return false
end

--联盟技能是否激活(星盘)
function CiviMiracleManager.isAlliSkillActive(skillId)
    for starId, data  in pairs(CiviMiracleManager.allianceStars) do
        local skill = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", starId, "skill")
        if skill == skillId then
            return atoi(data.lv) > 0
        end
    end
    return false
end

--通过技能id获取星盘id
function CiviMiracleManager.getStarIdBySkillId(skillId)
    for starId, data  in pairs(CiviMiracleManager.allianceStars) do
        local skill = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", starId, "skill")
        if skill == skillId then
            return starId
        end
    end
    return ""
end

--献祭是否解锁
function CiviMiracleManager.isSacrificeLock()
    if CiviMiracleManager.tconfigId then
        local level = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_building", CiviMiracleManager.tconfigId, "level")
        return atoi(level) < 2
    end  

    return true
end

--个人星盘是否解锁
function CiviMiracleManager.isSoloStarMapLock()
    if CiviMiracleManager.tconfigId then
        local level = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_building", CiviMiracleManager.tconfigId, "level")
        return atoi(level) < 3
    end  

    return true
end

--奇迹技能是否解锁
function CiviMiracleManager.isMiracleSkillLock()
    if CiviMiracleManager.tconfigId then
        local level = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_building", CiviMiracleManager.tconfigId, "level")
        return atoi(level) < 4
    end  

    return true
end

function CiviMiracleManager.getCiviMiracleFreeTimes(dict)
    if dict and CiviMiracleManager.freeTimes then
        dict:setObject(CCString:create(tostring(CiviMiracleManager.freeTimes)), "freeTimes")
    end
end

function CiviMiracleManager.getQIJISHIFreeTimes(dict)
    Dprint("CiviMiracleManager.canRewardNum ", CiviMiracleManager.canRewardNum)
    if dict and CiviMiracleManager.canRewardNum > 0 then
        dict:setObject(CCString:create(tostring(CiviMiracleManager.canRewardNum)), "freeTimes")
    end
end

function CiviMiracleManager.isQIJISHICanReward()
    if CiviMiracleManager.canRewardNum > 0 then
        return true
    else
        return false
    end
end

--小地图获取文明奇迹显示
function CiviMiracleManager.getCiviMiraclePic(dict)
    if dict then
        if atoi(CiviMiracleManager.pointIndex) > 0 and atoi(CiviMiracleManager.civiType) > 0 then
            local civiMiraclePic = string.format("wonder_%d_3_small.png", CiviMiracleManager.civiType)
            dict:setObject(CCString:create(civiMiraclePic), "civiMiraclePic")
            dict:setObject(CCString:create(CiviMiracleManager.pointIndex), "pointIndex")
        end
    end
end

--提示玩家重置星盘
function CiviMiracleManager.warningResetStarMap(errorcode)
    if errorcode then
        local gold = atoi(CiviMiracleManager.resetGold)
        local function callback() 
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            if gold > playerInfo:getProperty("gold") then
                YesNoDialog:call("gotoPayTips")
                return
            end
            require("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper").resetStar()
        end
        local func = cc.CallFunc:create(callback)
        YesNoDialog:call("showButtonAndGold", getLang(errorcode), func, getLang("250056"), gold)
    end
end

--联盟星盘捐献获得积分和荣誉
function CiviMiracleManager.endDonate(data)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")

    if data.point then
        allianceInfo:setProperty("point", atoi(data.point))
    end

    if data.accPoint then
        allianceInfo:setProperty("accPoint", atoi(data.accPoint))
    end

    if data.contrb then
        local contrb = atoi(data.contrb)
        CCCommonUtilsForLua:call("flyHint", "Contribution_icon.png", "", 
            getLang("115808", CC_CMDITOA(contrb), CC_CMDITOA(contrb)), 3, 100, true)
    end
end

--星象是否被推荐
function CiviMiracleManager.isStarRecommended(starId)
    return CiviMiracleManager.recommend and CiviMiracleManager.recommend[starId] == 1 or false
end

--是否可以还可以推荐
function CiviMiracleManager.isCanRecommended()
    local count = 0
    
    for starId, v in pairs(CiviMiracleManager.recommend or {}) do
        local civiType = CCCommonUtilsForLua:call("getPropByIdGroup", "wonders_star_map", starId, "civilization")
        if atoi(civiType) == atoi(CiviMiracleManager.civiType) then
            count = count + 1
        end
    end

    return count < ALLI_STAR_MAX_RECOMMEND
end


--@description:文明奇迹是否已建完 
--@param : nil
--@return: bool
function CiviMiracleManager.isMiracleBuildComplete()
    if CiviMiracleManager.tconfigId then
        local level = CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_building", CiviMiracleManager.tconfigId, "level")
        return atoi(level) >= 4
    end  
    return false
end

--@description: 获取文明奇迹当前建筑外形
--@param : nil
--@return: string
function CiviMiracleManager.getMiracleBuildPictureByState(state)
    state = nil == state and 3 or state
    if atoi(CiviMiracleManager.pointIndex) > 0 and atoi(CiviMiracleManager.civiType) > 0 then        
        local civiMiraclePic = string.format("wonder_%d_%d.png", CiviMiracleManager.civiType,state)
        return civiMiraclePic       
    end
end


--@description:跳转到奇迹建筑 
--@param : nil
--@return: nil
function CiviMiracleManager.jumpToWorldBuildIndex()
    if CiviMiracleManager.isCiviMiracleExistForLua() then
        PopupViewController:call("forceClearAll", true)
        local point = WorldController:call('getPointByIndex', atoi(CiviMiracleManager.pointIndex))
        local sceneid = SceneController:call("getCurrentSceneId")
        local scene = WorldMapView:call("instance")
        if sceneid == SCENE_ID_WORLD and scene ~= nil then
            scene:call("gotoTilePoint", point)
        else
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, atoi(CiviMiracleManager.pointIndex))
        end        
    end
end
--请求个人星盘是否被重置（退出联盟时个人星盘会被重置）
function CiviMiracleManager.soloStarsResetTip()
    local function isSoloStarsNil()
        for k, v in pairs(CiviMiracleManager.soloStars or {}) do
            if  tonumber(v.lv) > 0 then
               return false
            end
        end
        return true
    end
     --联盟奇迹存在&&个人星盘已解锁&&个人星盘数据（soloStars）是空的
    if  CiviMiracleManager:isCiviMiracleExistForLua() and not CiviMiracleManager.isSoloStarMapLock()  and isSoloStarsNil() then
        utils.requestServer( 'civiMiracle.userResetSign', 
        {}, nil, function ( tbl )
            CiviMiracleManager.parseSoloStarsReset(tbl)
        end ,nil)
        
    end

end
function CiviMiracleManager.parseSoloStarsReset(tbl)
   if tbl.resetSign == "1" then
       --弹出提示 个人星盘已重置，请重新激活!
        local function confirmFunc()
            --跳转个人星盘
           local view = Drequire("game.allianceTerritory.civiMiracle.CiviMiracleFunctionView"):create(SOLO_STAR_SHOW) 
           if view then
             PopupViewController:addPopupInView(view)
           end
        end
        YesNoDialog:show(getLang("52045667"),confirmFunc) 
    end
end
function CiviMiracleManager.purge()
	CiviMiracleManager.civiType = nil
    CiviMiracleManager.exponent = nil
    CiviMiracleManager.cdTime = nil
    CiviMiracleManager.cdHours = nil
    CiviMiracleManager.time2gold = nil
    CiviMiracleManager.tconfigId = nil
    CiviMiracleManager.pointIndex = nil

    CiviMiracleManager.allianceStars = nil
    CiviMiracleManager.soloStars = nil
    CiviMiracleManager.effects = nil
    CiviMiracleManager.skillEffects = nil
    CiviMiracleManager.recommend = nil
    CiviMiracleManager.freeTimes = nil
    CiviMiracleManager.canRewardNum = nil
end

return CiviMiracleManager