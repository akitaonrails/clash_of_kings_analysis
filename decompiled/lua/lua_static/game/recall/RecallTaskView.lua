require("game.CommonPopup.ActivityDetailBase")

RecallTaskView = class("RecallTaskView", ActivityDetailBase)
RecallTaskCell = class("RecallTaskCell", function (  )
	return cc.TableViewCell:create()
end)


function RecallTaskView.create( id )
	local ret = RecallTaskView.new(id)
	if ret:initSelf() == false then
		ret = nil
	end
	return ret
end

function RecallTaskView:ctor( id )
	ActivityDetailBase.ctor(self, id)
end

function RecallTaskView:initSelf(  )
	
	MyPrint("RecallTaskView:initSelf")

	local obj = self:getObj()
	if nil == obj then
		return false
	end

	local mainCityLv = FunBuildController:call("getMainCityLv")
	if mainCityLv < 16 then
		-- 103869    您需要城堡等级达到lv.{0}才能参加此项活动！
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("103869", "16"))
		return false
	end

	CCLoadSprite:call("loadDynamicResourceByName", "activity_res")

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ActivityRecallTaskView"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	RecallController.getInstance():startGetTaskData()

	self.m_proNode:setVisible(false)

	self.data = {}

	return true
end

function RecallTaskView:onEnter(  )
	local function onRecallTaskDataBack( ref )
        MyPrint("onRecallTaskDataBack")
        self:initView()
    end
    local handler = self:registerHandler(onRecallTaskDataBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg_recall_task_data_back")

    local function onRwdBack( ref )
    	MyPrint("onRwdBack")
    	self:refreshMiddle()
    	self:refreshList()
    end
    local handler = self:registerHandler(onRwdBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg_recall_task_rwd_back")
end

function RecallTaskView:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_recall_task_data_back")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_recall_task_rwd_back")
	
end

function RecallTaskView:initView(  )
	local controller = RecallController.getInstance()

	if controller.isSpecialTask == true then
		self.m_proNode:setVisible(true)
		self.m_desLabel:setString("")
		-- 152261    完成所有任务可获得以下奖励：
		local str = getLang("152261")
		local gear2 = CCCommonUtilsForLua:call("getPropById", self.m_id, "gear2")
		gear2 = string.split(gear2, "|")
		local t = {}
		for i=1,#gear2 do
			local v = gear2[i]
			v = string.split(v, ";")
			if #v == 2 then
				str = str .. "\n" .. getLang(v[1], v[2])
			end 
		end
		self.m_buffLabel:setString(str)
		self:refreshMiddle()
	else
		self.m_proNode:setVisible(false)
		self.m_desLabel:setString(getLang(CCCommonUtilsForLua:call("getPropById", self.m_id, "story")))
		self.m_listNode2:setContentSize(cc.size(self.m_listNode2:getContentSize().width, self.m_desLabel:getPositionY() - self.m_listNode2:getPositionY() - self.m_desLabel:getContentSize().height - 5))
	end

	self:refreshData()

	local node = self.m_listNode1
	if controller.isSpecialTask == false then
		node = self.m_listNode2 
	end

	self.m_tableView1 = cc.TableView:create(node:getContentSize())
	self.m_tableView1:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView1:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView1:setDelegate()
	self.m_tableView1:setAnchorPoint(cc.p(0, 0))
	node:addChild(self.m_tableView1)

	local function cellSizeForTable( view, idx )
		return self:cellSizeForTable(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tableView1:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView1:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView1:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

	self.m_tableView1:reloadData()
	self.m_tableView1:setContentOffset(cc.p(0, node:getContentSize().height - self.m_tableView1:getContentSize().height))


end

function RecallTaskView:refreshMiddle(  )
	local controller = RecallController.getInstance()
	if controller.isSpecialTask then
		local now = RecallController.getInstance():getReceiveTaskCnt()
		MyPrint("now  ", now)
		local total = RecallController.getInstance():getTaskNeedFinishCntToGetBuff()
		if total == 0 then
			self.m_proNode:setVisible(false)
			return
		end
		self.m_proNode:setVisible(true)
		local pro = now / total
		pro = math.min(1, pro)
		pro = math.max(0, pro)
		self.m_progress:setScaleX(pro)
		self.m_progressText:setString(CC_CMDITOA(now) .. "/" .. CC_CMDITOA(total))
	end
end

function RecallTaskView:refreshList(  )
	self:refreshData()
	if nil ~= self.m_tableView1 then
		local off = self.m_tableView1:getContentOffset()
		self.m_tableView1:reloadData()
		self.m_tableView1:setContentOffset(off)
	end
end

function RecallTaskView:refreshData(  )
	self.data = RecallController.getInstance():getSortedTaskIds()
end

function RecallTaskView:cellSizeForTable( view, idx )
	return 538, 95
end

function RecallTaskView:tableCellAtIndex( view, idx )
	idx = idx+1
    if idx > self:numberOfCellsInTableView(view) then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.data[idx])
    else
        cell = RecallTaskCell.new(self.data[idx])
    end
    local controller = RecallController.getInstance()
    local node = self.m_listNode1
	if controller.isSpecialTask == false then
		node = self.m_listNode2 
	end
    cell:setBoundNode(node)
    return cell
end

function RecallTaskView:numberOfCellsInTableView( view )
	return #self.data
end








function RecallTaskCell:ctor( id )
	self.id = id
	self.boundNode = nil
	self.isInRwding = false

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ActivityRecallTaskCell"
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

	self:setData(id)
end

function RecallTaskCell:setData( id )
	self.id = id
	self.isInRwding = false

	self.m_greyBtn:setVisible(false)
	self.m_greenBtn:setVisible(false)

	local iconStr = CCCommonUtilsForLua:call("getPropById", self.id, "icon")
	iconStr = iconStr .. ".png"
	local spr = CCLoadSprite:call("createSprite", iconStr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
	self.m_iconNode:removeAllChildren()
	self.m_iconNode:addChild(spr)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 80, true)

	local target = CCCommonUtilsForLua:call("getPropById", self.id, "target")
	local num = CCCommonUtilsForLua:call("getPropById", self.id, "num")
	local str = getLang(target, num)
	self.m_desLabel:setString(str)

	local data = RecallController.getInstance():getTaskDataById(self.id)
	if nil == data then
		return
	end

	local total = tonumber(data.target_num)
	if total == 0 then
		total = 1
	end
	local now = tonumber(data.num)
	local pro = now / total
	pro = math.min(1, pro)
	pro = math.max(0, pro)

	self.m_progress:setScaleX(pro)
	self.m_progressText:setString(CC_CMDITOA(now) .. "/" .. CC_CMDITOA(total))

	if now >= total then
		if tonumber(data.receive) == 0 then
			self.m_greenBtn:setVisible(true)
			-- 107516=领奖
			self.m_btnLabel:setString(getLang("107516"))
		else
			-- 140238=已领取
			self.m_greyBtn:setVisible(true)
			self.m_btnLabel:setString(getLang("140238"))
		end
	else
		local goType = CCCommonUtilsForLua:call("getPropById", self.id, "gotype")
		if goType == "" then
			self.m_greyBtn:setVisible(true)
			-- 107516=领奖
			self.m_btnLabel:setString(getLang("107516"))
		else
			self.m_greenBtn:setVisible(true)
			self.m_btnLabel:setString(getLang(CCCommonUtilsForLua:call("getPropById", self.id, "tips_target")))
		end
	end
		
end

function RecallTaskCell:onTouchBegan( x, y )
	MyPrint("RecallTaskCell:onTouchBegan")
	self.startTouchPt = cc.p(x, y)
	if nil == self.boundNode or isTouchInside(self.boundNode, x, y) == false then
		return false
	end

	if isTouchInside(self.m_touchNode, x, y) then
		return true
	end

	if isTouchInside(self.m_btnTouchNode, x, y) then
		return true
	end

	return false
end

function RecallTaskCell:onTouchEnded( x, y )
	MyPrint("RecallTaskCell:onTouchEnded")
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end

	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis then
		return
	end

	local data = RecallController.getInstance():getTaskDataById(self.id)
	if nil == data then
		return
	end

	if isTouchInside(self.m_touchNode, x, y) then
		local rwd = data.reward or {}
		-- 103702=奖励
	    require("game.CommonPopup.RewardShowView")
		local view = RewardShowView.create(rwd, getLang("103702"))
		PopupViewController:call("addPopupView", view)
		return
	end

	if isTouchInside(self.m_btnTouchNode, x, y) then
		if self.isInRwding == true then
			return
		end
		if tonumber(data.num) >= tonumber(data.target_num) then
			if tonumber(data.receive) == 0 then
				RecallController.getInstance():startRwdTask(self.id)
				self.isInRwding = true
			end
		else
			local goType = CCCommonUtilsForLua:call("getPropById", self.id, "gotype")
			if goType == "" then
				return
			end
			goType = tonumber(goType)
			local go = CCCommonUtilsForLua:call("getPropById", self.id, "go")
			if go == "" then
				go = "0"
			end
			PopupViewController:call("removeAllPopupView")
			CCCommonUtilsForLua.jumpToTarget(goType, go)
		end
	end
end

function RecallTaskCell:setBoundNode( node )
	self.boundNode = node
end
