local FourthAnniversaryRecordView = class("FourthAnniversaryRecordView", function()
	return PopupBaseView:create()
end)

local FourthAnniversaryRecordCell = class("FourthAnniversaryRecordCell", function()
	return CCTableViewCell:new()
end)

Drequire("game.activity.FourthAnniversary.FourthAnniversaryCmd")

-- 国内 Android 平台不分享活动相关的内容
local canActivityBeShared = (not GlobalData:call("isXiaoMiPlatForm"))

function FourthAnniversaryRecordView:create()
	local view = FourthAnniversaryRecordView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "FourthAnniversary_face")
	Drequire("game.activity.FourthAnniversary.FourthAnniversaryRecordView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function FourthAnniversaryRecordView:initView()
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			return self:onTouchMoved(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("4249506"))
	self.ui.m_rewardMaskLabel:setString(getLang("4249602"))
	self.ui.m_rewardFrame:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA))

	local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()

	self.m_recordCount = math.min(FourthAnniversaryData.m_curDay, #FourthAnniversaryData.m_recordConfig)
	if self.m_recordCount < 1 then self.m_recordCount = 1 end
	self.m_curRecordIndex = 1

	local offsetX = 30
	for i = 1, self.m_recordCount do
		local dot = CCLoadSprite:call('createSprite', "BTN_4year_qieye_3.png")
		dot:setPosition(cc.p((i - (self.m_recordCount - 1) / 2 - 1) * offsetX, 0))
		self.ui.m_navigatorNode:addChild(dot)
		self["lightDot" .. i] = CCLoadSprite:call('createSprite', "BTN_4year_qieye_2.png")
		self["lightDot" .. i]:setPosition(cc.p((i - (self.m_recordCount - 1) / 2 - 1) * offsetX, 0))
		self.ui.m_navigatorNode:addChild(self["lightDot" .. i])
	end
	self:addDownScrollToNode()

	self.m_curRecordIndex = self.m_recordCount
	self:moveCellToIndex(self.m_curRecordIndex)

	self:updateUI()

	local cmd = FourthAnniversaryGetRecord.create()
	cmd:send()

	return true
end

function FourthAnniversaryRecordView:onEnter()
	self:onEnterFrame(0)
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))

	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
		if self.m_requestedRewardId and self.m_requestedRewardId == rewardId then
			self.m_requestedRewardId = ""
			self:setReward(rewardId)
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

	local function callback2() self:updateUI() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "FOURTH_ANNIVERSARY_RECORD_DATA_REFRESH")

	self:stopAllActions()
	local winSize = cc.Director:getInstance():getIFWinSize()
	self:setPosition(cc.p(winSize.width / 2 + winSize.width, winSize.height / 2))
	local moveTo = cc.MoveTo:create(0.4, cc.p(winSize.width / 2, winSize.height / 2))
	local callfun = cc.CallFunc:create(function()
		if self.m_curRecordCell then
			self.m_curRecordCell:addParticle()
		end
	end)
	self:runAction(cc.Sequence:create(moveTo, callfun))

	if self.m_curRecordCell then
		self.m_curRecordCell:runFadeInAction()
	end
end

function FourthAnniversaryRecordView:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		if self.m_leftTime <= 0 then
			self.m_leftTime = 0
			local cmd = FourthAnniversaryRefresh.create()
			cmd:send()
		end
	else
		self.m_leftTime = 0
	end
	self.ui.m_timeLbl:setString(getLang("4249505", CC_SECTOA(self.m_leftTime)))
end

function FourthAnniversaryRecordView:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "FOURTH_ANNIVERSARY_RECORD_DATA_REFRESH")
end

function FourthAnniversaryRecordView:onTouchBegan(x, y)
	self.touch_x = x
	self.touch_y = y
	self.isMoving = -1 -- -1未开始，0开始滑动，1横向，2纵向
	if touchInside(self.ui.m_listNode, x, y) then
		self.isMoving = 0
		return true
	end

	return false
end

function FourthAnniversaryRecordView:onTouchMoved(x, y)
	if self.isMoving == 0 and ccpSquareDistance(cc.p(self.touch_x, self.touch_y), cc.p(x, y)) > 100 then
		-- 有滑动了
		local offX = math.abs(self.touch_x - x)
		local offY = math.abs(self.touch_y - y)
		if offX > offY then
			self.isMoving = 1
			-- 开始左右滑动
			self.m_curRecordCell:setScrollViewEnabled(false)
		else
			self.isMoving = 2
			self.m_tableViewList:setTableTouchEnabled(false)
		end
	end
end

function FourthAnniversaryRecordView:onTouchEnded(x, y)
	if self.isMoving == 1 then
		self.m_curRecordCell:setScrollViewEnabled(true)
	else
		self.m_tableViewList:setTableTouchEnabled(true)
	end
end

function FourthAnniversaryRecordView:updateUI()
	GameController:call("getInstance"):call("removeWaitInterface")
	local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()

	if FourthAnniversaryData.m_shareReceived then
		self.ui.m_rewardMaskNode:setVisible(true)
	else
		self.ui.m_rewardMaskNode:setVisible(false)
	end

	local now = GlobalData:call("getTimeStamp")
	self.m_leftTime = FourthAnniversaryData.m_shareEndTime / 1000 - now
	self:setReward(FourthAnniversaryData.m_shareRewardId)
	self:onEnterFrame(0)

	self:moveCellToIndex(self.m_curRecordIndex)
end

function FourthAnniversaryRecordView:onClickClose()
	PopupViewController:call("removePopupView", self)
end

function FourthAnniversaryRecordView:onNavigatorLeft()
	self.m_curRecordIndex = self.m_curRecordIndex - 1
	if self.m_curRecordIndex < 1 then
		self.m_curRecordIndex = self.m_recordCount
	end
	self:moveCellToIndex(self.m_curRecordIndex, true)
end

function FourthAnniversaryRecordView:onNavigatorRight()
	self.m_curRecordIndex = self.m_curRecordIndex + 1
	if self.m_curRecordIndex > self.m_recordCount then
		self.m_curRecordIndex = 1
	end
	self:moveCellToIndex(self.m_curRecordIndex, true)
end

function FourthAnniversaryRecordView:onClickShare()
	if canActivityBeShared then
		local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryShareView"):create(1)
		PopupViewController:addPopupView(view)
	else
		if self.m_curRecordIndex == 7 or self.m_curRecordIndex >= 15 then
			local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryShareView"):create(2)
			PopupViewController:addPopupView(view)
		else
			local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryShareView"):create(3, {date = self.m_curRecordIndex})
			PopupViewController:addPopupView(view)
		end
	end
end

function FourthAnniversaryRecordView:setReward(rewardId)
	local reward = GlobalData:call("getCachedRewardData", rewardId)
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

function FourthAnniversaryRecordView:addDownScrollToNode()
	local recordCount = self.m_recordCount
	local listViewSize = self.ui.m_listNode:getContentSize()

	if self.m_tableViewList then
		self.m_tableViewList:removeFromParent()
		self.m_tableViewList = nil
	end

	local function createFunc(index)
		return FourthAnniversaryRecordCell.new():create({
			viewSize = listViewSize,
			index = index+1
			})
	end

	local function refreshFunc(cell, index)
		cell:refresh({
		index = index+1
		})
	end

	local function cellMoveEvent(cell, index)
		self.m_curRecordIndex = index + 1
		self.m_curRecordCell = cell
		self:setDownPageNode()
	end

	self.m_tableViewList = Drequire("game.utility.TableViewCircle").new({
		size          = listViewSize,
		direction     = kCCScrollViewDirectionHorizontal,
		createFunc    = createFunc,
		refreshFunc   = refreshFunc,
		cellMoveEvent = cellMoveEvent,
		cellNum       = recordCount,
		cellSize      = listViewSize
	})

	self.ui.m_listNode:addChild(self.m_tableViewList)
	self.listViewSize = listViewSize
	self:moveCellToIndex(self.m_curRecordIndex)
end

function FourthAnniversaryRecordView:setDownPageNode()
	for i = 1, self.m_recordCount do
		if self["lightDot" .. i] then
			self["lightDot" .. i]:setVisible(i == self.m_curRecordIndex)
		end
	end
	if self.m_curRecordCell then
		self.m_curRecordCell:addParticle()
	end
end

function FourthAnniversaryRecordView:moveCellToIndex(index, showAciton)
	for i = 1, self.m_recordCount do
		if self["lightDot" .. i] then
			self["lightDot" .. i]:setVisible(i == index)
		end
	end
	if showAciton and showAciton == true then
		self.m_tableViewList:moveNextCell(index - 1, false)
	else
		self.m_tableViewList:moveNextCell(index - 1, true)
	end
end

------------------------------------------------------ FourthAnniversaryRecordCell Start ------------------------------------------------------

function FourthAnniversaryRecordCell:create(param)
	self.m_index = param.index

	local viewSize = param.viewSize
	self:setContentSize(viewSize)

	local launchHeight = 260
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		launchHeight = 130
	end

	self.m_launchPic = CCLoadSprite:call('createSprite', "BG_4year_pic_1.png")
	self.m_launchPic:setAnchorPoint(cc.p(0.5, 1))
	self.m_launchPic:setPosition(cc.p(viewSize.width / 2, viewSize.height - 10))
	self:addChild(self.m_launchPic)

	local layerLeft = cc.LayerColor:create(cc.c4b(0x2a, 0x29, 0x2f, 0xFF), (viewSize.width - 480) / 2, launchHeight)
	layerLeft:ignoreAnchorPointForPosition(false)
	layerLeft:setPosition(cc.p(0, viewSize.height - 10))
	layerLeft:setAnchorPoint(cc.p(0, 1))
	self:addChild(layerLeft)

	local layerRight = cc.LayerColor:create(cc.c4b(0x2a, 0x29, 0x2f, 0xFF), (viewSize.width - 480) / 2, launchHeight)
	layerRight:ignoreAnchorPointForPosition(false)
	layerRight:setPosition(cc.p(viewSize.width, viewSize.height - 10))
	layerRight:setAnchorPoint(cc.p(1, 1))
	self:addChild(layerRight)

	local layerDown = cc.LayerColor:create(cc.c4b(0x2a, 0x29, 0x2f, 0xFF), viewSize.width, viewSize.height - launchHeight - 10)
	layerDown:ignoreAnchorPointForPosition(false)
	layerDown:setPosition(cc.p(viewSize.width / 2, viewSize.height - launchHeight - 10))
	layerDown:setAnchorPoint(cc.p(0.5, 1))
	self:addChild(layerDown)

	local launchFrame = CCLoadSprite:call("createScale9Sprite", "BG_4year_photo_1.png");
	launchFrame:setInsetBottom(10)
	launchFrame:setInsetLeft(10)
	launchFrame:setInsetRight(10)
	launchFrame:setInsetTop(19)
	launchFrame:setAnchorPoint(ccp(0.5, 1))
	launchFrame:setPosition(cc.p(viewSize.width / 2, viewSize.height))
	launchFrame:setContentSize(cc.size(500, launchHeight + 20))
	self:addChild(launchFrame)
	launchFrame:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA))

	local divideLine = CCLoadSprite:call("createScale9Sprite", "BG_4year_photo_2.png");
	divideLine:setAnchorPoint(ccp(0.5, 1))
	divideLine:setPosition(cc.p(viewSize.width / 2, viewSize.height - launchHeight - 20))
	divideLine:setContentSize(cc.size(500, 22))
	self:addChild(divideLine)

	local menuItem = cc.ControlButton:create()
	menuItem:setPreferredSize(cc.size(78, 66))
	menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "BTN_4year_fenxiang.png"), CCControlStateNormal);
	menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "BTN_4year_fenxiang.png"), CCControlStateHighlighted);
	menuItem:setPosition(cc.p(viewSize.width - 58, viewSize.height - launchHeight - 20 + 30))
	self:addChild(menuItem)
	menuItem:addHandleOfControlEvent(function(eventName, sender)
		if self.m_index == 7 or self.m_index >= 15 then
			local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryShareView"):create(2)
			PopupViewController:addPopupView(view)
		else
			local view = Drequire("game.activity.FourthAnniversary.FourthAnniversaryShareView"):create(3, {date = self.m_index})
			PopupViewController:addPopupView(view)
		end
	end, CCControlEventTouchUpInside)

	local x, y  = menuItem:getPosition()

	self.m_exclamationSpr = CCLoadSprite:call('createSprite', "BTN_4year_fenxiang_tanhao.png")
	self.m_exclamationSpr:setPosition(x + 32, y + 26)
	self:addChild(self.m_exclamationSpr)

	self.m_particleNode = cc.Node:create()
	self.m_particleNode:setPosition(x, y)
	self:addChild(self.m_particleNode)

	self.m_scrollViewSize = cc.size(450, viewSize.height - launchHeight - 20  - 30 - 60)

	self.m_scrollView = cc.ScrollView:create()
	self.m_scrollView:setViewSize(self.m_scrollViewSize)
	self.m_scrollView:setDirection(kCCScrollViewDirectionVertical)
	self.m_scrollView:ignoreAnchorPointForPosition(false)
	self.m_scrollView:setAnchorPoint(ccp(0, 0))
	self.m_scrollView:setPosition(cc.p((viewSize.width - self.m_scrollViewSize.width) / 2, 60))
	self:addChild(self.m_scrollView)

	self.m_contentLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(self.m_scrollViewSize.width, 0))
	self.m_contentLabel:setColor(cc.c3b(184, 172, 132))
	self.m_contentLabel:setPosition(cc.p(0, 0))
	self.m_contentLabel:ignoreAnchorPointForPosition(false)
	self.m_contentLabel:setAnchorPoint(ccp(0, 1))
	self.m_scrollView:addChild(self.m_contentLabel)

	self.m_titleLabel = cc.Label:createWithSystemFont("", "Helvetica", 24, cc.size(0, 0))
	self.m_titleLabel:setColor(cc.c3b(236, 220, 170))
	self.m_titleLabel:setPosition(cc.p(viewSize.width / 2, 30))
	self:addChild(self.m_titleLabel)

	self:refresh(param)
	return self
end

function FourthAnniversaryRecordCell:refresh(param)
	self.m_index = param.index

	local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()

	local recordConfig = nil
	local recordData = nil

	for i = 1, #FourthAnniversaryData.m_recordConfig do
		if tonumber(param.index) == tonumber(FourthAnniversaryData.m_recordConfig[i].date) then
			recordConfig = FourthAnniversaryData.m_recordConfig[i]
			break
		end
	end
	for i = 1, #FourthAnniversaryData.m_recordData do
		if tonumber(param.index) == tonumber(FourthAnniversaryData.m_recordData[i].date) then
			recordData = FourthAnniversaryData.m_recordData[i]
			break
		end
	end

	if recordConfig then
		local frame = CCLoadSprite:call("getSF", recordConfig.picture .. ".png")
		if frame then
			self.m_launchPic:setSpriteFrame(frame)
		end

		local title = ""
		if recordData and recordData.title and tonumber(recordData.title) > 0 and tonumber(recordData.title) <= #recordConfig.rank then
			title = getLang(recordConfig.rank[tonumber(recordData.title)])
		else
			title = getLang(recordConfig.rank[1])
		end
		self.m_titleLabel:setString(getLang("4249596", title))

		local desc = ""
		if recordData and recordData.record then
			if #recordData.record == 1 then
				desc = getLang(recordConfig.description, recordData.record[1])
			elseif #recordData.record == 2 then
				desc = getLang(recordConfig.description, recordData.record[1], recordData.record[2])
			elseif #recordData.record == 3 then
				desc = getLang(recordConfig.description, recordData.record[1], recordData.record[2], recordData.record[3])
			elseif #recordData.record == 4 then
				desc = getLang(recordConfig.description, recordData.record[1], recordData.record[2], recordData.record[3], recordData.record[4])
			elseif #recordData.record >= 5 then
				desc = getLang(recordConfig.description, recordData.record[1], recordData.record[2], recordData.record[3], recordData.record[4], recordData.record[5])
			end
		else
			desc = getLang(recordConfig.description, "0", "0", "0", "0", "0")
		end
		self.m_contentLabel:setString(desc)
	else
		self.m_titleLabel:setString("")
		self.m_contentLabel:setString("")
	end

	local scrollContentHeight = self.m_contentLabel:getContentSize().height
	self.m_scrollView:setContentSize(cc.size(self.m_scrollViewSize.width, scrollContentHeight))
	self.m_scrollView:setContentOffset(cc.p(0, self.m_scrollViewSize.height - scrollContentHeight))
	self.m_scrollviewTouch = true
	if self.m_scrollViewSize.height >= scrollContentHeight then
		self.m_scrollView:setTouchEnabled(false)
		self.m_scrollviewTouch = false
	else
		self.m_scrollView:setTouchEnabled(true)
	end

	if self.m_index == 7 or self.m_index >= 15 then
		self.m_exclamationSpr:setVisible(true)
	else
		self.m_exclamationSpr:setVisible(false)
	end
end

function FourthAnniversaryRecordCell:setScrollViewEnabled(beEnable)
	if self.m_scrollviewTouch then
		self.m_scrollView:setTouchEnabled(beEnable)
	end
end

function FourthAnniversaryRecordCell:runFadeInAction()
	self.m_launchPic:stopAllActions()
	self.m_contentLabel:stopAllActions()
	self.m_titleLabel:stopAllActions()
	self.m_launchPic:setOpacity(0)
	self.m_contentLabel:setOpacity(0)
	self.m_titleLabel:setOpacity(0)
	self.m_launchPic:runAction(cc.Sequence:create(cc.DelayTime:create(0.4), cc.FadeTo:create(0.8, 255)))
	self.m_contentLabel:runAction(cc.Sequence:create(cc.DelayTime:create(0.4 + 0.4), cc.FadeTo:create(0.8, 255)))
	self.m_titleLabel:runAction(cc.Sequence:create(cc.DelayTime:create(0.4 + 0.4 + 0.4), cc.FadeTo:create(0.8, 255)))
end

function FourthAnniversaryRecordCell:addParticle()
	if self.m_particleNode then
		self.m_particleNode:removeAllChildren()
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/4zhounianhuiyi.plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			self.m_particleNode:addChild(particle)
		end
	end
end

------------------------------------------------------ FourthAnniversaryRecordCell End ------------------------------------------------------

return FourthAnniversaryRecordView