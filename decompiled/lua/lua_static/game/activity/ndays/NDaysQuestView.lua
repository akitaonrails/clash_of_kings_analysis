local NDaysQuestView = class("NDaysQuestView", function (  )
	return PopupBaseView:call("create")
end)
local NDaysQuestRwdCell = class("NDaysQuestRwdCell", function (  )
	return cc.Node:create()
end)
local NDaysQuestCell = class("NDaysQuestCell", function (  )
	return cc.Node:create()
end)
local NDaysQuestBuqianCell = class("NDaysQuestBuqianCell", function (  )
	return cc.Node:create()
end)

require("game.activity.ndays.NDaysQuestController")


function NDaysQuestView:ctor(  )
	self.curIdx = 0
	self.totalRwd = {}
	self.curDayCellIndexes = {}
end

function NDaysQuestView.create(  )
	local ret = NDaysQuestView.new()
	if ret:initSelf() ~= true then
		ret = nil
	end
	return ret
end

function NDaysQuestView:initSelf(  )
	
	self:init(true, 0)
	self:setHDPanelFlag(true)

	CCLoadSprite:call("doResourceByCommonIndex", 310, true)
	CCLoadSprite:call("doResourceByCommonIndex", 509, true)
	CCLoadSprite:call("doResourceByCommonIndex", 7, true)
	CCLoadSprite:call("doResourceByCommonIndex", 305, true)
	CCLoadSprite:call("doResourceByCommonIndex", 500, true)
	CCLoadSprite:call("doResourceByCommonIndex", 100, true)
	CCLoadSprite:call("doResourceByCommonIndex", 506, true)
	CCLoadSprite:call("doResourceByCommonIndex", 505, true)
	CCLoadSprite:call("doResourceByCommonIndex", 11, true)
	CCLoadSprite:call("doResourceByCommonIndex", 101, true)


	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NDaysQuestView_lua.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(node)



	self:setContentSize(node:getContentSize())

	local winsize = getWinSize()
	local dh = winsize.height - 852
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dh = winsize.height - 2048
		dh = dh / 2.4
	end

	local height = 0
    while math.abs(height) < winsize.height do
    	local spr = CCLoadSprite:call("createSprite", "The wall_01.png")
    	spr:setAnchorPoint(cc.p(0, 1))
    	spr:setPositionX(0)
    	spr:setPositionY(height)
    	self.m_bgNode:addChild(spr)
    	height = height - spr:getContentSize().height
    end

	local add = dh 
	local maxAdd = 471 - 255
	if add > maxAdd then
		add = maxAdd
	end
	self.m_bgSpr:setContentSize(cc.size(620, 255 + add))
	self.m_bgSpr:setPreferredSize(cc.size(620, 255 + add))
	self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height + add))
	if dh > add then
		self.m_btnNode:setPositionY(self.m_btnNode:getPositionY() - add - (dh - add) * 0.5)
	else
		self.m_btnNode:setPositionY(self.m_btnNode:getPositionY() - dh)
	end

	self.m_btnLabel:setString("")
	-- 103658=跳转
	CCCommonUtilsForLua:call("setButtonTitle", self.m_goBtn, getLang("103658"))
	-- 152326	立即补签
	CCCommonUtilsForLua:call("setButtonTitle", self.m_buqianBtn, getLang("152326"))
	-- 152327	立即翻倍！
	CCCommonUtilsForLua:call("setButtonTitle", self.m_jiabeiBtn, getLang("152327"))
	-- 152339	领取奖励
	CCCommonUtilsForLua:call("setButtonTitle", self.m_rewardBtn, getLang("152339"))

-- 	补签卡  ItemSpec  211581
-- 奖励卡  ItemSpec  211582
	local iconStr1 = CCCommonUtilsForLua:call("getPropById", "211581", "icon") .. ".png"
	local frame1 = CCLoadSprite:call("loadResource", iconStr1, CCLoadSpriteType.CCLoadSpriteType_GOODS)
	self.m_itemSprBuqian:setDisplayFrame(frame1)
	CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_itemSprBuqian, 50, true)

	local iconStr2 = CCCommonUtilsForLua:call("getPropById", "211582", "icon") .. ".png"
	local frame2 = CCLoadSprite:call("loadResource", iconStr2, CCLoadSpriteType.CCLoadSpriteType_GOODS)
	self.m_itemSprJiabei:setDisplayFrame(frame2)
	CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_itemSprJiabei, 50, true)

	self.m_todayProLeftLabel:setString("0%")
	self.m_todayProRightLabel:setString("100%")

	-- self.m_addIcon:setColor(cc.c3b(255, 255, 255))

	self:initIdxData()

	local view = cc.ScrollView:create()
    view:setViewSize(self.m_listNode:getContentSize())
    view:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_scrollNode:getContentSize().height))
    self.m_scrollNode:removeFromParent()
    view:addChild(self.m_scrollNode)
    self.m_scrollNode:setPosition(cc.p(0, 0))
    view:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - view:getContentSize().height))
    view:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    view:setDelegate()
    local function scrollViewDidScroll(  )
        self:scrollViewDidScroll(view)
    end
    view:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)
    self.m_listNode:addChild(view)
    self.scrollView1 = view

    view = cc.ScrollView:create()
    view:setViewSize(self.m_listNode:getContentSize())
    view:setContentSize(self.m_listNode:getContentSize())
    self.scrollMountNode = cc.Node:create()
    view:addChild(self.scrollMountNode)
    view:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.scrollView2 = view
    self.m_listNode:addChild(view)


    -- 151134=当前奖池内奖励：
    self.m_label1:setString(getLang("151134"))

    -- 151135=点击可显示全部奖池奖励。
    self.m_label2:setString(getLang("151135"))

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

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	NDaysQuestController.getInstance():startGetData()
	return true
end

function NDaysQuestView:scrollViewDidScroll( view )
	-- body
end

function NDaysQuestView:generateTotalRwdData(  )
	self.totalRwd = NDaysQuestController.getInstance():getAllObtainedRwdData()
end

function NDaysQuestView:onEnter(  )
	self:call("setTitleName", getLang("151133", tostring(NDaysQuestController.getInstance():getDaySum())))

	self:refreshView()

	local function onGetMsgEndGetData( ref )
		self:call("setTitleName", getLang("151133", tostring(NDaysQuestController.getInstance():getDaySum())))

		self:initIdxData()
		self:generateTotalRwdData()
		self:generateShowIndexes()
		self:refreshView()
	end
	local handler1 = self:registerHandler(onGetMsgEndGetData)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_NDays_endGetData")

	local function onGetMsgQuestCellTouched( ref )
		if nil == ref then
			return
		end
		local index = ref:getValue()
		if self.curIdx == index then
			return
		end
		self.curIdx = index
		self:refreshView()
	end
	local handler1 = self:registerHandler(onGetMsgQuestCellTouched)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_QuestCell_touched")

	local function onGetMsgBuqianOrJiabei( ref )
		MyPrint("onGetMsgBuqianOrJiabei ", ref)
		if nil == ref then
			return
		end
		self:generateTotalRwdData()
		self:refreshView()
		local data = NDaysQuestController.getInstance():getDataByIndex(ref:getValue())
		dump(data, "data")
		if nil ~= data then
			MyPrint("nil ~= data")
			MyPrint(data:getAddMulti())
			if data:getAddMulti() == 0 then
				-- 此时是补签
				CCSafeNotificationCenter:call("postNotification", "msg_buqian_chenggong")
			else
				CCSafeNotificationCenter:call("postNotification", "msg_fanbei_chenggong")
			end
		end
	end
	handler1 = self:registerHandler(onGetMsgBuqianOrJiabei)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_NDays_data_operate_back")

	local function onGetMsgGetRwd( ref )
		self:refreshScrollView()
		self:refreshBtnNode()
	end
	handler1 = self:registerHandler(onGetMsgGetRwd)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_NDaysQuestController_endGetRwd")
end

function NDaysQuestView:onExit(  )
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_NDays_endGetData")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_QuestCell_touched")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_NDays_data_operate_back")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_NDaysQuestController_endGetRwd")
end

function NDaysQuestView:next(  )
	MyPrint(" NDaysQuestView:next")
	if #self.curDayCellIndexes == 0 then
		return
	end
	local max = self.curDayCellIndexes[#self.curDayCellIndexes]
	local daySum = NDaysQuestController.getInstance():getDaySum()
	if max == daySum then
		return
	end
	for i=1,#self.curDayCellIndexes do
		self.curDayCellIndexes[i] = self.curDayCellIndexes[i] + 1
	end
	
	self:refreshDayNode()
end

function NDaysQuestView:pre(  )
	MyPrint("NDaysQuestView:pre")
	if #self.curDayCellIndexes == 0 then
		return
	end
	if self.curDayCellIndexes[1] == 0 then
		return
	end
	for i=1,#self.curDayCellIndexes do
		self.curDayCellIndexes[i] = self.curDayCellIndexes[i] - 1
	end
	self:refreshDayNode()
end

function NDaysQuestView:onTouchBegan( x, y )
	MyPrint("NDaysQuestView:onTouchBegan(")
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_label2, x, y) then
		MyPrint("inside m_label2")
		return true
	end
	if isTouchInside(self.m_questTouchNode, x, y) then
		MyPrint("inside m_questTouchNode")
		return true
	end
	if isTouchInside(self.m_leftArrow, x, y) then
		MyPrint("inside m_leftArrow")
		return true
	end
	if isTouchInside(self.m_rightArrow, x, y) then
		MyPrint("inside m_rightArrow")
		return true
	end
	return false
end

function NDaysQuestView:onTouchEnded( x, y )
	MyPrint("NDaysQuestView:onTouchEnded")
	local dis = 10
	local movex = 50
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
		movex = 100
	end
	if isTouchInside(self.m_label2, x, y) then
		MyPrint("inside m_label2")
		if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) < dis then
			if #self.totalRwd > 0 then
				require("game.CommonPopup.RewardShowView")
				local view = RewardShowView.create(self.totalRwd, getLang("151134"))
				PopupViewController:call("addPopupView", view)
			end
		end
		return
	end

	if isTouchInside(self.m_questTouchNode, x, y) then
		MyPrint("inside m_questTouchNode")
		if isTouchInside(self.m_questTouchNode, self.startTouchPt.x, self.startTouchPt.y) then
			local p = cc.pSub(self.startTouchPt, cc.p(x, y))
			if math.abs(p.x) > movex then
				if p.x > 0 then
					self:next()
				else
					self:pre()
				end
			end
		end
		return
	end

	if isTouchInside(self.m_leftArrow, x, y) then
		MyPrint("inside m_leftArrow")
		if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) < dis then
			self:pre()
		end
		return
	end

	if isTouchInside(self.m_rightArrow, x, y) then
		MyPrint("inside m_rightArrow")
		if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) < dis then
			self:next()
		end
		return
	end
end

function NDaysQuestView:onClickGoBtn(  )
	local index = self.curIdx
	PopupViewController:call("removeAllPopupView")
	NDaysQuestController.getInstance():goActTarget(index)
end

function NDaysQuestView:onClickBuqianBtn(  )
	MyPrint("NDaysQuestView:onClickBuqianBtn")
	local tinfo = ToolController:call("getToolInfoForLua", 211581)
	MyPrint("tinfo ", tinfo)
	if nil == tinfo then
		return
	end
	if tinfo:call("getCNT") <= 0 then
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	  	PopupViewController:call("addPopupView", ItemGetMethodView:create(211581))
	  	return
	end
	if NDaysQuestController.getInstance():startOperateIdxInfo(self.curIdx) then
		self.m_buqianBtn:setEnabled(false)
	end
end

function NDaysQuestView:onClickJiabeiBtn(  )
	MyPrint("NDaysQuestView:onClickJiabeiBtn")
	local tinfo = ToolController:call("getToolInfoForLua", 211582)
	MyPrint("tinfo ", tinfo)
	if nil == tinfo then
		return
	end
	MyPrint("tinfo cnt", tinfo:call("getCNT"))
	if tinfo:call("getCNT") <= 0 then
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	  	PopupViewController:call("addPopupView", ItemGetMethodView:create(211582))
	  	return
	end
	MyPrint("NDaysQuestController.getInstance():startOperateIdxInfo(self.curIdx)", self.curIdx)
	if NDaysQuestController.getInstance():startOperateIdxInfo(self.curIdx) then
		self.m_jiabeiBtn:setEnabled(false)
	end
end

function NDaysQuestView:onClickRwdBtn(  )
	local function fun(  )
		NDaysQuestController.getInstance():startGetRwd()
	end
	local isAllComplete = NDaysQuestController.getInstance():isAllComplete()
	if isAllComplete then
		fun()
	else
		local t = NDaysQuestController.getInstance():getUnCompleteIndex()
		-- 151132 di ji tian 
		-- 152333	您{0}的任务还没有完成，将无法获得该日任务的奖励。\n确认要直接领奖吗？
		local para = ""
		for i=1,#t do
			para = para .. getLang("151132", tostring(t[i]))
			if i ~= #t then
				para = para .. ","
			end
		end
		local text = getLang("152333", para)
		YesNoDialog:call("show", text, cc.CallFunc:create(fun))
	end
end
-- 补签卡  ItemSpec  211581
-- 奖励卡  ItemSpec  211582
function NDaysQuestView:onAddClickBuqian(  )
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
  	PopupViewController:call("addPopupView", ItemGetMethodView:create(211581))
end

function NDaysQuestView:onAddClickJiabei(  )
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
  	PopupViewController:call("addPopupView", ItemGetMethodView:create(211582))
end

-- 确定当前是第几天 
function NDaysQuestView:initIdxData(  )
	-- 
	self.curIdx = NDaysQuestController.getInstance():getTodayIndex()
end

function NDaysQuestView:generateShowIndexes(  )
	MyPrint("NDaysQuestView:generateShowIndexes")
	if #self.curDayCellIndexes > 0 then
		return
	end

	local todayIdx = NDaysQuestController.getInstance():getTodayIndex()
	local daysum = NDaysQuestController.getInstance():getDaySum()
	daysum = daysum + 1
	if daysum - todayIdx - 1 + 1 >= 4 then
		self.curDayCellIndexes = {todayIdx, todayIdx + 1, todayIdx + 2, todayIdx + 3}
	else
		local max = daysum - 1
		local min = daysum - 4
		min = math.max(0, min)
		for i=min,max do
			self.curDayCellIndexes[#self.curDayCellIndexes + 1] = i
		end
	end

	dump(self.curDayCellIndexes, "self.curDayCellIndexes")

	MyPrint("self.curIdx ", self.curIdx)
end

function NDaysQuestView:refreshView(  )
	self:refreshTotalReward()
	self:refreshDayNode()
	self:refreshPro()
	self:refreshScrollView()
	self:refreshBtnNode()
end

function NDaysQuestView:refreshTotalReward(  )
	self.m_label3:setString("")
	self.m_totalRewardNode:removeAllChildren()
	if #self.totalRwd == 0 then
		-- 151136=奖池好空！快去完成每日目标，扩充您的奖池吧！
		self.m_label3:setString(getLang("151136"))
	else
		-- 110.6
		local w = 110.6
		local cnt = #self.totalRwd
		cnt = math.min(cnt, 5)
		local totalw = (cnt - 1) * w
		for i=1,cnt do
			local cell = NDaysQuestRwdCell.createNormal(self.totalRwd[i])
			cell:setPositionY(0)
			cell:setPositionX( - totalw * 0.5 + (i - 1) * w)
			self.m_totalRewardNode:addChild(cell)
		end
	end
end

function NDaysQuestView:refreshDayNode(  )
	self.m_questNode:removeAllChildren()

	for i=1,#self.curDayCellIndexes do
		local index = self.curDayCellIndexes[i]
		local cell = NDaysQuestCell.new(index, self)
		cell:setPositionX((i - 1) * 150)
		cell:setPositionY(0)
		self.m_questNode:addChild(cell)
	end
	self.m_leftArrow:setVisible(false)
	self.m_rightArrow:setVisible(false)
	local daySum = NDaysQuestController.getInstance():getDaySum()
	if #self.curDayCellIndexes == 0 then
		return
	end
	if self.curDayCellIndexes[1] > 0 then
		self.m_leftArrow:setVisible(true)
	end
	if self.curDayCellIndexes[#self.curDayCellIndexes] < daySum then
		self.m_rightArrow:setVisible(true)
	end
end

function NDaysQuestView:refreshPro(  )
	MyPrint("NDaysQuestView:refreshPro")
	local todayIdx = NDaysQuestController.getInstance():getTodayIndex()
	MyPrint("todayIdx ", todayIdx)
	local daySum = NDaysQuestController.getInstance():getDaySum()
	MyPrint("daySum ", daySum)
	local pro = todayIdx / math.max(1, daySum)
	self.m_proSpr:setScaleX(pro)
	self.m_proLeftLabel:setString("0%")
	self.m_proRightLabel:setString("100%")
end

function NDaysQuestView:refreshScrollView(  )
	-- 需要根据当前天是不是领奖日 来判断显示哪个scrollview
	self.scrollView2:setVisible(false)
	self.scrollView1:setVisible(false)
	self.m_normalTitleBgNode:setVisible(false)
	self.m_specialTitleBgNode:setVisible(false)
	local daySum = NDaysQuestController.getInstance():getDaySum()
	local todayIdx = NDaysQuestController.getInstance():getTodayIndex()
	if self.curIdx >= daySum then
		-- 此时是领奖日
		-- if todayIdx < daySum then
		-- 	return
		-- end
		self.scrollView2:setVisible(true)
		self.m_specialTitleBgNode:setVisible(true)
		-- 107502=恭喜！
		self.m_label4:setString(getLang("107502"))
		self:refreshRwdDayScroll()
	else
		
		local data = NDaysQuestController.getInstance():getDataByIndex(self.curIdx)
		if nil == data then
			return
		end

		self.scrollView1:setVisible(true)
		self.m_normalTitleBgNode:setVisible(true)

		self.m_label4:setString(data:getName())

		self:refreshCurIndexDescription()
		self:refreshCurIndexRwdNode()
		self:refreshCurIndexProNode()
	end
end

function NDaysQuestView:refreshRwdDayScroll(  )
	self.scrollMountNode:removeAllChildren()
	local daySum = NDaysQuestController.getInstance():getDaySum()
	if self.curIdx < daySum then
		return
	end
	local todayIdx = NDaysQuestController.getInstance():getTodayIndex()
	if todayIdx < daySum then
		-- 如果当前还没到最后一天 就不会显示这个界面 
		return
	end

	local isAllComplete = NDaysQuestController.getInstance():isAllComplete()
	local isReceiveRwd = NDaysQuestController.getInstance().isReceiveRwd

	local cury = -20
	local label = cc.Label:create()
    label:setAnchorPoint(cc.p(0.5, 1))
    label:setSystemFontSize(20)
    label:setColor(cc.c3b(177,150,105))
    label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    label:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    label:setDimensions(600, 0)
    self.scrollMountNode:addChild(label)
    label:setPositionX(self.m_listNode:getContentSize().width * 0.5)
    label:setPositionY(cury)
    if isReceiveRwd then
    	-- 133265    您已领取全部奖励！
    	label:setString("\n\n\n" .. getLang("133265") .. "\n\n\n")
    	cury = cury - label:getContentSize().height - 20
    else
    	if isAllComplete then
			-- 152337	恭喜你！你已完成所有奖励，点击按钮立即领奖！\n您也可以使用任务奖励增加卡，获取更多奖励！
			label:setString("\n\n\n" .. getLang("152337") .. "\n\n\n")
			cury = cury - label:getContentSize().height - 20
		else
			-- 152330	现在您已经可以领取多日目标任务奖励了！
			-- 152332    您当前还有未完成的任务，点击下方补签按钮既可进行补签。
			label:setString(getLang("152330") .. "\n" .. getLang("152332"))
			cury = cury - label:getContentSize().height - 20

			-- 补签
			-- 
			local allIndex = NDaysQuestController.getInstance():getAllBuqianIndex()
			for i=1,#allIndex do
				local index = allIndex[i]
				local cell = NDaysQuestBuqianCell.new(index)
				cell:setPositionX(0)
				cell:setPositionY(cury)
				cury = cury - cell:getContentSize().height
				self.scrollMountNode:addChild(cell)
			end
		end
	end

	self.scrollMountNode:setPosition(cc.p(0, math.abs(cury)))
	self.scrollView2:setContentSize(cc.size(self.m_listNode:getContentSize().width, math.abs(cury)))
	self.scrollView2:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - math.abs(cury)))
end

function NDaysQuestView:refreshCurIndexDescription(  )
	local data = NDaysQuestController.getInstance():getDataByIndex(self.curIdx)
	if nil == data then
		return
	end
	self.m_questDesNode:setString(data:getDesc() .. "\n" .. data:getDetail())
end

function NDaysQuestView:refreshCurIndexRwdNode(  )
	MyPrint("NDaysQuestView:refreshCurIndexRwdNode")
	self.m_dayRwdNode:removeAllChildren()
	local data = NDaysQuestController.getInstance():getDataByIndex(self.curIdx)
	if nil == data then
		return
	end
	local addmulti = data:getAddMulti()
	local multi = addmulti + 1
	local rwd = data:getRwd()
	local cnt = #rwd
	cnt = math.min(4, cnt)
	local totalw = 106 * (cnt - 1)
	for i=1,cnt do
		local tdata = rwd[i]
		local cell = NDaysQuestRwdCell.createWithMulti(tdata, multi)
		self.m_dayRwdNode:addChild(cell)
		cell:setScale(0.9)
		cell:setPositionY(0)
		cell:setPositionX(-totalw * 0.5 + (i - 1) * 107)
	end
end

function NDaysQuestView:refreshCurIndexProNode(  )
	self.m_progress:setScaleX(0)
	local data = NDaysQuestController.getInstance():getDataByIndex(self.curIdx)
	if nil == data then
		return
	end

	self.m_progress:setScaleX(data:getCurPro())
end

function NDaysQuestView:refreshBtnNode(  )
	MyPrint("NDaysQuestView:refreshBtnNode")
	self.m_goBtn:setVisible(false)
	self.m_buqianBtn:setVisible(false)
	self.m_jiabeiBtn:setVisible(false)
	self.m_rewardBtn:setVisible(false)

	self.m_goBtn:setEnabled(true)
	self.m_buqianBtn:setEnabled(true)
	self.m_jiabeiBtn:setEnabled(true)
	self.m_rewardBtn:setEnabled(true)

	self.m_buqianNode:setVisible(false)
	self.m_jiabeiNode:setVisible(false)



	local daySum = NDaysQuestController.getInstance():getDaySum()
	local isReceiveRwd = NDaysQuestController.getInstance().isReceiveRwd
	if isReceiveRwd then
		return
	end

	local todayIdx = NDaysQuestController.getInstance():getTodayIndex()
	if self.curIdx >= daySum then
		-- 说明不属于做任务的那几天
		self.m_rewardBtn:setVisible(true)
		if todayIdx < self.curIdx then
			self.m_rewardBtn:setEnabled(false)
		end
		return
	end

	local data = NDaysQuestController.getInstance():getDataByIndex(self.curIdx)
	if nil == data then
		return
	end
	-- 	补签卡  ItemSpec  211581
	-- 奖励卡  ItemSpec  211582
	-- self.m_btn:setVisible(true)
	if self.curIdx < todayIdx then
		-- 此时可以补签  可以翻倍
		if data:isComplete() == false then
			self.m_buqianNode:setVisible(true)
			self.m_buqianBtn:setVisible(true)
			local tinfo = ToolController:call("getToolInfoForLua", 211581)
			if nil == tinfo then
				return
			end
			self.m_buqianItemCntLabel:setString("1/" .. CC_CMDITOA(tinfo:call("getCNT")))
		else
			self.m_jiabeiNode:setVisible(true)
			self.m_jiabeiBtn:setVisible(true)
			local tinfo = ToolController:call("getToolInfoForLua", 211582)
			if nil == tinfo then
				return
			end
			self.m_jiabeiItemCntLabel:setString("1/" .. CC_CMDITOA(tinfo:call("getCNT")))
		end
	elseif self.curIdx == todayIdx then
		if data:isComplete() then
			self.m_jiabeiNode:setVisible(true)
			self.m_jiabeiBtn:setVisible(true)
			local tinfo = ToolController:call("getToolInfoForLua", 211582)
			if nil == tinfo then
				return
			end
			self.m_jiabeiItemCntLabel:setString("1/" .. CC_CMDITOA(tinfo:call("getCNT")))
		else
			-- 显示前往
			self.m_goBtn:setVisible(true)
		end
	else
		-- 跳转灰色
		if self.curIdx > todayIdx then
			self.m_goBtn:setVisible(true)
			self.m_goBtn:setEnabled(false)
		end
	end
end

function NDaysQuestCell:ctor( idx, father )
	self.index = idx
	self.father = father

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NDaysQuestCell_lua.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(node)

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

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self:refresh()
end

function NDaysQuestCell:refresh(  )
	self.m_picNode:removeAllChildren()
	self.m_noSpr:setVisible(false)
	self.m_yesSpr:setVisible(false)
	local curIdx = self.father.curIdx
	local todayIdx = NDaysQuestController.getInstance():getTodayIndex()
	local daySum = NDaysQuestController.getInstance():getDaySum()
	local isReceiveRwd = NDaysQuestController.getInstance().isReceiveRwd
	local data = NDaysQuestController.getInstance():getDataByIndex(self.index)

	local spr = nil
	if self.index >= daySum then
		-- 特殊
		spr = CCLoadSprite:call("createSprite", "new_baoxiang.png")
		self.m_titleTxt:setString(getLang("105114"))
	else
		MyPrint("data:getIcon ", data:getIcon())
		spr = CCLoadSprite:call("createSprite", data:getIcon())
		spr:setPositionY(15)
		self.m_titleTxt:setString(getLang("151132", tostring(self.index + 1)))
	end
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 120, true)
	self.m_picNode:addChild(spr)
	if self.index >= daySum and todayIdx == daySum and isReceiveRwd == false then
		local par1 = ParticleController:call("createParticle", "NDayPackage_0")
		local par2 = ParticleController:call("createParticle", "NDayPackage_1")
		local par3 = ParticleController:call("createParticle", "NDayPackage_2")
		par1:setContentSize(cc.size(1000, 1000))
		par2:setContentSize(cc.size(1000, 1000))
		par3:setContentSize(cc.size(1000, 1000))
		self.m_picNode:addChild(par1)
		self.m_picNode:addChild(par2)
		self.m_picNode:addChild(par3)
	end

	if self.index == curIdx then
		self.m_selectedSpr:setVisible(true)
	else
		self.m_selectedSpr:setVisible(false)
	end

	if todayIdx < self.index then
		self.m_lock:setVisible(true)
		CCCommonUtilsForLua:call("setSpriteGray", spr, true)
	else
		self.m_lock:setVisible(false)
	end

	if self.index < todayIdx then
		if data then
			if data:isComplete() then
				self.m_yesSpr:setVisible(true)
			else
				self.m_noSpr:setVisible(true)
			end
		else
			local isReceiveRwd = NDaysQuestController.getInstance().isReceiveRwd
			if isReceiveRwd then
				self.m_yesSpr:setVisible(true)
			end
		end
	end

end

function NDaysQuestCell:onEnter(  )
	

end

function NDaysQuestCell:onExit(  )
	
end

function NDaysQuestCell:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x, y) then
		return true
	end
	return false
end

function NDaysQuestCell:onTouchEnded( x, y )
	local dis = 10 
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis then
		return
	end
	local daySum = NDaysQuestController.getInstance():getDaySum()
	local todayIdx = NDaysQuestController.getInstance():getTodayIndex()
	if self.index >= daySum and todayIdx < self.index then
		-- 152417 活动尚未结束，暂时无法领取奖励。
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("152417"))
		return
	end
	CCSafeNotificationCenter:call("postNotification", "msg_QuestCell_touched", CCInteger:create(self.index))
end



function NDaysQuestRwdCell:ctor( data )
	self.isNormal = true
	self.data = data

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NDaysQuestRwdCell.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(node)

	local function onNodeEvent( event )
		if event == "enter" then
			-- self.touchLayer:setTouchEnabled(true)
			self:onEnter()
	    elseif event == "exit" then
			-- self.touchLayer:setTouchEnabled(false)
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

	local itemId = tostring(self.data.value.id)
	-- CCCommonUtilsForLua:call("getToolBgByColor", ei_color)
	local color = math.tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "color"))
	local colorstr = CCCommonUtilsForLua:call("getToolBgByColor", color)
	local spr = CCLoadSprite:call("createSprite", colorstr)
	self.m_bgNode:addChild(spr)
	local iconStr = CCCommonUtilsForLua:call("getPropById", itemId, "icon") .. ".png"
	spr = CCLoadSprite:call("createSprite", iconStr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
	self.m_iconNode:addChild(spr)

	self.m_numLabel:setString(CC_CMDITOA(tonumber(self.data.value.num)))
end
-- (sfs_object)
-- 					(int) type: 7
-- 					(sfs_object) value: 
-- 						(int) num: 60
-- 						(utf_string) id: 200330
					
				
-- 				(sfs_object)
-- 					(int) type: 7
-- 					(sfs_object) value: 
-- 						(int) num: 60
-- 						(utf_string) id: 200300
function NDaysQuestRwdCell.createWithMulti( data, multi )
	local ret = NDaysQuestRwdCell.new(data)
	ret.isNormal = false
	ret:setMulti(multi)
	return ret
end

function NDaysQuestRwdCell.createNormal( data )
	local ret = NDaysQuestRwdCell.new(data)
	return ret
end

function NDaysQuestRwdCell:setMulti( multi )
	self.m_numLabel:setString("")
	self.m_multiMoreLabel:setString("")
	if multi == 1 then
		self.m_numLabel:setString(CC_CMDITOA(tonumber(self.data.value.num)))
	else
		local addnum = tonumber(self.data.value.num) * (multi - 1)
		self.m_multiMoreLabel:setString(CC_CMDITOA(tonumber(self.data.value.num)) .. "+" .. CC_CMDITOA(addnum))
	end
	self.m_nameLabel:setString(getLang(CCCommonUtilsForLua:call("getPropById", tostring(self.data.value.id), "name")))
end

function NDaysQuestRwdCell:onEnter(  )
	local function onGetMsgBuqianChenggong( ref )
		MyPrint("onGetMsgBuqianChenggong")
		if self.isNormal then
			self:showAni()
		end
	end
	local handler1 = self:registerHandler(onGetMsgBuqianChenggong)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_buqian_chenggong")

	local function onGetMsgFanbeiChenggong( ref )
		MyPrint("onGetMsgFanbeiChenggong")
		if self.isNormal == false then
			self:showAni()
		end
	end
	local handler1 = self:registerHandler(onGetMsgFanbeiChenggong)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_fanbei_chenggong")


end

function NDaysQuestRwdCell:onExit(  )
	-- body
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_buqian_chenggong")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_fanbei_chenggong")

end

function NDaysQuestRwdCell:showAni(  )
	self:setScale(1)
	self:stopAllActions()
	self:runAction(cc.Sequence:create(cc.ScaleTo:create(0.3, 1.1), cc.ScaleTo:create(0.3, 1)))
end

function NDaysQuestRwdCell:onTouchBegan( x, y )
	
end

function NDaysQuestRwdCell:onTouchEnded( x, y )
end



function NDaysQuestBuqianCell:ctor( index )
	self.index = index

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NDaysQuestBuqianCell.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(node)

	self:setContentSize(cc.size(600, 80))
	self:setAnchorPoint(cc.p(0, 1))
	node:setPosition(cc.p(0, 80))

	-- 151132    第{0}天
	self.m_label:setString(getLang("151132", tostring(index + 1)))

	-- 152326	立即补签
	CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("152326"))
end

function NDaysQuestBuqianCell:onClickBtn(  )
	MyPrint("NDaysQuestBuqianCell:onClickBtn")
	local tinfo = ToolController:call("getToolInfoForLua", 211581)
	if nil == tinfo then
		return
	end
	if tinfo:call("getCNT") <= 0 then
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	  	PopupViewController:call("addPopupView", ItemGetMethodView:create(211581))
		return
	end
	MyPrint("NDaysQuestController.getInstance():startOperateIdxInfo(self.index)")
	NDaysQuestController.getInstance():startOperateIdxInfo(self.index)
	self.m_btn:setEnabled(false)
end

return NDaysQuestView
