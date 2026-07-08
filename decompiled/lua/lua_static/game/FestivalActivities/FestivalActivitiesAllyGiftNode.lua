local FestivalActivitiesAllyGiftNode = class("FestivalActivitiesAllyGiftNode", cc.Layer)

function FestivalActivitiesAllyGiftNode:create(actId, subActId, size)
    local node = FestivalActivitiesAllyGiftNode.new(actId, subActId, size)
    node:initNode()
    return node
end

function FestivalActivitiesAllyGiftNode:ctor(actId, subActId, size)
    self.actId = actId
    self.subActId = subActId
    self.viewSize = size
end

function FestivalActivitiesAllyGiftNode:initNode()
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
    self:updateNode()
    
    registerNodeEventHandler(self)
end 

function FestivalActivitiesAllyGiftNode:updateNode()
    self.ctrl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()
    local data = self.ctrl:getData(self.actId)
 
    if data then
       
        local function sortByOrder(gift1, gift2)
            if gift1.processId and gift2.processId then
                local order1 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_process", gift1.processId, "order"))
                local order2 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "alliance_process", gift2.processId, "order"))
                return order1 < order2
            end
            return true
        end
        table.sort(data.allyGifts, sortByOrder)
        self.allyGiftData = {}
        if data.allianceBuff then
            table.insert(self.allyGiftData,{allianceBuff =  data.allianceBuff,actId = self.subActId})
        end
        for _, gift in ipairs(data.allyGifts or {}) do
            local processId = gift.processId
            for _, boxData in ipairs(gift.processData) do
                local rewardIndex = boxData.rewardIndex
                boxData.getRewardFunc = function() self.ctrl:reqAllyReward(self.actId, processId, rewardIndex, self.subActId) end
            end
            table.insert(self.allyGiftData,gift)
        end
         self.m_tableView:reloadData()

       -- if data.luckyReturnType == 1 then self.m_tableView:setTouchEnabled(false) end
    end
end

function FestivalActivitiesAllyGiftNode:onEnter()
    local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateNode()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesAllyGiftNode:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesAllyGiftNode:cellSizeForTable(tab, idx)
    return 560, 158
end

function FestivalActivitiesAllyGiftNode:numberOfCellsInTableView(tab)
    return #self.allyGiftData
end

function FestivalActivitiesAllyGiftNode:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.allyGiftData) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.FestivalActivities.FestivalActivitiesAllyGiftCell"):create()
    end
    cell:refreshCell(self.allyGiftData[idx + 1], idx)
    return cell
end

return FestivalActivitiesAllyGiftNode