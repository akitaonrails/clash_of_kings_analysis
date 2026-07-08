--[[
    FunBuildBtnsViewManager
]]

local _instance = nil
local FunBuildBtnsViewManager = class("FunBuildBtnsViewManager")

function FunBuildBtnsViewManager.getInstance()
    if not _instance then
        _instance = FunBuildBtnsViewManager.new()
    end
    return _instance
end

function FunBuildBtnsViewManager:purge()
	if _instance then
		_instance = nil 
	end
end

function FunBuildBtnsViewManager:loadConfig()
    self.m_configMap = {}   -- <buildType, <btnKey, config>>
    --[[
        buildType   建筑类型
        btnKey      按钮名
        show        是否显示    0 = 不显示， 1 = 显示
        limitType   限制类型    1 = 建筑等级，2 = 创角时间（单位是小时）
        limitValue  限制数值
    ]]
    if isFunOpenByKey("FunBuildBtnsView_lua_FunOpen") then
        local configs = CCCommonUtilsForLua:getGroupByKey("FunBuildBtnsView_lua")
        for key, value in pairs(configs) do
            value.buildType = atoi(value.buildType)
            if not self.m_configMap[value.buildType] then
                self.m_configMap[value.buildType] = {}
            end

            value.limitType = atoi(value.limitType)
            value.limitValue = atoi(value.limitValue)
            value.show = value.show ~= "0"
            self.m_configMap[value.buildType][value.btnKey] = value
        end
    end
end

function FunBuildBtnsViewManager:getBuildLimit(buildType)
    if self.m_configMap and self.m_configMap[buildType] then
        return self.m_configMap[buildType]
    end
end

function FunBuildBtnsViewManager:getButtonLimit(buildType, btnKey)
    local buildLimit = self:getBuildLimit(buildType)
    if buildLimit and buildLimit[btnKey] then
        return buildLimit[btnKey]
    end
end

function FunBuildBtnsViewManager:fireFunBuildEvent(dict, newKey)
    local view = self:getFunBuildBtnsView()
    if newKey == "createFunBuildBtnsView" then
        dict:setObject(view, "FunBuildBtnsView")
    elseif newKey == "onShow" then
        local params = dictToLuaTable(dict)
        local isSpecial = params.isSpecial or false
        view:onShow(isSpecial, params.buildId, params.questType)
    elseif newKey == "onHide" then
        view:onHide()
    elseif newKey == "onHideShadow" then
        view:onHideShadow()
    elseif newKey == "getGuideNode" then
        local params = dictToLuaTable(dict)
        local node = view:getGuideNode(params.guideKey)
        if node then
            dict:setObject(node, "guideNode")
        end
    elseif newKey == "setPosition" then
        local params = dictToLuaTable(dict)
        view:setPosition(ccp(params.positionX, params.positionY))
    end
end

function FunBuildBtnsViewManager:getFunBuildBtnsView()
    if not self.m_funBuildBtnsView then
        self.m_funBuildBtnsView = Drequire("game.buildingBtns_v2021.FunBuildBtnsView_lua"):create()
    end

    return self.m_funBuildBtnsView
end

function FunBuildBtnsViewManager:clearFunBuildBtnsView()
    self.m_funBuildBtnsView = nil
end

return FunBuildBtnsViewManager
