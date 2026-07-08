-- 佣兵小队悬赏任务node
local FestivalActivitiesMercenarySquadBountyGiftNode = class("FestivalActivitiesMercenarySquadBountyGiftNode", cc.Node)

function FestivalActivitiesMercenarySquadBountyGiftNode:create(size)
    local node = FestivalActivitiesMercenarySquadBountyGiftNode.new(size)
    node:initNode()
    return node
end

function FestivalActivitiesMercenarySquadBountyGiftNode:ctor(size)
    self.viewSize = size
end

function FestivalActivitiesMercenarySquadBountyGiftNode:initNode()
    self.msCtrl = require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadController").getInstance()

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
    self.msCtrl:getBountyTaskInfoById()
    self.bountyGiftData = self.msCtrl.unionTaskData
    self.msCtrl:requestData("unionTask", {})
end

function FestivalActivitiesMercenarySquadBountyGiftNode:updateNode(params)
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "FestivalActivitiesMercenarySquadBountyGiftNode:updateNode", 10)
    if tbl.unionTasks then
        for k=1, #self.bountyGiftData do
            self.bountyGiftData[k].taskValue = 0
            self.bountyGiftData[k].rewarded = {}
            for i=1, #tbl.unionTasks do
                if tbl.unionTasks[i].taskId == self.bountyGiftData[k].id then
                    self.bountyGiftData[k].taskValue = atoi(tbl.unionTasks[i].taskValue)
                end
            end

            if not table.isNilOrEmpty(tbl.myReward) then
                for j=1, #tbl.myReward do
                    if tbl.myReward[j].taskId == self.bountyGiftData[k].id then
                        if tbl.myReward[j].rewarded ~= "" then
                            local rewardedArr = string.split(tbl.myReward[j].rewarded, ";")
                            for t=1, #rewardedArr do
                                table.insert(self.bountyGiftData[k].rewarded, #self.bountyGiftData[k].rewarded+1, rewardedArr[t])
                            end
                        end
                    end
                end
            end
        end
    end

    -- dump(self.bountyGiftData, "self.bountyGiftDataself.bountyGiftData", 10)
    
    self.m_tableView:reloadData()
end

function FestivalActivitiesMercenarySquadBountyGiftNode:onEnter()
    local function callback(ref)
		self:updateNode(ref)
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MsgMercenarySquadUnionTaskCommand")
end

function FestivalActivitiesMercenarySquadBountyGiftNode:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgMercenarySquadUnionTaskCommand")
end

function FestivalActivitiesMercenarySquadBountyGiftNode:cellSizeForTable(tab, idx)
    return 560, 158
end

function FestivalActivitiesMercenarySquadBountyGiftNode:numberOfCellsInTableView(tab)
    return #self.bountyGiftData
end

function FestivalActivitiesMercenarySquadBountyGiftNode:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.bountyGiftData) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadBountyGiftCell"):create()
    end
    cell:refreshCell(self.bountyGiftData[idx + 1], idx)
    return cell
end

return FestivalActivitiesMercenarySquadBountyGiftNode