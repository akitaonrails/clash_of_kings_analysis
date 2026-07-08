local Utils = Drequire('game.formationTrain.utils.Utils')

local BlindBoxListView =class("BlindBoxListView", function()
        return PopupBaseView:create()
    end
)

function BlindBoxListView:ctor()
    self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
end

function BlindBoxListView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_list")
    local view = BlindBoxListView.new()

	local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.BlindBox.BlindBoxListView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode")

   -- Drequire("game.activity.BlindBox.BlindBoxListView_ui"):create(view, 1)
    if view:initNode() then
        return view
    end
end

function BlindBoxListView:initNode()  
	GlobalDataCtr.setGoldButtonByBullionPaymement(false)
    return true
end

function BlindBoxListView:onCleanup()
	GlobalDataCtr.setGoldButtonByBullionPaymement(true)
end 
function BlindBoxListView:updateTime(dt)
	if not self.ctrl.endTime then return end
	 local leftTime = self.ctrl.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("41576279", CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
end

function BlindBoxListView:refreshView()
	if not self.m_infoBack then
		return
	end
	self.m_infoBack = false
	self.m_listData = {}
	for i,v in pairs(self.ctrl.m_listData) do
		table.insert(self.m_listData, v)
	end
	table.sort(self.m_listData, function(a ,b)
        return a.index < b.index
    end)
	if not self.m_tableView then
		self.m_tableView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})
	end
    self.m_tableView:reloadData()
end

function BlindBoxListView:getInfoBack()
	local hasReward = false
	if self.ctrl.m_rewardList then
		hasReward = true
		for i,v in ipairs(self.ctrl.m_rewardList) do
			if not GlobalData:call("getCachedRewardData", tostring(v)) then
				hasReward = false
			end
		end
	end
	self.m_infoBack = true
	if hasReward then
		self:refreshView()
	end
end

function BlindBoxListView:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx > #self.m_listData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.activity.BlindBox.BlindBoxListViewCell'):create()
	end
	cell:refreshCell(self.m_listData[dataIdx], idx);
	return cell
end

function BlindBoxListView:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_listData / 2)
end

function BlindBoxListView:numberOfGridsInCell(tab)
	return 2
end

function BlindBoxListView:gridSizeForTable(tab, idx)
	return 325, 480
end

function BlindBoxListView:onEnter()
	self.ui.m_titleTxt:setString(getLang("9461735"))
	registerScriptObserver(self, self.getInfoBack, "BlindBox_refresh_new")
	registerScriptObserver(self, self.refreshView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
	self.m_listData = {}
	if self.m_tableView then
		self.m_tableView:reloadData()
	end
	self.ctrl:reqDataNew()

	--活动倒计时
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:updateTime(dt)
			end, 1, false))
	self:updateTime(0)
end

function BlindBoxListView:onExit()
    unregisterScriptObserver(self, "BlindBox_refresh_new")
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
end

function BlindBoxListView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("9461739"))
    PopupViewController:addPopupView(view)
end

return BlindBoxListView
