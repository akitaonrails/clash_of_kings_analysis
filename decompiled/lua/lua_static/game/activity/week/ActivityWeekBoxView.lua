-- 【周常活动宝箱：视图类】
-- 【2018.1.24 awen】

local ActivityWeekBoxView = class("ActivityWeekBoxView",
	function() 
		return PopupBaseView:create() 
	end
)
ActivityWeekBoxView.__index = ActivityWeekBoxView

-- rewardId：奖励id
-- state：0=未达成	1=已达成未领取	2=已领取
function ActivityWeekBoxView:create(rewardId, state)
	local view = ActivityWeekBoxView.new()
	Drequire("game.activity.week.ActivityWeekBoxView_ui"):create(view, 1)
	if (view:initView(rewardId, state)) then
		return view
	end
end

function ActivityWeekBoxView:initView(rewardId, state)
	Dprint('ActivityWeekBoxView:initView', rewardId, state)
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

	self.m_itemId = rewardId
	self.m_data = GlobalData:call("getCachedRewardData", rewardId)
	dump(self.m_data, 'ActivityWeekBoxView:initView')

	self.ui.m_titleTTF:setVisible(true)
	self.ui.m_congratureNode:setVisible(false)
	self.scheduleCount = 0

	if (state == 0) then	--未达成
		self.ui.m_titleTTF:setString(getLang("153764")) 	--153764=活动宝箱
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("137403"))
		self.ui.m_okBtn:setEnabled(false)
	elseif (state == 1) then 	--已达成未领取
		self.ui.m_titleTTF:setVisible(false)
		self.ui.m_congratuTTF:setString(getLang("107502"))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("137403"))
		self.ui.m_okBtn:setEnabled(true)
		self.ui.m_congratureNode:setVisible(true)
		self:addParticle()
	elseif (state == 2) then	--已领取
		self.ui.m_titleTTF:setString(getLang("133109"))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("101312"))
		self.ui.m_okBtn:setEnabled(false)
	end


	local listSize = self.ui.m_listNode:getContentSize()
	self.m_tableView = cc.TableView:create(listSize)

	local cellSizeForTable = function(tab, idx)
		return self:cellSizeForTable(tab, idx)
	end
	local tableCellAtIndex = function(tab, idx)
		return self:tableCellAtIndex(tab, idx)
	end
	local numberOfCellsInTableView = function(tab)
		return self:numberOfCellsInTableView(tab)
	end

	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.ui.m_listNode:addChild(self.m_tableView)

	return true
end

function ActivityWeekBoxView:addParticle()
	for i = 1, 6 do
		local path = string.format("DailyActivity_%d", i)
		local particle = ParticleController:call("createParticle", path)
		particle:setAutoRemoveOnFinish(true)
		if (i < 4) then
			self.ui.m_particleNode1:addChild(particle)
		else
			self.ui.m_particleNode2:addChild(particle)
		end
	end

	self.giftAniSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:playGiftAnim() end, 0.2, false)
	SoundController:call("sharedSound"):call("playEffects", 'daily_active_effect')
end

function ActivityWeekBoxView:playGiftAnim(dt)
	local newBatch = ParticleController:call("createParticleBatch")
	for i = 1, 4 do
		local path = string.format("Fireworks_%d", i)
		local particle = ParticleController:call("createParticle", path)
		particle:setAutoRemoveOnFinish(true)
		newBatch:addChild(particle)
	end

	local winSize = cc.Director:sharedDirector():getIFWinSize()
	local x = math.random(1, math.huge) % winSize.width
	local y = math.random(1, math.huge) % winSize.height

	newBatch:setPosition(ccp(x, y))
	self:addChild(newBatch)

	self.scheduleCount = self.scheduleCount + 1

	if (self.scheduleCount == 5) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
		self.giftAniSchedule = nil
	end
end

function ActivityWeekBoxView:onOkClick(pSender, pCCControlEvent)
	if self.ui.m_okBtn:isEnabled() then
		PopupViewController:call("removePopupView", self)
		Drequire("game.activity.week.ActivityWeekCmd")("cmdActivityWeekClaim", self.data.id):send()
	end
end

function ActivityWeekBoxView:cellSizeForTable(tab, idx)
	return 530, 100
end

function ActivityWeekBoxView:tableCellAtIndex(tab, idx)
	Dprint('ActivityWeekBoxView:tableCellAtIndex', idx)
	if (idx >= self.m_data:count()) then return end

	local dict = self.m_data:objectAtIndex(idx)
	local cell = tab:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(dict) end
	else
		Drequire("game.quest.QuestRewardInfoView")
		local node = QuestRewardInfoCell:create(dict)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function ActivityWeekBoxView:numberOfCellsInTableView(tab)
	if self.m_data then
		return self.m_data:count()
	end
	return 0
end


function ActivityWeekBoxView:onEnter()
	self.m_tableView:reloadData()
end

function ActivityWeekBoxView:onExit()
	if self.giftAniSchedule then 
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
	end
end

function ActivityWeekBoxView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function ActivityWeekBoxView:onTouchMoved(x, y)
end

function ActivityWeekBoxView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_touchNode, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
end


return ActivityWeekBoxView