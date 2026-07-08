local DailyActivityView = class("DailyActivityView", 
	function() 
		return PopupBaseView:create() 
	end
)
DailyActivityView.__index = DailyActivityView

local DailyActivityCell = class("DailyActivityCell",
	function()
		return cc.Layer:create()
	end
)
DailyActivityCell.__index = DailyActivityCell

local dailyActivityManager = require("game.dailyActivity.DailyActivityManager")
local guideNode = nil

function DailyActivityView:create()
	-- body
	local view = DailyActivityView.new()
    Drequire("game.dailyActivity.ActivityEverydayView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function DailyActivityView:initView()
	if self:init(true, 0) then
		local addHeight = 0
		local winSize = cc.Director:sharedDirector():getIFWinSize()
		local oldSize = self.ui.m_listNode:getContentSize()

		if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
			addHeight = 60
		end
		self.ui.m_listNode:setContentSize(cc.size(oldSize.width, oldSize.height + addHeight))
		self.ui.m_listNode:setPositionY(self.ui.m_listNode:getPositionY() + addHeight)
		-- CCCommonUtilsForLua:call("makeBatchBG", self.ui.m_listNode, oldSize, ccp(0,0), 1)

		self:setIsHDPanel(true)

		-- self.m_data = dailyActivityManager.getActivityData()

		self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.ui.m_listNode:addChild(self.m_tableView)
		
		self:initRollListView()
		-- self.m_tableView:reloadData()
		
		local function onRefresh ()
			self:refreshList()
		end
		local handler = self:registerHandler(onRefresh)
		CCSafeNotificationCenter:registerScriptObserver(self, handler, 'DailyActivityView.refreshList')

		return true
	end
	return false
end

function DailyActivityView:initRollListView(  )
	if self.ui.m_adNode == nil then
		return 
	end
	local adView = require("game.activityCenter.ActivityListAdView"):create()
	self.ui.m_adNode:addChild(adView)
	local scale = 1
	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
		scale = 2.4
		adView:setScale(1/scale)
		adView:setPosition(320, 0 - 852/2)
	else
		adView:setPosition(0, 0 - 852)
	end
	-- addTestLayerColor(adView)
end

function DailyActivityView:onEnter()
	self:setTitleName(getLang("175000"))
	--self.m_tableView:reloadData()

	Drequire('game.newbieTask.NewbieTaskController')
	-- if not NewbieTaskController.getInstance().hasReceivedData then
		NewbieTaskController.getInstance():requestData()
	-- end

	self:refreshList()
end

function DailyActivityView:refreshList ()
	-- 刷新列表
	if self.m_tableView then
		self.m_data = dailyActivityManager.getActivityData()
		self.m_tableView:reloadData()
	end
end

function DailyActivityView:onExit()
	-- body
end

function DailyActivityView:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end
	return 640, 168
end

function DailyActivityView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end

	local cell = table:dequeueCell()
	if cell then
		local node = cell:getChildByTag(666)
		node:setData(self.m_data[idx + 1])
	else
		cell = cc.TableViewCell:create()
		local node = DailyActivityCell:create(self.m_data[idx + 1], self)
		node:setTag(666)
		cell:addChild(node)
	end
	
	return cell
end

function DailyActivityView:numberOfCellsInTableView(table)
	--MyPrint("numberOfCellsInTableView", #self.m_data)
	return #self.m_data
end

function DailyActivityView:getGuideNode( key )
	Dprint('DailyActivityView:getGuideNode', key)
	if key == 'LUA_newbee_reward' then
		return guideNode
	end
	return nil
end

----------------DailyActivityCell----------------
function DailyActivityCell:create(data, mainView)
	-- body
	local view = DailyActivityCell.new()
    Drequire("game.dailyActivity.ActivityEverydayViewCell_ui"):create(view, 1)
	if view:initView(data, mainView) then
		return view
	end
end

function DailyActivityCell:initView(data, mainView)
	self.mainView = mainView
	self:setData(data)

	return true
end

function DailyActivityCell:setData(data)
	dump(data, 'DailyActivityCell:setData')
	self.m_data = data
	self.ui.m_EnterButton:setScale(1)
	if (CCLoadSprite:call("loadDynamicResourceByName", "manual")) then
		local icon = self.m_data.pic .. ".png"
		local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(icon)
		MyPrint("loadDynamicResourceByName manual", sf)
		if sf then
			self.ui.m_picSprite:setSpriteFrame(sf)
			self.ui.m_picSprite:setScale(1.0)
		end
	end
	self.ui.m_nameLabel:setString(getLang(self.m_data.name))

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_EnterButton, getLang(self.m_data.tips))

	-- 重置领取状态
	self.ui.m_EnterButton:setEnabled(true)
	self.ui.m_EnterButton:setVisible(true)
	self.ui.m_ReceivedNode:setVisible(false)
	--签到奖励已领取
	if (self.m_data.type == DAILY_REWARD or self.m_data.type == DAILY_WISH 
				or self.m_data.type == DAILY_NEWBEE_REWARD
					or self.m_data.type == DAILY_ACTIVE_REWARD) then
		if (self.m_data.finish == true) then
			self.ui.m_EnterButton:setEnabled(false)
			self.ui.m_EnterButton:setVisible(false)
			self.ui.m_ReceivedNode:setVisible(true)
			self.ui.m_receivedLabel:setString(getLang(self.m_data.finish_tips))
    	end
	end

	if self.m_data.enable then
   		self.ui.m_tipSprite:setVisible(true)
   	else
   		self.ui.m_tipSprite:setVisible(false)
   	end
   	if self.m_data.type == TIME_LIMIT_BUFF then
   		self.ui.m_tipSprite:setVisible(false)
   	end

   	-- 设置引导node
   	if self.m_data.type == DAILY_NEWBEE_REWARD then
   		guideNode = self.ui.m_EnterButton
   	end

	self:onEnterFrame()
end

function DailyActivityCell:onEnterFrame(dt)
	if self.m_data.type == DAILY_TIME_REWARD then --时间礼包界面
		local endTime = PortActController:call("getRemainTimes")
	    local now = GlobalData:call("getTimeStamp")
	    local remain = math.ceil(endTime - now)
	    if remain > 0 then
	        CCCommonUtilsForLua:setButtonTitle(self.ui.m_EnterButton, format_time(remain))
	    else
	       CCCommonUtilsForLua:setButtonTitle(self.ui.m_EnterButton, getLang(self.m_data.tips))
	    end
	end
end

function DailyActivityCell:scheduleUpdate()
    local function updatefunc(dt) self:onEnterFrame(dt) end 
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function DailyActivityCell:unscheduleUpdate()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function DailyActivityCell:onEnter()
	self.ui.m_EnterButton:setScale(1)
	self:scheduleUpdate()
end

function DailyActivityCell:onExit()
	self:unscheduleUpdate()
end

function DailyActivityCell:onEnterClick()
	-- if self.mainView then
	-- 	PopupViewController:call("removePopupView", self.mainView)
	-- end
	local removeTip = dailyActivityManager.gotoSystem(self.m_data.type)
	--打点
	self.ui.m_tipSprite:setVisible(removeTip)
	self.m_data.enable = removeTip
end

return DailyActivityView