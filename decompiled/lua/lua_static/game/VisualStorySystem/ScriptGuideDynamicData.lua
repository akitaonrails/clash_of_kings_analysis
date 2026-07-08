--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                     动态数据注入集合                                           *
 *                           所有脚本调用的动态数据都应从此文件中添加                                 *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ScriptGuideDynamicData = class("ScriptGuideDynamicData")

--[[********************************************************************************************
 * init -- 注入所有动态数据                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideDynamicData:init()
    self:registerAllDynamicDataCallback()
end

--[[********************************************************************************************
 * registerAllDynamicDataCallback -- 注入所有动态数据                                             *
 *                                   动态数据key均以 dy_ 前缀命名                                  *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideDynamicData:registerAllDynamicDataCallback()
    local dataMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
    dataMgr:registerDynamicDataHool("dy_mainCityLv", "玩家主堡等级", self.getMainCityLv)
    dataMgr:registerDynamicDataHool("dy_AmuletAmount", "玩家当前护身符拥有量", self.getAmuletAmount)
    dataMgr:registerDynamicDataHool("dy_DragonAmount", "玩家当前龙的拥有量", self.getDragonAmount)
    dataMgr:registerDynamicDataHool("dy_DragonSkillAmount", "玩家当前龙技能的拥有量", self.getDragonSkillAmount)
    dataMgr:registerDynamicDataHool("dy_guideGrowLocalCloseTalk", "我要变强中是否关闭对话", self.getGuideGrowLocalCloseTalk)
    dataMgr:registerDynamicDataHool("dy_AllianceJoin", "玩家是否加入联盟", self.getIsAllianceJoin)
    dataMgr:registerDynamicDataHool("dy_SkyLv", "玩家天空之境等级", self.getTheHeavensExploreLv)
end

--[[********************************************************************************************
 * getMainCityLv -- 玩家主堡等级                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideDynamicData:getMainCityLv()
    return FunBuildController:call("getMainCityLv")
end

--[[********************************************************************************************
 * getAmuletAmount -- 玩家当前护身符拥有量                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideDynamicData:getAmuletAmount()
    local control = HeroBadgeController:getInstance()
    local badgeModel = control:getBadgeModel()
    local data = badgeModel:getHeroBadgeBagList()
    if data == nil then 
        return 0
    end
    return #data
end

--[[********************************************************************************************
 * getDragonAmount -- 玩家当前龙技能的拥有量                                                      *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideDynamicData:getDragonAmount()
    local num = 0
    for i, _ in ipairs(DragonController:call("getDragonTotalUuid") or {}) do
        num = num+1
    end
    return num
end

--[[********************************************************************************************
 * getDragonSkillAmount -- 玩家当前龙的拥有量                                                     *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideDynamicData:getDragonSkillAmount()
    local m_allData = Drequire('game.NewDragon.DragonSkillUtils').getAllOwnDragonSkill()
    return #m_allData
end


--[[********************************************************************************************
 * getGuideGrowLocalCloseTalk -- 我要变强中是否关闭对话                                            *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideDynamicData:getGuideGrowLocalCloseTalk()
    local key = "GUIDE_GROW_CLOSE_TALK"..PlayerInfoController:getUid()
    local rel = cc.UserDefault:getInstance():getBoolForKey(key, false)
    if rel then 
        return 1
    end
    return 0
end

--[[********************************************************************************************
 * getIsAllianceJoin -- 玩家是否加入联盟                                        *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideDynamicData:getIsAllianceJoin()
   
    local rel = GlobalData:call("getPlayerInfo"):call("isInAlliance")
    if rel then 
        return 1
    end
    return 0
end 

--[[********************************************************************************************
 * getTheHeavensExploreLv -- 玩家天空之境等级                                        *
 *                                                                                             *
 *=============================================================================================]]
function ScriptGuideDynamicData:getTheHeavensExploreLv()
    local thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    return thCtrl.curExploreLv or 0
end 

return ScriptGuideDynamicData