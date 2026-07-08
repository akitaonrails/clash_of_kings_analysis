-- @Author: yanwei
-- @Date: 2021-02-25 14:36:37
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-02-25 14:36:37
-- 英雄信物控制类
local HeroBadgeController = class('HeroBadgeController')
local instance = nil

function HeroBadgeController:getInstance()
    if not instance then
        instance = HeroBadgeController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
        instance:init()
    end
    return instance
end

function HeroBadgeController:purge()
    instance = nil
end

function HeroBadgeController:ctor()
    
end

function HeroBadgeController:init()
    -- model
    self.m_badgeModel = require('game.hero.badge.models.HeroBadgeModel'):create()
    self.m_configModel = require('game.hero.badge.models.HeroBadgeConfigModel'):create()
    self.m_badgeGemModel = require('game.hero.badge.models.HeroBadgeGemModel'):create()
    -- cmdManager
    self.m_cmdManager = require('game.hero.badge.models.HeroBadgeCmd'):create()
end

function HeroBadgeController:getBadgeModel()
    return self.m_badgeModel
end

function HeroBadgeController:getConfigModel()
    return self.m_configModel
end

function HeroBadgeController:getCmdManager()
    return self.m_cmdManager
end

function HeroBadgeController:getBadgeGemModel()
    return self.m_badgeGemModel
end

function HeroBadgeController:isOpenBadge()
    -- 开启信物条件
    local isOpen = isFunOpenByKey('hero_badge')
    -- 开放等级
    local k = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "hero_badge", "k1") or ""
    local openLv = 0
    if not string.isNilOrEmpty(k) then
        openLv = tonumber(k)
    end
    local mainCityLv = FunBuildController:call("getMainCityLv")
    mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    return isOpen and mainCityLv>=openLv
end

function HeroBadgeController:isOpenBadgeReforge()
    -- 信物重塑开关
    local isOpen = isFunOpenByKey('hero_badge_reforge')
    return isOpen
end

function HeroBadgeController:checkBadgeData()
    -- 检查背包数据
    local isLoadDone = self.m_badgeModel:isLoadDone()
    if not isLoadDone then
        self.m_cmdManager:reqBadgeList()
    end
end

function HeroBadgeController:parseServerConfig(dataConfig)
    -- 服务器的固定配置
    if dataConfig then
        local item = dataConfig:objectForKey("badgeInfo")
        if item then
            self.m_configModel:initServerConfig(dictToLuaTable(item))
		end
    end
end

function HeroBadgeController:getEffectStr(_effect, _value, _format)
    -- 作用号的组合
    _effect = _effect or ''
    _format = _format or '%.2f'
    if not string.isNilOrEmpty(_effect) then
        _effect = string.split(_effect, ';')[1]
    end
    local format1 = CCCommonUtilsForLua:call("getEffPM", _effect)
    local format2 = CCCommonUtilsForLua:call("getEffFormat", _effect)
    return string.format("%s".._format.."%s", format1, _value, format2)
end

function HeroBadgeController:getEffectStr2(_effect, _value, _format)
    -- 作用号的组合
    _effect = _effect or ''
    _format = _format or '%.2f'
    if not string.isNilOrEmpty(_effect) then
        _effect = string.split(_effect, ';')[1]
    end
    local format1 = CCCommonUtilsForLua:call("getEffPM", _effect)
    local format2 = CCCommonUtilsForLua:call("getEffFormat", _effect)
    if format1 == "-" then
        return string.format("%s".._format.."%s", format1, _value, format2)
    else
        return string.format(_format.."%s", _value, format2)
    end
end

function HeroBadgeController:getEffectStr3(_effect, _value, _format)
    -- 作用号的组合
    _effect = _effect or ''
    _format = _format or '%.2f'
    if not string.isNilOrEmpty(_effect) then
        _effect = string.split(_effect, ';')[1]
    end
    local format2 = CCCommonUtilsForLua:call("getEffFormat", _effect)
     return string.format("+".._format.."%s", _value, format2)
end

function HeroBadgeController:getRandomData(id, star)
    local temp_data = self.m_configModel:getBadgeBaseById(id)
    if temp_data then
        local randomData = self.m_configModel:getHeroBadgeRandomConfig()
        local temp_array = {}
        local temp_str = '' .. star
        local isSingle = true
        for index, value in pairs(randomData) do
            if temp_data.type == value.type and temp_str == value.star then
                if #temp_array > 0 then
                    isSingle = false
                    break
                end
                table.insert(temp_array, value)
            end
        end
        if isSingle and #temp_array > 0 then
            return temp_array[1]
        end
    end
end

function HeroBadgeController:getBadgeBaseById(id)
    return self.m_configModel:getBadgeBaseById(id)
end

function HeroBadgeController:canOperateHero(heroId)
    -- 是否可操作英雄 空闲、驻守、官职情况可操作
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    if heroInfo then
        local includes = {
            [HeroState.Free] = true, 
            [HeroState.Garrison] = true,
            [HeroState.Office] = true,
        }
        if includes[heroInfo.state] then
            return true
        end
    end
    -- 671837=该英雄出征中，无法执行此操作。
    -- 671838=该英雄被俘虏中，无法执行此操作。
    -- 671839=该英雄已死亡，无法执行此操作。
    -- 671771=该护身符在使用中，无法分解或卸下
    local dialog = '671771'
    local excludes = {
        [HeroState.March] = '671837', -- 出征
        [HeroState.Captured] = '671838', -- 被俘虏
        [HeroState.Dead] = '671839', -- 死亡
    }
    dialog = excludes[heroInfo.state] or dialog
    CCCommonUtilsForLua:call("flyHint","","",getLang(dialog))
end

function HeroBadgeController:canOperateBadge(uuid)
    -- 是否可以操作信物  包括升级、升星、穿戴、卸载
    local badgeObj = self.m_badgeModel:getHeroBadgeByUuid(uuid)
    local put = badgeObj.put
    if put == '0' then
        return true
    end
    
    return self:canOperateHero(put)
end

function HeroBadgeController:parseDialog(dialogStr)
    -- 解析dialog dialog3="9441815|103445|103847"  后面的为参数
    dialogs = string.split(dialogStr, '|')
    local strId = dialogs[1]
    table.remove(dialogs, 1)
    return getLangWithTable(strId, dialogs)
end

function HeroBadgeController:checkBagFull()
    -- 检查背包是否已满
    local max = self.m_configModel:getServerConfig().k4
    local num = self.m_badgeModel:getBagTotalNum()
    if num>=max then
        LuaController:flyHint("", "", getLang('9711936'))--9711936=阵法仓库已满
        return true
    end
    return false
end

function HeroBadgeController:showGuideView()
    CCLoadSprite:call("loadDynamicResourceByName", "TreasureMap_face")
    local Introduce =  Drequire("game.FestivalActivities.TreasureMap.TreasureMapActIntroduce")
    local view = Introduce:create( "hero_badge_guide")
    PopupViewController:addPopupView(view)
end

function HeroBadgeController:onPushEvent(msg, tbl)
    -- 消息推送
    if msg == 'push.badge.info' then
        self.m_badgeModel:dealBadgeInfo(tbl)
        gNotifierCenter:trigger(Events.HeroBadgeOnInfo, tbl.badgeList)
    elseif msg == 'push.badge.add' then
        self.m_badgeModel:dealBadgeAdd(tbl.badge)
        gNotifierCenter:trigger(Events.HeroBadgeOnAdd, tbl.badge)
    end
end

function HeroBadgeController:todoHeroBadge(dict)
    -- 处理c++调用
    local tbl = dictToLuaTable(dict)
    local action = tbl.action
    if action == 'create_iconNode' then
        local iconSize = tonumber(tbl.iconSize) or 100
        local rewardDict = tbl.rewardDict
        local heroBadge = rewardDict.heroBadge
        local config = self.m_configModel:getBadgeBaseById(rewardDict.id)
        local _name = getLang(config.name)
        
        local iconNode = Drequire('game.hero.badge.HeroBadgeRewardItem'):create()
        iconNode:refreshCell(heroBadge)
        iconNode:setItemSize(iconSize)
        dict:setObject(CCString:create(_name), "name")
        dict:setObject(iconNode, "iconNode")
    end
end

function HeroBadgeController:showBadgeListView(list)
    -- 信物展示列表
    for k,v in ipairs(list) do
        self.m_badgeModel:setBaseConfig(v)
    end
    local FTChestUseView = Drequire('game.formationTrain.common.FTChestUseView')
    local view = FTChestUseView:create(list, 2)
    PopupViewController:addPopupView(view)
end

function HeroBadgeController:loadBadgeRes()
    -- 加载信物资源
    CCLoadSprite:call("loadDynamicResourceByName", "hero_badge_face")
    CCLoadSprite:call("loadDynamicResourceByName", "hero_badge3_face")
    CCLoadSprite:call("loadDynamicResourceByName", "hero_badge4_face")
end

-- 单个护身符等级战力
function HeroBadgeController:getSingleHeroBadgeLevelPower(color, star, level)
	local summary = PowerCtrl:getInstance():getSummary("WithHero_BadgeLv")
	local power = summary:summaryPower(color, star, level)
	return power
end

-- 单个护身符净化战力
function HeroBadgeController:getSingleHeroBadgeRandomPower(id)
    local tmpVec = string.split(id, ";")
    local value = "0"
    local level = tmpVec[2]
    if not self.m_cfg then
        self.m_cfg = luaXmlController:getGroupByKey('luaxml_power_common_hero_badge_random')
    end
    local cfg = self.m_cfg
    local key = "hero_badge_random;"..tmpVec[1]
    if not table.isNilOrEmpty(cfg) then
        local cfgOne = cfg[key]
        if cfgOne ~= nil then
            value = cfgOne.value
        end
    end

	local summary = PowerCtrl:getInstance():getSummary("WithHero_BadgeRandom")
	local power = summary:summaryPower(level, value)
	return power
end

--单个护身符的总战力
function HeroBadgeController:getSingleHeroBadgeAllPower(attUpLevel, color, star, level)
    if not self.summary_heroBadge_data then
        self.summary_heroBadge_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "WithHero_Badge", "formulaIds")
    end

    local summary_data_ids = string.split(self.summary_heroBadge_data, ";") 
    if summary_data_ids == "" then
        return 0
    end
    
    local power1 = 0
    local power2 = 0
    for index, value in ipairs(summary_data_ids) do
        if value == "WithHero_BadgeLv" then
            power1 = HeroBadgeController:getSingleHeroBadgeLevelPower(color, star, level)
        elseif value == "WithHero_BadgeRandom" then
            local tmpVec = string.split(attUpLevel, "|")
            for i, extCfg in pairs(tmpVec) do
                if extCfg ~= "" then
                    power2 = power2 + HeroBadgeController:getSingleHeroBadgeRandomPower(extCfg)
                end
            end
        end
    end
    local power = power1 + power2;
    return power;
end

return HeroBadgeController
