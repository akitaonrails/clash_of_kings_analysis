--[[
    QuickEquipmentDetailQijiView_v2020
    一键换装 - 奇迹
]]

local FUN_BUILD_QIJI = 422000055 -- 奇迹建筑

local bgColorH = {108, 190, 285, 24, 52}
local bgColorS = {0.7, 0.7, 1.0, 1.0, 1.0}
local bgColorB = {1.0, 1.0, 1.0, 1.0, 1.0}

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentDetailQijiView_v2020 = class("QuickEquipmentDetailQijiView_v2020", cc.Layer)

QuickEquipmentDetailQijiView_v2020.m_page = 2 --int

function QuickEquipmentDetailQijiView_v2020:create(params)
    local view = QuickEquipmentDetailQijiView_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailQijiView_v2020_ui"):create(view, 0, params.viewSize)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function QuickEquipmentDetailQijiView_v2020:initView(params)
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)

    self.saveBtn = params.saveBtn
    self:setPositionY(params.viewSize.height)

    return true
end

function QuickEquipmentDetailQijiView_v2020:onEnter()
    registerScriptObserver(self, self.refreshView, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentDetailQijiView_v2020:onExit()
    unregisterScriptObserver(self, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentDetailQijiView_v2020:onShow()
    self:initData()
    self:refreshView()
    self.saveBtn:setEnabled(false)
end

function QuickEquipmentDetailQijiView_v2020:checkChanged()
    if self.m_selectWunder and self.m_settingWunder > 0 then
        return not (self.m_selectWunder.isSelect and tonumber(self.m_selectWunder.order) == self.m_settingWunder)
    elseif self.m_settingWunder == 0 then
        return self.m_selectWunder and self.m_selectWunder.isSelect
    end
    return true
end

function QuickEquipmentDetailQijiView_v2020:refreshView()
    self.m_settingWunder = QuickEquipmentController_v2020.getInstance():getSettingWunder()
    self.m_selectWunder = nil
    for _, v in ipairs(self.m_wonderArr) do
        v.isSelect = self.m_settingWunder == tonumber(v.order)
        if v.isSelect then
            self.m_selectWunder = v
        end
    end
    self.ui:setTableViewDataSource("m_tableView", self.m_wonderArr)
end

function QuickEquipmentDetailQijiView_v2020:reset()
    self:refreshView()
    if self:checkChanged() then
        self.saveBtn:setEnabled(true)
    end
end

function QuickEquipmentDetailQijiView_v2020:saveData()
    if self:checkChanged() then
        QuickEquipmentController_v2020.getInstance():saveWunderData(tonumber(self.m_selectWunder.order))
        self.saveBtn:setEnabled(false)
    end
end

function QuickEquipmentDetailQijiView_v2020:initData()
    local buildDict = CCCommonUtilsForLua:getGroupByKey("miracle_buff");
    local buildInfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_QIJI)
    local buildlevel = 0 -- 等级
    local starNum = 0 --  荣耀
    local buildIcon = ""
    if buildInfo then
        buildlevel = buildInfo:getProperty("level")
        starNum = buildInfo:getProperty("starNum")
        buildIcon = buildInfo:getProperty("pic")

        if(GlobalData:call("shared"):getProperty("contryResType")==0) then
            buildIcon = buildIcon..".png";
        else
            buildIcon = buildIcon.."_"..CC_ITOA(GlobalData:call("shared"):getProperty("contryResType"))..".png";
        end
    end

    self.m_wonderArr = {}
    for k,v in pairs(buildDict) do
        if v.type and v.type == "1" then -- type: 1 免费开启
            v.isOpen = (tonumber(v.level) <= buildlevel + starNum)
            -- v.isSelect = self.m_selectWunder == tonumber(v.order)
            v.buildlevel = buildlevel
            v.buildIcon = buildIcon
            v.parentView = self
            table.insert(self.m_wonderArr,v)
        end
    end

    table.sort(self.m_wonderArr, function(a, b)
        return a.order < b.order
    end)

    self.ui:setTableViewDataSource("m_tableView", self.m_wonderArr)
end

function QuickEquipmentDetailQijiView_v2020:onUpdateSelect(selectWunder)
    if selectWunder.isSelect then
        self.m_selectWunder = selectWunder
    else
        self.m_selectWunder = nil
    end
    
    self.saveBtn:setEnabled(self:checkChanged())
end

function QuickEquipmentDetailQijiView_v2020:onUpdateUI(pos, state)
    for k,v in ipairs(self.m_wonderArr) do
        if v.order == pos then
            v.isSelect = state
        else
            v.isSelect = false
        end

        v.cell:onUpdateUI()
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if state then
        playerInfo:setProperty("nMiracleBuffLevel", pos)
    else
        playerInfo:setProperty("nMiracleBuffLevel", 0)
    end

    FangJianBeiEffectMgr.getInstance():updateEffect()
end

return QuickEquipmentDetailQijiView_v2020