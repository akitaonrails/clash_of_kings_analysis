RecallView = class("RecallView", function (  )
	return PopupBaseView:call("create")
end)
RecallCell = class("RecallCell", function ( )
	return cc.Layer:create()
end)

function RecallView:ctor(  )
	
end

function RecallView.create(  )
	local ret = RecallView.new()
	if ret:initSelf() == false then
		ret = nil
	end
	return ret
end

function RecallView:initSelf(  )
	MyPrint("RecallView:initSelf")
	if self:init(true, 0) == false then
		MyPrint("NewFunTipsView init error")
    	return false	
	end
	self:setHDPanelFlag(true)
	CCLoadSprite:call("doResourceByCommonIndex", 8, true)

	local winsize = cc.Director:getInstance():getIFWinSize()

	self:setContentSize(winsize)

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "RecallView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	self.m_mainNode:setScale(2)
    end

    -- 151272 王者回归
    self.m_titleLabel:setString(getLang("151272"))

    -- local percent = "10"
    -- local para = CCCommonUtilsForLua:call("getPropById", "505570", "md5")
    -- para = string.split(para, ";")
    -- if #para > 1 then
    -- 	percent = para[2]
    -- end
    -- self.m_tipLabel:setString(getLang("151274", percent))

    self:refreshCells()
    self:refreshBtn()
    if nil == RecallController.getInstance().data then
    	RecallController.getInstance():startGetData()
    end

    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	-- 107516=领奖
	CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("107516"))


	return true
end

function RecallView:onEnter(  )
	local function onGetRwdEndMsg( ref )
		self:refreshCells()
	end
	local handler1 = self:registerHandler(onGetRwdEndMsg)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_recall_rwd_end")

	local function onGetDataBack( ref )
		self:refreshCells()
		self:refreshBtn()
	end
	local handler2 = self:registerHandler(onGetDataBack)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler2, "msg_recall_data_back")

	self.entry = tonumber(cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false))
	self:onEnterFrame()
end

function RecallView:onExit(  )
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_recall_rwd_end")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_recall_data_back")

	local scene = ImperialScene:call("getInstance")
	if scene then
		MyPrint("scene", scene)
		local npc = scene:getRecallNpc()
		if nil ~= npc then
			local posx = npc:getPositionX()
			local posy = npc:getPositionY()
			scene:call("onMoveToPos", posx, posy, 2, 1, 2, true)
		end
	end
end

function RecallView:onHelpBtnClick(  )
	-- 151273
	CCCommonUtilsForLua:call("flyText", getLang("151273"))
end

function RecallView:onEnterFrame(  )
	local now = GlobalData:call("getTimeStamp")
	local eTime = RecallController.getInstance().endTime
	local left = eTime - now
	left = math.max(0, left)
	self.m_timeLabel:setString(format_time(left))
end

function RecallView:refreshCells(  )
	self.m_mountNode:removeAllChildren()
    -- 124 w    139 h
    local totalDay = 7
    for i=1,totalDay do
    	local cell = RecallCell.create(i)
    	local lineTotalCnts = 4
    	if math.ceil(i / 4) == math.ceil(totalDay / 4) then
    		lineTotalCnts = 4 - (math.ceil(totalDay / 4) * 4 - totalDay)
    	end
    	cell:setPositionX(-124 * (lineTotalCnts - 1) / 2 + ((i - 1) % 4) * 124)
    	cell:setPositionY(-139 * math.floor((i - 1) / 4))
    	self.m_mountNode:addChild(cell) 
    end
end

function RecallView:refreshBtn(  )
	if RecallController.getInstance():isCanRwdToday() and nil ~= RecallController.getInstance().data then
		self.m_btn:setEnabled(true)
	else
		self.m_btn:setEnabled(false)
	end
end

function RecallView:onCloseBtnClick(  )
	self:call("closeSelf")
end

function RecallView:onClickBtn(  )
	RecallController.getInstance():startRwd()
	self.m_btn:setEnabled(false)
end

function RecallView:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x, y) then
		return false
	end
	return true
end

function RecallView:onTouchEnded( x, y )

	if isTouchInside(self.m_touchNode, x, y) then
		return 
	end

	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis then
		return
	end

	self:call("closeSelf")
end


function RecallCell.create( day )
	return RecallCell.new(day)
end

function RecallCell:ctor( day )
	self.day = day

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "RecallCell"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

	-- 还未领取
	if RecallController.getInstance().receiveNums < day then
		local bCanRwd = false
		if day == RecallController.getInstance().receiveNums + 1 then
			if RecallController.getInstance():isCanRwdToday() then
				bCanRwd = true
			end
		end

		if bCanRwd then
			self.m_layerColor:setVisible(false)
			self.m_lockSpr:setVisible(false)
		else
			self.m_layerColor:setVisible(true)
			self.m_lockSpr:setVisible(true)
		end
	else
		-- 已经领取
		self.m_layerColor:setVisible(false)
		self.m_lockSpr:setVisible(false)
		CCCommonUtilsForLua:call("setSpriteGray", self.m_bg, true)
		CCCommonUtilsForLua:call("setSpriteGray", self.m_baoxiang, true)
	end

	self.m_dayLabel:setString(getLang("106036", tostring(self.day)))

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(true)
end

function RecallCell:onEnter(  )
	-- body
end

function RecallCell:onExit(  )
	-- body
end

function RecallCell:onTouchBegan( x, y )
	if isTouchInside(self.m_touchNode, x, y) == true then
		return true
	end
	return false
end

function RecallCell:onTouchEnded( x, y )
	if isTouchInside(self.m_touchNode, x, y) == false then
		return 
	end
	local data = RecallController.getInstance():getRwdDataByDay(self.day)

	require("game.CommonPopup.RewardShowView")
	local view = RewardShowView.create(data, getLang("151134"))
	PopupViewController:call("addPopupView", view)
end











