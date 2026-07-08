local NightCityController = class("NightCityController")
require('game.NightCity.NightCityEvents')

local s_night_city_instance = nil

function NightCityController.getInstance()
    if not s_night_city_instance then
        s_night_city_instance = NightCityController.new()
    end

    return s_night_city_instance
end

function NightCityController:ctor()
    self.willOpenBuildId = ""
    registerScriptObserver(self, self.getSceneLayer, "msg.nightCity.getSceneLayer")
    self.m_noticeCenter = require('game.formationTrain.utils.NotifierCenter').creat('NightCity')
end

function NightCityController:initData(dict)

end

function NightCityController:isResOk()
    return DynamicResourceController2:call("checkDynamicResource", "NightCity_face") 
end

function NightCityController:isOpen()
    -- 是否开放
    local open = isFunOpenByKey("night_city")
    local mainCityLv = GlobalDataCtr.getMainCityLevel()
    local cityLimit = CCCommonUtilsForLua:getPropByIdGroup("data_config", "night_city", "k3")
    local baseOpen = open and mainCityLv >= atoi(cityLimit)
    if not baseOpen then
        return false
    end

    -- 新增：luaxml_unlock_condition_setting / night_city_unlock_condition 解锁条件
    -- 未配置或为空时视为不约束，保持原 isOpen 语义；配置存在时按散落条件判定，未通过则关闭入口。
    local UnlockConditionSettingStore = require("unlock_system.UnlockConditionSettingStore")
    local scatter = UnlockConditionSettingStore.getScatterByName("night_city_unlock_condition")
    if scatter ~= "" then
        local UnlockController = require("unlock_system.UnlockController")
        local unlocked = UnlockController.getInstance():checkWithDetail({
            feature_key = "night_city_unlock_condition",
            scatter_spec_detail = scatter,
        })
        if not unlocked then
            return false
        end
    end

    return true
end

function NightCityController:setWillOpenBuildId(buildKey)
    self.willOpenBuildId = buildKey
end

function NightCityController:getWillOpenBuildId()
    return self.willOpenBuildId
end

function NightCityController:getSceneLayer(receiver)
    self.scene = Drequire("game.NightCity.NightCityScene").new()
    receiver:setObject(self.scene, "scene")
end

function NightCityController:getScene()
    return self.scene
end

function NightCityController:gotoScene(buildKey)
    if not self:isOpen() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return
    end
    if self:isResOk() then
        self:setWillOpenBuildId(buildKey)
        SceneController:call("gotoScene", SCENE_ID_NIGHTCITY)
    else
        DynamicResourceController2:call("bringFront", "NightCity_face")
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
    end
end

function NightCityController:getNoticeCenter()
    return self.m_noticeCenter
end

function NightCityController:listen( eventName, handler, scope, isOnce )
    self.m_noticeCenter:listen( eventName, handler, scope, isOnce )
end

function NightCityController:trigger( eventName, ... )
    self.m_noticeCenter:trigger( eventName, ... )
end

function NightCityController:ignore( eventName, handler, scope )
    self.m_noticeCenter:ignore( eventName, handler, scope )
end

function NightCityController:ignoreScope( scope )
    self.m_noticeCenter:ignoreScope( scope )
end

function NightCityController:fireEventRef(data, newKey)
    -- 处理c++的调用
    local citySceneKey = {
        moveToBuild = true,
        clickBuild = true,
    }
    if citySceneKey[newKey] then
        self:getScene():fireEventRef(newKey, data)
    elseif newKey == 'buildUpgrade' then
        local tmpCnt = self:getbBuildUpgradeCnt(data)
        data:setObject(CCString:create(tmpCnt), 'tmpCnt')
    end
end

function NightCityController:getbBuildUpgradeCnt(data)
   Drequire('game.NightCity.building.NCBuildingConfig')
    local params = data:objectForKey('params')
    params = dictToLuaTable(params)
    params.buildingKey = tonumber(params.buildingKey)
    local buildingKey = params.buildingKey
    local info = NCFunBuildController:getInstance():getBuildInfoByBuildingkey(buildingKey)
    local func = nil
    if info then
        local buildType = info:getProperty('type')
        func = NCBuildUpgradeNodePath[tostring(buildType)]

        params.buildInfo = info
        for i = 1, 4 do
            local nodeName = 'm_para'..i..'Node'
            params[nodeName] = data:objectForKey(nodeName)
        end
    end

    local tmpCnt = 0 -- 生效的节点
    if func then
        tmpCnt = func(params)
    end
    return tmpCnt
end

function NightCityController:getGuideNodeByKey(key)
   if self.scene then
        local buildBtnsView = self.scene.m_funBuildBtnsView
        if buildBtnsView and buildBtnsView:isVisible() then
            return buildBtnsView:getGuideNodeByKey(key)
        end
    end
end

function NightCityController:purge()
    --任务系统注销
    require("game.NightCity.control.NCTaskController").getInstance():purge()

    unregisterScriptObserver(self, "msg.nightCity.getSceneLayer")
    self.m_noticeCenter:purge()

    s_night_city_instance = nil
end

return NightCityController