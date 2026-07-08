--[[
    AlliancePropertyView
    联盟属性总览
]]

local AlliancePropertyController = require("game.alliance.AlliancePropertyController")

local AlliancePropertyView = class("AlliancePropertyView", PopupBaseView)

local ShowType = {
    ALL = 0,
    BUILD = 1,
}

function AlliancePropertyView:create()
    local view = AlliancePropertyView.new()
    Drequire("game.alliance.AlliancePropertyView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
    return false
end

function AlliancePropertyView:initView()
    self:setTitleName(getLang("52052002")) -- 52052002=联盟军事属性
    local power_military = CCCommonUtilsForLua:getGroupByKey("power_military")
    self.m_allDataTable = {}
    self.m_dataMap = {}
    for key, value in pairs(power_military) do
        local lordDetails_id = value["lordDetails_id"]
        if not self.m_dataMap[lordDetails_id] or not self.m_dataMap[lordDetails_id].data then
            self.m_dataMap[lordDetails_id] = {data = {}, lordDetails_id = tonumber(lordDetails_id), effort_name=value["effort_name"]}
        end
        table.insert(self.m_dataMap[lordDetails_id].data, value)
    end

    self:initAllPropTableView()
    self:initBuildPropTableView()
    self.ui.m_allBtn:setEnabled(false)
    self.ui.m_buildBtn:setEnabled(true)
    self.m_selType = ShowType.ALL
    self.ui.m_allList:setVisible(self.m_selType == ShowType.ALL)
    self.ui.m_buildList:setVisible(self.m_selType == ShowType.BUILD)
    return true
end

function AlliancePropertyView:initAllPropTableView()
    local delegate = {
        -- tableCellTouched      = function(tab, cell) self:tableCellTouched(tab, cell) end,
        cellSizeForTable         = function(table, idx, is_open) return self:cellSizeForTable(table, idx, is_open) end,
        numberOfCellsInTableView = function(table) return self:numberOfCellsInTableView(table) end,
        createCellAtIndex        = function(idx, cell_data, parent) return Drequire("game.alliance.AlliancePropertyCell"):create(idx, cell_data, parent) end,
    }
    local size = self.ui.m_allList:getContentSize()
    self.m_allPropTableView = Drequire("game.utility.TableViewWithSubitem"):create(size, delegate)
    self.ui.m_allList:addChild(self.m_allPropTableView)
end

function AlliancePropertyView:initBuildPropTableView()
    local delegate = {
        -- tableCellTouched      = function(tab, cell) self:tableCellTouched(tab, cell) end,
        cellSizeForTable         = function(table, idx, is_open) return self:cellSizeForTableForBuild(table, idx, is_open) end,
        numberOfCellsInTableView = function(table) return self:numberOfCellsInTableViewForBuild(table) end,
        createCellAtIndex        = function(idx, cell_data, parent) return Drequire("game.alliance.AlliancePropertyBuildCell"):create(idx, cell_data, parent) end,
    }
    local size = self.ui.m_buildList:getContentSize()
    self.m_buildPropTableView = Drequire("game.utility.TableViewWithSubitem"):create(size, delegate)
    self.ui.m_buildList:addChild(self.m_buildPropTableView)
end

function AlliancePropertyView:onEnter()
    self:updateMilitaryInfo()
    registerScriptObserver(self, self.updateView, "AlliancePropertyView:updateView")
end

function AlliancePropertyView:onExit()
    unregisterScriptObserver(self, "AlliancePropertyView:updateView")
end

function AlliancePropertyView:updateView(paramDict)
    local params = dictToLuaTable(paramDict)
    AlliancePropertyController.getInstance():setOriginData(params)
    if self.m_selType == ShowType.ALL then
        self:updateAllPropTableView()
    else
        self:updateBuildPropTableView()
    end
end

function AlliancePropertyView:updateMilitaryInfo()
    AlliancePropertyController.getInstance():getPropertyInfo()
end

function AlliancePropertyView:updateAllPropTableView()
    self.m_allDataTable = AlliancePropertyController.getInstance():generateDataByProp()
    self.m_allPropTableView:reloadData(self.m_allDataTable)
    self.ui.m_allList:setVisible(self.m_selType == ShowType.ALL)
    self.ui.m_buildList:setVisible(self.m_selType == ShowType.BUILD)
end

function AlliancePropertyView:updateBuildPropTableView()
    self.m_buildDataTable = AlliancePropertyController.getInstance():generateDataByBuild()
    self.m_buildPropTableView:reloadData(self.m_buildDataTable)
    self.ui.m_allList:setVisible(self.m_selType == ShowType.ALL)
    self.ui.m_buildList:setVisible(self.m_selType == ShowType.BUILD)
end

function AlliancePropertyView:onClickAllBtn()
    self.ui.m_allBtn:setEnabled(false)
    self.ui.m_buildBtn:setEnabled(true)
    self.m_selType = ShowType.ALL
    self:updateAllPropTableView()
end

function AlliancePropertyView:onClickBuildBtn()
    self.ui.m_allBtn:setEnabled(true)
    self.ui.m_buildBtn:setEnabled(false)
    self.m_selType = ShowType.BUILD
    self:updateBuildPropTableView()
end

function AlliancePropertyView:cellSizeForTable(table, idx, openState)
    local real_idx = idx + 1
    if (real_idx > #self.m_allDataTable) then
        return 0, 0
    end
    if openState == 1 then
        local count = #(self.m_allDataTable[real_idx].data or {})
        return 640, 85 + count * 50 + 45
    else
        return 640, 85
    end
end

function AlliancePropertyView:numberOfCellsInTableView(table)
    return #self.m_allDataTable
end

function AlliancePropertyView:cellSizeForTableForBuild(table, idx, openState)
    local real_idx = idx + 1
    if (real_idx > #self.m_buildDataTable) then
        return 0, 0
    end
    if openState == 1 then
        local count = #(self.m_buildDataTable[real_idx].data or {})
        return 640, 85 + count * 50 + 45
    else
        return 640, 85
    end
end

function AlliancePropertyView:numberOfCellsInTableViewForBuild(table)
    return #self.m_buildDataTable
end

return AlliancePropertyView
