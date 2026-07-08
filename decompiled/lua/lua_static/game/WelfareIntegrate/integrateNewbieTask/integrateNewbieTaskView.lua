-- 开启界面实时刷新，但是有缓存 by wwb
--服务端一次性发送所有的数据，如没发的就是未开启，点击提示下就可以
--服务端发送的最后一个是当前激活状态的
--当前周高亮显示，前面的过期周活动也可以点击，但只是显示用,不可做具体操作
--文档 docs/运营文档/谭资文档/活动OL - 三周年活动面板.谭资

--派生
local integrateNewbieTaskView = class("integrateNewbieTaskView", function (  )
    return cc.Layer:create()
	end)

local NewbieTaskTab = class("NewbieTaskTab", function (  )
	return cc.TableViewCell:create()
	end)

local NewbieTaskTask = class("NewbieTaskTask", function (  )
	return cc.TableViewCell:create()
	end)

local NewbieTaskReward = class("NewbieTaskReward", function (  )
	return cc.TableViewCell:create()
	end)

function integrateNewbieTaskView:create(viewSize)
    local view = integrateNewbieTaskView.new()
    Drequire("game.WelfareIntegrate.integrateNewbieTask.integrateNewbieTaskView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

--构造
function integrateNewbieTaskView:ctor( )
	Drequire('game.newbieTask.NewbieTaskController')
	self.ctl = NewbieTaskController.getInstance()
	self.m_tableViewTask = nil
	self.curSel = 1 --1～5天
end

--初始化
function integrateNewbieTaskView:initView( )
	dump("integrateNewbieTaskView:initView+++")
	CCLoadSprite:call("loadDynamicResourceByName", "activity_ad")
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityIcon")
	CCLoadSprite:call("loadDynamicResourceByName", "ItemIcon")

	local dateLabel = IFHyperlinkText:call("create",getLang('176027'),cc.size(380,0), false, false)
	local parent = self.ui.m_descTxt:getParent()
	parent:addChild(dateLabel)
	local x , y = self.ui.m_descTxt:getPosition()
	dateLabel:setPosition(cc.p(x,y))
	dateLabel:setAnchorPoint(cc.p(0,1))
	
	self:initForPostMessage()
	self:createTabs()

	-- set 1st tab selected
	CCSafeNotificationCenter:call("postNotification", "NewbieTaskTab_change")
	
	--CCSafeNotificationCenter:call("postNotification", "rank_group_select_change")
	-- GameController:call("getInstance"):call("showWaitInterface", self.m_particleNode11)
	
	local function numberOfGridsInCell( tab )
		return 1
	end

	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = numberOfGridsInCell
    delegate.gridSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
   
    local list_size  = self.ui.m_listNode:getContentSize()
    MyPrint("list_size222",list_size.width, " h ",list_size.height)
	self.m_tableViewTask = require("game.utility.TableViewMultiCol").new(CCSize(list_size.width,list_size.height))
	self.m_tableViewTask:setDelegate(delegate)

	self.m_tableViewTask:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableViewTask:setVerticalFillOrder(kCCTableViewFillTopDown)
	
	self.m_tableViewTask:setSwallowsTouches(true)
	self.ui.m_listNode:addChild(self.m_tableViewTask)
	self.m_tableViewTask:setPosition(cc.p(0, 0))
	self.m_tableViewTask:setAnchorPoint(cc.p(0,0))

	local tlayer = cc.Layer:create()
	self.touchlayer = tlayer
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			
		else
			self:onTouchEnded(x, y)
		end
	end
	self:addChild(tlayer)
	tlayer:setTouchEnabled(true)
	tlayer:setSwallowsTouches(false)
	tlayer:registerScriptTouchHandler(touchHandle)
	return true
end

function integrateNewbieTaskView:onTouchBegan(x, y)
	-- return true
end

function integrateNewbieTaskView:onTouchEnded(x, y)
	MyPrint("integrateNewbieTaskView:onTouchEnded")
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
end

function integrateNewbieTaskView:selectDay(curSel)
	self.curSel = curSel
	self:reloadTaskTable()
	self.ui.m_finishedNumLabel:setString(getLang('176035', self.ctl.finishedTaskNum, self.ctl:getTotalTaskNum()))
end

--创建下边的任务控件
function integrateNewbieTaskView:reloadTaskTable()
	self.m_tableViewTask:reloadData()
end

--创建最上边的周年控件
function integrateNewbieTaskView:createTabs()
	self.m_scrollView = cc.ScrollView:create()
    self.m_scrollView:setViewSize(self.ui.m_btnListNode:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_scrollView:setAnchorPoint(cc.p(0, 0))
    self.m_scrollView:setClippingToBounds(false)
    self.m_scrollView:setSwallowsTouches(true)
	
	self.ui.m_btnListNode:addChild(self.m_scrollView)

	self.topTableView = {}
	local width = 0
	for i = 1, self.ctl.numDay, 1 do
		local cell = NewbieTaskTab.new(i, self)
		self.m_scrollView:addChild(cell)
		cell:setPositionX(width)
		width = width+cell.m_selectSp:getContentSize().width
		self.topTableView[i] = cell
	end

	self.m_scrollView:setContentSize(cc.size(width, self.ui.m_btnListNode:getContentSize().height))
end

function integrateNewbieTaskView:initForPostMessage(params)
	-- local function onNodeEvent(event)
	-- 	if event == "enter" then
	-- 		self:onEnter()
	-- 	elseif event == "exit" then
	-- 		self:onExit()
	-- 	end
	-- end
 --  	self:registerScriptHandler(onNodeEvent)
end

function integrateNewbieTaskView:onEnter(  )
	MyPrint('integrateNewbieTaskView:onEnter')
	
	-- self:setTitleName(_lang("176026"))

	local sf = CCLoadSprite:call("getSF", "57210_ad1.png")
	if sf then
		local sp = CCLoadSprite:call("createSprite", "57210_ad1.png")
		self.ui.m_adNode:addChild(sp)
	end

	local function onRefreshData( )
	    --刷新最顶部N天按钮状态
		for i = 1, self.ctl.numDay, 1 do
			self.topTableView[i]:reset()
		end
	 	self:selectDay(1)
	end
	local handler = self:registerHandler(onRefreshData)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "NewbieTaskView:refresh")

 	onRefreshData()

	local function onGetRwdDetailBack( ref )
        -- self.ctl:getRewardDetailBack(ref)
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")

	local function onTouchRewardBegan (ref)
		ref = tolua.cast(ref, "CCString")
		local itemId = ref:getCString()
        local nameId = CCCommonUtilsForLua:getPropById(itemId, "name")
        local descId = CCCommonUtilsForLua:getPropById(itemId, "description")
        MyPrint('itemId name desc', itemId, getLang(nameId), getLang(descId))
	    self.descNode = CommonItemDescNode:call("create", getLang(nameId), getLang(descId), false)
	    self.ui.m_topLayer:addChild(self.descNode)
	    self.descNode:setPositionX(320)
	    self.descNode:setPositionY(self.ui.m_topLayer:getContentSize().height * 0.5)
	end
	local handlerTouchRewardBegan = self:registerHandler(onTouchRewardBegan)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerTouchRewardBegan, "NewbieTaskView:touchRewardBegan")

	local function onTouchRewardEnded ()
		if self.descNode then
			self.descNode:removeFromParent()
		end
		self.descNode = nil
	end
	local handlerTouchRewardEnded = self:registerHandler(onTouchRewardEnded)
	CCSafeNotificationCenter:registerScriptObserver(self, handlerTouchRewardEnded, "NewbieTaskView:touchRewardEnded")

	self:scheduleLogic()
	self.scheduleEntry = self:getScheduler():scheduleScriptFunc(function (  )
        self:scheduleLogic()
    end, 1.0, false)
    MyPrint('NewbieTaskView:onEnter self.scheduleEntry', self.scheduleEntry)

end

function integrateNewbieTaskView:onExit(  )
	MyPrint('integrateNewbieTaskView:onExit')
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NewbieTaskView:refresh")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NewbieTaskView:touchRewardBegan")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NewbieTaskView:touchRewardEnded")

	self:getScheduler():unscheduleScriptEntry(self.scheduleEntry)
end

function integrateNewbieTaskView:scheduleLogic(  )
	MyPrint('integrateNewbieTaskView:scheduleLogic')
	local now = getWorldTime()
	local left = self.ctl.endTime - now
	if left > 0 then
		local d = math.floor(left / 86400)
		local ds = left - d * 86400
		local h = math.floor(ds / 3600)
		local hs = ds - h * 3600
		local m = math.floor(hs / 60)
		local s = hs - m * 60
		self.ui.m_labelCd:setString(getLang('176029', d, string.format('%02d', h), string.format('%02d', m), string.format('%02d', s)))
		-- self.ui.m_labelCd:setString(format_time(left))
	else
		self.ui.m_labelCd:setString(_lang('176075'))
	end
end

--tabview  callback {
function integrateNewbieTaskView:cellSizeForTable( view, idx )
	if idx == nil then 
		return 0,0
	end
	return 640, 150
end

function integrateNewbieTaskView:tableCellAtIndex( view, idx )
	MyPrint("integrateNewbieTaskView:tableCellAtIndex", idx)
	idx = idx + 1
	local tasks = self.ctl.taskDataArr[self.curSel].tasks
	if idx > #tasks then
		MyPrint("XYLUA: LenError",idx, #tasks)
	 	return nil
	end
	
	local cell = view:dequeueGrid()
	if cell ~= nil then
		cell:setData(tasks[idx])
	 else
	 	cell = NewbieTaskTask.create(tasks[idx])
	 end

	return cell
end

function integrateNewbieTaskView:numberOfCellsInTableView(view)
	if not self.ctl.taskDataArr[self.curSel] then
		return 0
	end
	local curTaskData = self.ctl.taskDataArr[self.curSel].tasks
	return #curTaskData
end

function integrateNewbieTaskView:onClickHelp( )
    local view = TipsView:call("create", getLang("176073"), 0)
    PopupViewController:addPopupView(view)
end

----------------------------------------------------------------

function NewbieTaskTab:ctor(dayIdx, father)
	self.dayIdx = dayIdx
	self.father = father
	
	self.ctl = NewbieTaskController.getInstance()

	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "NewbieTaskTab"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)

	local tlayer = cc.Layer:create()
	self.touchlayer = tlayer
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			
		else
			self:onTouchEnded(x, y)
		end
	end

	self:addChild(tlayer)
	tlayer:setTouchEnabled(true)
	tlayer:setSwallowsTouches(false)
	tlayer:registerScriptTouchHandler(touchHandle)

	self:addChild(node)

	self:setContentSize(node:getContentSize())
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	
	self:registerScriptHandler(onNodeEvent)

	self.m_dayLabel:setString(getLang(tostring(176029 + self.dayIdx))) -- 第X天
	
	self:reset()
end

function NewbieTaskTab:reset()
	MyPrint('NewbieTaskTab:reset')
	-- dump(self.ctl.taskDataArr, 'self.ctl.taskDataArr')
	local selected = self.father.curSel == self.dayIdx
	self.m_selectSp:setVisible(selected)
	self.m_unselectSp:setVisible(not selected)

	--state active=已激活）、no=未开启
	local isOpen = self.ctl:isOpen(self.dayIdx)
	self.m_lockSp:setVisible(not isOpen)
end

function NewbieTaskTab:onEnter()
	local function onIconCellTouched(ref)
		self:reset()
	end
	local handler = self:registerHandler(onIconCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "NewbieTaskTab_change")

	self.touchlayer:setSwallowsTouches(false)
end

function NewbieTaskTab:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NewbieTaskTab_change")
end

function NewbieTaskTab:onTouchBegan(x, y)
	self.startTouchPt = cc.p(x, y)
	MyPrint("NewbieTaskTab:onTouchBegan", x, y, self.m_touchNode:getPositionX(), self.m_touchNode:getPositionY(), self.m_touchNode:getContentSize().width, self.m_touchNode:getContentSize().height)
	if isTouchInside(self.m_touchNode, x ,y) then
		return true
	end

	return false
end

function NewbieTaskTab:onTouchEnded(x, y)
	MyPrint("NewbieTaskTab:onTouchEnded")
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
	if self.father.curSel == self.dayIdx then
		return
	end

	--网络数据还没到
 	if not self.ctl.taskDataArr then
 		return
 	end

	--选择尚未开启的，提示下就可以了
	if not self.ctl:isOpen(self.dayIdx) then
		--164560=功能暂未开启
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("164560"))
		return
	end

	--切换天数据
	self.father:selectDay(self.dayIdx)
	 
	CCSafeNotificationCenter:call("postNotification", "NewbieTaskTab_change")
end

------------------------------------------

function NewbieTaskTask.create (taskData)
	local view = NewbieTaskTask.new()
    Drequire("game.newbieTask.NewbieTaskTask_ui"):create(view, 0)
    if view:initView(taskData) then
        return view
    end
  	return nil
end

function NewbieTaskTask:ctor ()
	self.ctl = NewbieTaskController.getInstance()

    MyPrint("NewbieTaskTask taskId", self.taskId)

	-- local proxy = cc.CCBProxy:create()
	-- local ccbiUrl = "NewbieTaskTask"
	-- local node = CCBReaderLoad(ccbiUrl, proxy, self)

	local tlayer = cc.Layer:create()
	self.touchlayer = tlayer
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			
		else
			self:onTouchEnded(x, y)
		end
	end

	self:addChild(tlayer)
	tlayer:setTouchEnabled(true)
	tlayer:setSwallowsTouches(false)
	tlayer:registerScriptTouchHandler(touchHandle)

	-- self:addChild(node)

	-- self:setContentSize(node:getContentSize())
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	
	self:registerScriptHandler(onNodeEvent)
end

function NewbieTaskTask:initView (taskData)
	self:setData(taskData)
	return true
end

function NewbieTaskTask:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateNewbieTask"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function NewbieTaskTask:onEnter()
	local function onGetRwdDetailBack( ref )
        self:onRewardDetailBack(ref)
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")

	local function onClaimed (ref)
		local taskId = tostring(ref:getValue())
		MyPrint('onClaimed', taskId, self.taskId)
		if taskId ~= self.taskId then
			return
		end
		self:refreshButton(self.ctl:getDataByTaskId(taskId))
		self:pushUpdateTipCountMsg()
	end
	local handler = self:registerHandler(onClaimed)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "NewbieTask.claimed")

	self.touchlayer:setSwallowsTouches(false)
end

function NewbieTaskTask:onRewardDetailBack(ref)
	if not ref then 
		return
	end
	local rwdId = ref:getCString()	
	if rwdId == "" then
		MyPrint("reward id is lost ")
		return
	end

	if rwdId ~= self.rewardId then return end
	
	local rwd = GlobalData:call("getCachedRewardData", rwdId)
	local m_rwdData = arrayToLuaTable(rwd)
	dump(m_rwdData, "NewbieTaskTask:onRewardDetailBack")
	self:refreshRewardList(m_rwdData)
	-- dump(self.rewardDict,"self.rewardDict")
end

function NewbieTaskTask:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "NewbieTaskTask_change")
end

function NewbieTaskTask:setData(data)
	self.data = data
	self.taskId = data.task_id
    local group = LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", "newplayer")
    local cfgs = dictToLuaTable(group)
    self.cfg = cfgs[tostring(self.taskId)]
    dump(self.cfg, 'NewbieTaskTask:ctor cfg')
	self.rewardId = self.cfg.reward

	self.ui.m_titleLabel:setString(getLang(self.cfg.name, self.cfg.target))
	self.ui.m_progressLabel:setString(getLang("176035", data.finish_num, data.target_num))

	self:refreshButton(data)
	
	self:refreshRewardList()
end

function NewbieTaskTask:refreshButton(data)
	dump(data, 'NewbieTaskTask:refreshButton')
	local btnTitle = getLang("176037") -- 前往
	self.ui.m_rwdBtn:setEnabled(true)
    local btn = ccui.Button:create("a_null.png", "a_null.png")
	MyPrint('type m_rwdBtn', type(self.ui.m_rwdBtn), type(btn))
	btn:setPropagateTouchEvents(true)
	if data.claimed then
		btnTitle = getLang("176038") -- 已领取
		self.ui.m_rwdBtn:setEnabled(false)
	elseif data.finish_num >= data.target_num then
		btnTitle = getLang("176036") -- 领取奖励
	end
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, btnTitle)
end

function NewbieTaskTask:refreshRewardList(reward)
	-- NewbieTaskTask is part of TableView, might have old children that might be a lot
	if self.m_scrollView then
		self.m_scrollView:removeFromParent()
	end
	-- reward list
	self.m_scrollView = cc.ScrollView:create()
    self.m_scrollView:setViewSize(self.ui.m_rewardListNode:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_scrollView:setAnchorPoint(cc.p(0, 0))
    self.m_scrollView:setClippingToBounds(true)
    self.m_scrollView:setSwallowsTouches(true)
	
	self.ui.m_rewardListNode:addChild(self.m_scrollView)

	if not reward then
	    local group = LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", "newplayer")
	    local cfgs = dictToLuaTable(group)
	    local cfg = cfgs[tostring(self.taskId)]
		local rewardId = cfg.reward

		local rwd = GlobalData:call("getCachedRewardData", rewardId)
		reward = arrayToLuaTable(rwd)
		if not reward or 0 == #reward then
			return
		end
	end
	-- dump(self.ctl.rewardDict, 'NewbieTaskTask:refreshRewardList')
	dump(reward, 'NewbieTaskTask:refreshRewardList')
	if not reward then return end
	local n = 0
	local cellWidth = 0
	for k, v in pairs(reward) do
		local cell = NewbieTaskReward.new(v)
		self.m_scrollView:addChild(cell)
		cellWidth = cell.m_bgSp:getContentSize().width
		local offsetX = cellWidth * (n * 1.1 + 0.7)
		cell:setPosition(offsetX, self.ui.m_rewardListNode:getContentSize().height * 0.5)
		n = n + 1
	end

	self.m_scrollView:setContentSize(cc.size(cellWidth * (n+0.8), self.ui.m_rewardListNode:getContentSize().height))
end

function NewbieTaskTask:onTouchBegan(x, y)
	--MyPrint("AllianceBossRankView_TopCell:onTouchBegan")
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.ui.m_touchNode, x ,y) then
		return true
	end

	return false
end

function NewbieTaskTask:onTouchEnded(x, y)
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end

	--CCSafeNotificationCenter:call("postNotification", "NewbieTaskTask_change")
end

function NewbieTaskTask:onClickRwdBtn()
	MyPrint("NewbieTaskTask:onClickRwdBtn")
	if self.data.finish_num >= self.data.target_num then
		self.ctl:claimReward(self.taskId)
	else
		PopupViewController:call("removeAllPopupView")
		CCCommonUtilsForLua.jumpToTarget(self.cfg.gotype, self.cfg.go)
	end
end

-------------------------------------------

function NewbieTaskReward:ctor(data)
	MyPrint("NewbieTaskReward:ctor")
	dump(data, "data")
	
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NewbieTaskReward"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    self:setData(data)
end

function NewbieTaskReward:setData(data)
	dump(data, "NewbieTaskReward:setData")
	if nil == data then
		return
	end
	self.m_iconNode:removeAllChildren()
	self.m_numLabel:setString("")

	local t = tonumber(data.type)
	if t == 7 or t == 14 then
		-- 道具 装备
		local value = data.value
	    if nil ~= value then
	    	self.itemId = tostring(value.id)

		    local itemData = {
			    type = 0,
			    itemId = self.itemId,
			    num = value.num
		    }
		    local icon_node = CCNode:create()
		    local iconSize = 80
			local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
		    LibaoCommonFunc.createItemInfoShow(itemData, icon_node, iconSize, nil, nil, nil, true)
		    self.m_numLabel:getParent():addChild(icon_node)

		    if nil ~= value.num then
		    	self.m_numLabel:setString(tostring(value.num))
		    	self.m_numLabel:setLocalZOrder(icon_node:getLocalZOrder() + 1)
		    end
	    end
	end

end

return integrateNewbieTaskView