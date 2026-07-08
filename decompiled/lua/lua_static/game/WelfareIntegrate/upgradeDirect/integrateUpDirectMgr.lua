local integrateUpDirectMgr = class("integrateUpDirectMgr")

local UpDirectNode = 
{
    ["0"] = "game.WelfareIntegrate.upgradeDirect.integrateBuildDescNode",
    ["1"] = "game.WelfareIntegrate.upgradeDirect.integrateScienceDescNode",
    ["2"] = "game.WelfareIntegrate.upgradeDirect.integrateCiviDescNode",
    ["3"] = "game.WelfareIntegrate.upgradeDirect.integrateTowerDescNode",
}

local _instance = nil
function integrateUpDirectMgr.getInstance()
    if not _instance then 
        _instance = integrateUpDirectMgr.new() 
    end
    return _instance
end

function integrateUpDirectMgr:ctor()
    self.activityArray = {}
    self.canUp = false
    self.actType = 0
    self.actId = 0
    self.itemId = 0
    self.itemNum = 0
    self.minRegTime = -1
    self.maxRegTime = -1
    self.minOpenServerTime = -1
    self.maxOpenServerTime = -1
    self.minMainBuildLevel = -1
    self.maxMainBuildLevel = -1
    self.iconShowLvBottom = 0
    self.iconShowLvTop = 0
    self.complete = false
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateUpDirectMgr:checkOpen()
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("direct_upgrade") then return false end
    if self.actId == 0 then return false end

    if not self.configData then self:lazyInitConfig() end
    if not self.configData[tostring(self.actType)] then return false end
    
    if not self:canShowIcon() then
        self:tryDestroyIcon()
        return false
    end
    
    local actObj = ActivityController:call("getActObj",  self.actId) 
    if actObj then
        local now = getWorldTime()
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        if startTime < now and now < endTime then
            self:tryCreateIcon()
        end

        return true
    else
        return false
    end
end

function integrateUpDirectMgr:getIconConfig()
    return {iconName = "game.WelfareIntegrate.upgradeDirect.integrateUpDirectIcon", iconType = 6, order = 2}
end

function integrateUpDirectMgr:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function integrateUpDirectMgr:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function integrateUpDirectMgr:lazyInitConfig()
    self.configData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("activity_shoot_up")
    for id, data in pairs(xmlData) do
        self.configData[data.type] = data
    end
end

function integrateUpDirectMgr:getConfigData(_type)
    local actType = _type and _type or self.actType
    return self.configData[tostring(actType)]
end

function integrateUpDirectMgr:getDesNodeFile()
    return UpDirectNode[tostring(self.actType)] or UpDirectNode["0"]
end

function integrateUpDirectMgr:getDesConfig()
    local configData = self:getConfigData()
    if configData.des_group and configData.des_group ~= "" then
        return CCCommonUtilsForLua:getGroupByKey(configData.des_group)
    end
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateUpDirectMgr:getTipsCount()
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateUpDirectMgr:createView(viewSize)
    return Drequire("game.WelfareIntegrate.upgradeDirect.integrateUpDirectView").new(viewSize)
end

-- 必须实现的函数
function integrateUpDirectMgr:getObjName()
    return getLang("52237507")
end

-- 必须实现的函数
function integrateUpDirectMgr:getObjIcon()
    local configData = self:getConfigData()
    local pic = string.format("%s.png", configData.icon)
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return tpic
end

function integrateUpDirectMgr:getViewKey()
    return "upgradeDirect"
end

function integrateUpDirectMgr:requestData()
    if CCCommonUtilsForLua:isFunOpenByKey("direct_upgrade") == false then 
        return 
    end

    if not isCrossServerNow() then
        utils.requestServer("directUpgrade.data", nil, nil, 
        function (tbl, params)
            -- dump(tbl, "integrateUpDirectMgr:requestData")
            self:parseData(tbl)
        end)
    end
end

function integrateUpDirectMgr:upgradeDirect()
    if not isCrossServerNow() then
        -- local function failCallback() GameController:call("removeWaitInterface") end
        utils.requestServer("directUpgrade.go", { {"activityId", CCString:create(self.actId)} }, nil, 
        function()
            -- GameController:call("ResetGame")
        end,
        false)
    end
end

function integrateUpDirectMgr:parseData(data)
    -- local regTime = PlayerInfoController:getRegTime() / 1000
    -- local secondsPerDay = 86400

    --test
    -- data.activityId = "57656"
    -- data.type = "0"
    -- data.maxMainBuildLevel = 36

    self.activityArray = data.activityArray or {}
    
    if #self.activityArray > 0 then 
        local assign1st = true
        for index, actData in ipairs(self.activityArray) do
            if atoi(actData.complete) == 0 then
                assign1st = false
                self:changeUpdirectAct(index)
                break
            end
        end

        if assign1st then self:changeUpdirectAct(1) end
    end
    -- if data.minRegTime then
    --     self.minRegTime = regTime + atoi(data.minRegTime) * secondsPerDay
    -- end

    -- if data.maxRegTime then
    --     self.maxRegTime = regTime + atoi(data.maxRegTime) * secondsPerDay
    -- end

    -- local serverOpenTime = GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    -- if data.minOpenServerTime then
    --     self.minOpenServerTime = serverOpenTime + atoi(data.minOpenServerTime) * secondsPerDay
    -- end

    -- if data.maxOpenServerTime then
    --     self.maxOpenServerTime = serverOpenTime + atoi(data.maxOpenServerTime) * secondsPerDay
    -- end

    -- if data.minMainBuildLevel then
    --     self.minMainBuildLevel = atoi(data.minMainBuildLevel)
    -- end

    -- if data.maxMainBuildLevel then
    --     self.maxMainBuildLevel = atoi(data.maxMainBuildLevel)
    -- end
    self:checkOpen()
end

function integrateUpDirectMgr:changeUpdirectAct(index)
    local data = self.activityArray[index]

    if data.activityId then
        self.actId = data.activityId
        
        local lvBottom = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", self.actId, "para1")
        local lvTop = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", self.actId, "para2")
        self.iconShowLvBottom = atoi(lvBottom)
        self.iconShowLvTop = atoi(lvTop)
    end

    if data.type then
        self.actType = data.type
    end

    if data.itemId then
        self.itemId = atoi(data.itemId)
    end

    if data.itemNum then
        self.itemNum = atoi(data.itemNum)
    end

    if data.canUp then
        self.canUp = (atoi(data.canUp) == 1)
    end

    if data.complete then
        self.complete = (atoi(data.complete) == 1)
    end
end

function integrateUpDirectMgr:isMultiSelect()
    return #self.activityArray > 1
end

function integrateUpDirectMgr:canShowIcon()
    local needLevelCtrl = UIComponentLuaLayerController.checkNeedLevelCtr("game.WelfareIntegrate.upgradeDirect.integrateUpDirectIcon") 
    if needLevelCtrl == true then 
        return true
    end
    if self.iconShowLvBottom > 0 and self.iconShowLvTop > 0 then
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if mainCityLv < self.iconShowLvBottom or mainCityLv > self.iconShowLvTop then
            return false
        end

        return true
    end

    return true
end

function integrateUpDirectMgr:showPopView()
    local params = {}
    params.firstViewKey = "upgradeDirect"
    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
    PopupViewController:addPopupInView(view)
end

function integrateUpDirectMgr:purge()
    _instance = nil
end

return integrateUpDirectMgr

