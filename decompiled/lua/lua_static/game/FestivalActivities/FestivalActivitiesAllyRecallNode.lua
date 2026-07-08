local FestivalActivitiesAllyRecallNode = class("FestivalActivitiesAllyRecallNode", cc.Node)

function FestivalActivitiesAllyRecallNode:create(activityId, size)
    local node = FestivalActivitiesAllyRecallNode.new(activityId, size)
    node:initNode()
    return node
end

function FestivalActivitiesAllyRecallNode:ctor(activityId, size)
    self.activityId = activityId
    self.viewSize = size
end

function FestivalActivitiesAllyRecallNode:initNode()    
    self.m_tableView = CCTableView:create(self.viewSize)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)

    self:setAnchorPoint(ccp(0, 0))
    self:setContentSize(self.viewSize)
    self:addChild(self.m_tableView)
    
    registerNodeEventHandler(self)

    self.ctrl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()
    local data = self.ctrl:getData(self.activityId)
    if data and data.returnAlly then
        self.allyData = data.returnAlly
        local function sort(a, b)
            if a.canSend < b.canSend then
                return true
            else
                return false
            end
        end
        table.sort(self.allyData, sort)
        self.m_tableView:reloadData()
        if #data.returnAlly == 0 then self:showEmptyTip() end
    else
        self:showEmptyTip()
    end
end

function FestivalActivitiesAllyRecallNode:showEmptyTip()
    local tipTitle = cc.Label:createWithSystemFont(getLang("4250178"), "Helvetica", 22, cc.size(0.0,0))
    tipTitle:setColor(cc.c3b(255, 220, 160))
    tipTitle:setPosition(ccp(self.viewSize.width / 2, self.viewSize.height / 2))
    tipTitle:setAnchorPoint(cc.p(0.5, 0.5))
    tipTitle:setDimensions(250, 0)
    tipTitle:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    tipTitle:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    self:addChild(tipTitle)
end

function FestivalActivitiesAllyRecallNode:onEnter()

end

function FestivalActivitiesAllyRecallNode:onExit()

end

function FestivalActivitiesAllyRecallNode:cellSizeForTable(tab, idx)
    return 560, 120
end

function FestivalActivitiesAllyRecallNode:numberOfCellsInTableView(tab)
    return #self.allyData
end

function FestivalActivitiesAllyRecallNode:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.allyData) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.FestivalActivities.FestivalActivitiesAllyRecallCell"):create(self.activityId)
    end
    cell:refreshCell(self.allyData[idx + 1], idx)
    return cell
end

return FestivalActivitiesAllyRecallNode