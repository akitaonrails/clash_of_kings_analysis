-- 佣兵小组组队node
local FestivalActivitiesMercenarySquadTeamNode = class("FestivalActivitiesMercenarySquadTeamNode", cc.Node)

function FestivalActivitiesMercenarySquadTeamNode:create(size)
    local node = FestivalActivitiesMercenarySquadTeamNode.new(size)
    node:initNode()
    return node
end

function FestivalActivitiesMercenarySquadTeamNode:ctor(size)
    self.viewSize = size
end

function FestivalActivitiesMercenarySquadTeamNode:initNode()  
    self.msCtrl = require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadController").getInstance()

    self.m_tableView = CCTableView:create(cc.size(self.viewSize.width, self.viewSize.height - 40))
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

    self:updateNode()
end

function FestivalActivitiesMercenarySquadTeamNode:updateNode()
    self.m_data = {}
    if not table.isNilOrEmpty(self.msCtrl.myTeamInfo) then
        for i=1, self.msCtrl.getTeamMemMaxNum() do
            local oneData = {cellType=2}
            if i <= #self.msCtrl.myTeamInfo then
                local tempData = clone(self.msCtrl.myTeamInfo[i])
                tempData.cellType = 2 -- 主界面小队成员
                table.insert(self.m_data, #self.m_data+1, tempData)
            else
                table.insert(self.m_data, #self.m_data+1, oneData)
            end
        end
        local params = {str=getLang("42804507"), fontSize=20, pos=ccp(self.viewSize.width / 2, self.viewSize.height-20)}
        self:showTip(params)
        self.m_tableView:reloadData()
    elseif not table.isNilOrEmpty(self.msCtrl.myInvitedTeamInfo) then
        self.m_data = self.msCtrl.myInvitedTeamInfo -- 自己被邀请的队伍列表
        local params = {str=getLang("42804522"), fontSize=20, pos=ccp(self.viewSize.width / 2, self.viewSize.height-20)}
        self:showTip(params)
        self.m_tableView:reloadData()
    else
        local params = {str=getLang("42804530"), fontSize=22, pos=ccp(self.viewSize.width / 2, self.viewSize.height / 2)}
        self:showTip(params)
    end
end

function FestivalActivitiesMercenarySquadTeamNode:showTip(params)
    local tipTitle = cc.Label:createWithSystemFont(params.str, "Helvetica", params.fontSize, cc.size(0.0,0))
    tipTitle:setColor(cc.c3b(255, 220, 160))
    tipTitle:setPosition(params.pos)
    tipTitle:setAnchorPoint(cc.p(0.5, 0.5))
    tipTitle:setDimensions(250, 0)
    tipTitle:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    tipTitle:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    self:addChild(tipTitle)
end

function FestivalActivitiesMercenarySquadTeamNode:onEnter()
    
end

function FestivalActivitiesMercenarySquadTeamNode:onExit()
    
end

function FestivalActivitiesMercenarySquadTeamNode:cellSizeForTable(tab, idx)
    return 560, 120
end

function FestivalActivitiesMercenarySquadTeamNode:numberOfCellsInTableView(tab)
    return #self.m_data
end

function FestivalActivitiesMercenarySquadTeamNode:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.m_data) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTeamCell"):create()
    end
    cell:refreshCell(self.m_data[idx + 1], idx)
    return cell
end

return FestivalActivitiesMercenarySquadTeamNode