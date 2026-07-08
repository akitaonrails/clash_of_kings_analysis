local FestivalActivitiesAllyFriendNode = class("FestivalActivitiesAllyFriendNode", cc.Node)

function FestivalActivitiesAllyFriendNode:create(actId, activityId, size)
    local node = FestivalActivitiesAllyFriendNode.new(actId, activityId, size)
    node:initNode()
    return node
end

function FestivalActivitiesAllyFriendNode:ctor(actId, activityId, size)
    self.actId = actId
    self.activityId = activityId
    self.viewSize = size
end

function FestivalActivitiesAllyFriendNode:initNode()    
    self.m_tableView = CCTableView:create(self.viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()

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
    self.ctrl:reqFriendData(self.activityId)
end

function FestivalActivitiesAllyFriendNode:updateNode(params)
    local data = dictToLuaTable(params)
    if data and data.friend then
        self.friendData = data.friend
        local function sort(a, b)
            if a.hasReturn < b.hasReturn then
                return true
            else
                if a.offLineTime < b.offLineTime then
                    return true
                else
                    return false
                end
            end
        end
        table.sort(self.friendData, sort)
        self.m_tableView:reloadData()
        if #self.friendData == 0 then self:showEmptyTip() end
    else
        self:showEmptyTip()
    end
end

function FestivalActivitiesAllyFriendNode:showEmptyTip()
    local tipTitle = cc.Label:createWithSystemFont(getLang("4250179"), "Helvetica", 22, cc.size(0.0,0))
    tipTitle:setColor(cc.c3b(255, 220, 160))
    tipTitle:setPosition(ccp(self.viewSize.width / 2, self.viewSize.height / 2))
    tipTitle:setAnchorPoint(cc.p(0.5, 0.5))
    tipTitle:setDimensions(250, 0)
    tipTitle:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    tipTitle:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    self:addChild(tipTitle)
end

function FestivalActivitiesAllyFriendNode:onEnter()
    registerScriptObserver(self, self.updateNode, "FestivalActivitiesAllyFriendNode:updateNode")
end

function FestivalActivitiesAllyFriendNode:onExit()
    unregisterScriptObserver(self, "FestivalActivitiesAllyFriendNode:updateNode")
end

function FestivalActivitiesAllyFriendNode:cellSizeForTable(tab, idx)
    return 560, 120
end

function FestivalActivitiesAllyFriendNode:numberOfCellsInTableView(tab)
    return #self.friendData
end

function FestivalActivitiesAllyFriendNode:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.friendData) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.FestivalActivities.FestivalActivitiesAllyFriendCell"):create(self.actId, self.activityId)
    end
    cell:refreshCell(self.friendData[idx + 1], idx)
    return cell
end

return FestivalActivitiesAllyFriendNode