--[[
    QuickEquipmentDetailFormationView_v2020
    一键切换 - 阵法
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentDetailFormationView_v2020 = class("QuickEquipmentDetailFormationView_v2020", cc.Layer)

function QuickEquipmentDetailFormationView_v2020:create(params)
    local view = QuickEquipmentDetailFormationView_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailFormationView_v2020_ui"):create(view, 0, params.viewSize)
    if view:initView(params) then
        return view
    end
end

function QuickEquipmentDetailFormationView_v2020:initView(params)

    QuickEquipmentController_v2020.getInstance().firstPrompt = false 

    self.saveBtn = params.saveBtn
    self:setPositionY(params.viewSize.height)

    self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function (table, idx) return self:tableCellSizeForIndex(table, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function (table, idx) return self:tableCellAtIndex(table, idx)      end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function (table)      return self:numberOfCellsInTableView(table)   end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:setBounceable(false)

    self.m_control = require("game.formationTrain.FormationTrainCtr"):getInstance()
    -- self.m_bagModel = self.m_control:getBagModel()
    -- self.m_allPages = self.m_bagModel:getFTPages()
    
    -- self.formationPage = QuickEquipmentController_v2020.getInstance():getSettingFormation()

    -- self:getOriginData()
    -- self:refreshView()
    return true
end

function QuickEquipmentDetailFormationView_v2020:refreshView()
    self.selFormation = self.formationPage
    self:updataData()
    self.m_tableView:reloadData()
end

function QuickEquipmentDetailFormationView_v2020:getOriginData()
    if not self.m_originData then
        self.m_originData = {}
        self.m_nameIndexData = {}
        local globalIdx = 1
        for index, pageData in ipairs(self.m_pageData) do
            if pageData then
                table.insert(self.m_originData, {
                    type = 0,
                    index = index,
                    name = self.m_bagModel:getPageNameByIdx(index),
                    globalIdx = globalIdx,
                    parentIdx = nil,
                    isOpen = false,
                    tableView = self.m_tableView,
                    select = self.formationPage == index,
                })
                table.insert(self.m_nameIndexData, globalIdx)

                local parentIdx = globalIdx
                globalIdx = globalIdx + 1
                local tempPage = self.m_allPages[index]
                local totalDatas = tempPage and self.m_bagModel:getPageEffects(tempPage) or {}
                for subIndex, effect in ipairs(totalDatas) do
                    if effect then
                        table.insert(self.m_originData, {type = 1, effect = effect, globalIdx = globalIdx, parentIdx = parentIdx, subIndex = subIndex, tableView = self.m_tableView})
                        globalIdx = globalIdx + 1
                    end
                end
            end
        end
    end
end

function QuickEquipmentDetailFormationView_v2020:updataData()
    -- 重置数据
    self.m_data = {}
    for index, value in ipairs(self.m_originData) do
        local noParent = value.parentIdx == nil
        if noParent or self.m_originData[value.parentIdx].isOpen then
            table.insert(self.m_data, value)
        elseif not noParent then
            -- 有父节点并且父节点关闭，则子节点关闭（前序遍历，父节点一定在子节点前面，无需考虑self.m_originData中父子元素的前后顺序问题）
            value.isOpen = false
        end
    end
end

function QuickEquipmentDetailFormationView_v2020:checkChanged()
    if self.selFormation == self.formationPage then
        return false
    end
    return true
end

function QuickEquipmentDetailFormationView_v2020:showHideIndex(globalIdx)
    self.m_originData[globalIdx].isOpen = not self.m_originData[globalIdx].isOpen
    self:updataData()
    local oldOffset = self.m_tableView:getContentOffset()
    local oldContent = self.m_tableView:getContentSize()
    self.m_tableView:reloadData()
    local newContent = self.m_tableView:getContentSize()
    local newOffset = cc.p(oldOffset.x, oldOffset.y - (newContent.height - oldContent.height))
    self.m_tableView:setContentOffset(newOffset)
end

function QuickEquipmentDetailFormationView_v2020:onUpdateGuard(selectFormation)
    if selectFormation.select then
        self.selFormation = selectFormation.index
    else
        self.selFormation = 0
    end
    
    self.saveBtn:setEnabled(self:checkChanged())
end

function QuickEquipmentDetailFormationView_v2020:reset()
    self:refreshView()
    if self:checkChanged() then
        self.saveBtn:setEnabled(true)
    end
end

function QuickEquipmentDetailFormationView_v2020:saveData()
    if self:checkChanged() then
        QuickEquipmentController_v2020.getInstance():saveFormationData(self.selFormation)
        self.saveBtn:setEnabled(false)
    end
end

function QuickEquipmentDetailFormationView_v2020:onShow()
    self.m_bagModel = self.m_control:getBagModel()
    self.m_allPages = self.m_bagModel:getFTPages()
    self.m_pageData = self.m_bagModel:getPageData()
    
    self.formationPage = QuickEquipmentController_v2020.getInstance():getSettingFormation()
    self.m_originData = nil
    self:getOriginData()
    self:refreshView()
    self.saveBtn:setEnabled(false)
end

function QuickEquipmentDetailFormationView_v2020:onEnter()
    registerScriptObserver(self, self.refreshView, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentDetailFormationView_v2020:onExit()
    unregisterScriptObserver(self, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentDetailFormationView_v2020:tableCellSizeForIndex(table, idx)
    if idx >= #self.m_data then
        return 0, 0
    end

    local cellData = self.m_data[idx+1]
    if not cellData then
        return 0, 0
    end

    -- 阵法名
    if cellData.type == 0 then
        return 640, 75
    end

    -- 阵法属性
    if cellData.type == 1 then
        return 640, 50
    end

    return 640, 75
end

function QuickEquipmentDetailFormationView_v2020:tableCellAtIndex(table, idx)
    if idx >= #self.m_data then
        return nil
    end

    local cell = table:dequeueCell()
    local info = self.m_data[idx+1]
    if idx < #self.m_data then
        if cell then
            cell:setData(info)
        else
            cell = Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailFormationCell_v2020"):create(info, self)
        end
    end
    return cell
end

function QuickEquipmentDetailFormationView_v2020:numberOfCellsInTableView(table)
    return #self.m_data
end


return QuickEquipmentDetailFormationView_v2020