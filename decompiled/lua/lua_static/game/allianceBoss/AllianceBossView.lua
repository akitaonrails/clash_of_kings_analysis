local AllianceBossView = class("AllianceBossView", function (  )
	return PopupBaseView:call("create")
end)

local AllianceBossIconCell = class("AllianceBossIconCell", function (  )
	return cc.TableViewCell:create()
end)

local AllianceBossCell = class("AllianceBossCell", function (  )
	return cc.TableViewCell:create()
end)

require("game.allianceBoss.AllianceBossController")

function AllianceBossView:ctor(  )
	-- body
	self.groupData = {}
	self.curGroupId = ""
	self.curBossData = {}

end

function AllianceBossView.create(  )
	local ret = AllianceBossView.new()
	if ret:initView() ~= true then
		ret = nil
	end
	return ret
end

function AllianceBossView:onRankButtonClick(   )
-- add by sxyAllianceBossTopRankView
    MyPrint("test btn down b")

   PopupViewController:call("addPopupInView", myRequire("game.allianceBoss.AllianceBossRankView").create(self.curGroupId))
MyPrint("test btn down e")
end

function AllianceBossView:initView(  )
    if FunOpenController:isUnlock("alliance_gate", true) == false then
        return false
    end
	self:init(true, 0)
	self:setHDPanelFlag(true)

	if DynamicResourceController2:call("checkDynamicResource", "alliance_boss") == false
		or DynamicResourceController2:call("checkDynamicResource", "dragonCave") == false
	 then
		-- E100091=领主大人，资源下载中，请稍后尝试操作。
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
		-- return false
	end
    CCLoadSprite:call("doResourceByCommonIndex", 310, true)
	CCLoadSprite:call("loadDynamicResourceByName", "alliance_boss")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")

	local winsize = cc.Director:getInstance():getIFWinSize()
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "AllianceBossView"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
    	MyPrint("nil == node !!!")
        return false
    end
    self:setContentSize(node:getContentSize())

    local dh = winsize.height - 852
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	dh = winsize.height - 2048
    	dh = dh / 2.4
    end
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
  		-- dh = dh - Cocos_iPhoneXBottomSpace
  		self.m_belowNode:setPositionY(Cocos_iPhoneXBottomSpace)
  		self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height - Cocos_iPhoneXBottomSpace))
	end

    -- self.m_belowNode:setPositionY(-dh)
    -- local nowsize = self.m_leftSide:getContentSize()
    -- self.m_leftSide:setPreferredSize(cc.size(nowsize.width, nowsize.height + dh))
    -- self.m_rightSide:setPreferredSize(cc.size(nowsize.width, nowsize.height + dh))
    -- self.m_leftSide:setContentSize(cc.size(nowsize.width, nowsize.height + dh))
    -- self.m_rightSide:setContentSize(cc.size(nowsize.width, nowsize.height + dh))
    -- self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height + dh))


    self:addChild(node)

    local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)


  	self.m_allIconNode:removeAllChildren()
  	local itemId = AllianceBossController.getInstance():getDonateItemId()
  	local iconStr = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "icon") .. ".png"
  	local spr = CCLoadSprite:call("createSprite", iconStr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
  	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 30, true)
  	self.m_allIconNode:addChild(spr)

  	self.m_btnIconNode:removeAllChildren()
  	local itemId = AllianceBossController.getInstance():getDonateItemId()
  	local iconStr = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "icon") .. ".png"
  	local spr = CCLoadSprite:call("createSprite", iconStr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
  	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 30, true)
  	self.m_btnIconNode:addChild(spr)

  	if CCCommonUtilsForLua:isFunOpenByKey("alliance_boss_new") then
  		self.m_tip:setVisible(true)
	else
		self.m_tip:setVisible(false)
  	end

  	-- 2910515=捐献碎片
  	self.m_btnLabel:setString(getLang("2910515"))

  	self:initData()

	self.m_tableView1 = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_tableView1:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView1:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView1:setDelegate()
	self.m_tableView1:setAnchorPoint(cc.p(0, 0))
	self.m_tableView1:setSwallowsTouches(true)
	self.m_listNode:addChild(self.m_tableView1)

	local function cellSizeForTableBottom( view, idx )
		return self:cellSizeForTableBottom(view, idx)
	end

	local function tableCellAtIndexBottom( view, idx )
		return self:tableCellAtIndexBottom(view, idx)
	end

	local function numberOfCellsInTableViewBottom( view )
		return self:numberOfCellsInTableViewBottom(view)
	end

	self.m_tableView1:registerScriptHandler(cellSizeForTableBottom,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView1:registerScriptHandler(tableCellAtIndexBottom,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView1:registerScriptHandler(numberOfCellsInTableViewBottom,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)



	self.m_tableView2 = cc.TableView:create(self.m_iconListNode:getContentSize())
	self.m_tableView2:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView2:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView2:setDelegate()
	self.m_tableView2:setAnchorPoint(cc.p(0, 0))
	self.m_tableView2:setSwallowsTouches(true)
	self.m_iconListNode:addChild(self.m_tableView2)

	local function cellSizeForTable( view, idx )
		return self:cellSizeForTable(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tableView2:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView2:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView2:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

	self:refreshView()		

	self.m_labelCallAttack:setString(getLang("148180"))

	return true
end


function AllianceBossView:cellSizeForTableBottom( view, idx )
	-- body
	return 640, 210
end

function AllianceBossView:tableCellAtIndexBottom( view, idx )
	-- body
	idx = idx+1
    if idx > #self.curBossData then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.curBossData[idx], idx)
    else
        cell = AllianceBossCell.new(self.curBossData[idx], self, idx)
    end
    return cell
end

function AllianceBossView:numberOfCellsInTableViewBottom( view )
	-- body
	return #self.curBossData
end


function AllianceBossView:cellSizeForTable( view, idx )
	-- body
	return 190, 160
end

function AllianceBossView:tableCellAtIndex( view, idx )
	-- body
	idx = idx+1
    if idx > #self.groupData then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.groupData[idx])
    else
        cell = AllianceBossIconCell.new(self.groupData[idx], self)
    end
    return cell
end

function AllianceBossView:numberOfCellsInTableView( view )
	-- body
	return #self.groupData
end

function AllianceBossView:initData(  )
	-- body
	MyPrint("AllianceBossView:initData")
	self.groupData = AllianceBossController.getInstance():getAllBossGroupIds()
	table.sort( self.groupData, function ( id1, id2 )
		-- body
		return math.tonumber(id1) < math.tonumber(id2)
	end )
	dump(self.groupData, "self.groupData")
	if #self.groupData > 0 then
		self.curGroupId = self.groupData[1]
	end
	local found = false
	for i,v in ipairs(self.groupData) do
		local groupInfo = AllianceBossController.getInstance():getMyGroupInfoById(v)
		if found == false and groupInfo:isOpenToday() then
			found = true
			self.curGroupId = v
		end
	end
	self:refreshCurBossIds()
end

function AllianceBossView:refreshCurBossIds(  )
	-- body
	MyPrint("AllianceBossView:refreshCurBossIds")
	self.curBossData = {}
	local info = AllianceBossController.getInstance():getMyGroupInfoById(self.curGroupId)
	if nil == info then
		return
	end
	self.curBossData = info:getAllBossIds()
	dump(self.curBossData, "self.curBossData")

end

function AllianceBossView:refreshView(  )
	-- body
	self:refreshIconListView()
	self:refreshGroupNode()
	self:refreshListView()
	self:refreshDonateItemNum()
	self:refreshDonateBtnNode()
end

function AllianceBossView:refreshIconListView(  )
	-- body
	self.m_tableView2:reloadData()
end

function AllianceBossView:refreshListView(  )
	-- body
	MyPrint("AllianceBossView:refreshListView")
	self.m_tableView1:reloadData()
	self.m_tableView1:setContentOffset(cc.p(0, self.m_listNode:getContentSize().height - self.m_tableView1:getContentSize().height))
end

function AllianceBossView:refreshDonateItemNum(  )
	-- body
	self.m_allNumLabel:setString(CC_CMDITOA(AllianceBossController.getInstance().donateItemNum))
end

function AllianceBossView:refreshDonateBtnNode(  )
	-- body
	-- 2910520=挑战次数：
	self.m_putCntLabel:setString(getLang("2910520") .. tostring(AllianceBossController.getInstance().putCntToday) .. "/" .. tostring(AllianceBossController.getInstance():getCanPutCountOneDay()))


	self.m_btnNumLabel:setString("")
	local itemId = AllianceBossController.getInstance():getDonateItemId()
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	if nil == tinfo then
		return
	end
	self.m_btnNumLabel:setString(CC_CMDITOA(tinfo:call("getCNT")))

	local w = 60
	local totalw = 30 + 10 + w
	self.m_btnIconNode:setPositionX(-totalw * 0.5 + 15)
	self.m_btnNumLabel:setPositionX(-totalw * 0.5 + 30 + 10)
end

function AllianceBossView:refreshGroupNode(  )
	local groupInfo = AllianceBossController.getInstance():getMyGroupInfoById(self.curGroupId)
	if nil == groupInfo then
		return
	end
	self.m_desLabel:setString(groupInfo:getDescription())
end

function AllianceBossView:onEnter(  )
	-- body
	-- 2910535    联盟boss
	self:call("setTitleName", getLang("2910535"))
	self.m_titleTxt:setString(getLang("2910535"))
	UIComponent:call("showPopupView", 1)

	local function onRefreshData( ref )
		MyPrint("onRefreshData")
		self:refreshIconListView()
		self:refreshListView()
		self:refreshDonateItemNum()
		self:refreshDonateBtnNode()
        self.m_nodeCallattack:setVisible(AllianceBossController.getInstance().callAttackLeftTime ~= nil)

	end
	local handler = self:registerHandler(onRefreshData)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "notify_allianceboss_groupinfo_back")

	local function onIconCellTouched( ref )
		self:refreshCurBossIds()
		self:refreshGroupNode()
		self:refreshListView()
	
		
	end
	local handler = self:registerHandler(onIconCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "allianceboss_iconcell_touched")

	
	local function onDonateBack( ref )
		MyPrint("onDonateBack")
		self:refreshDonateItemNum()
		self:refreshDonateBtnNode()
	end
	local handler = self:registerHandler(onDonateBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "allianceboss_donate_back")

	-- 修改批量捐献面板
	local function onDonateSelectedBack( ref )
		MyPrint("onDonateSelectedBack")
		self:onDonateSelectedBack(ref)
	end
	local handler = self:registerHandler(onDonateSelectedBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "allianceboss_donate_selected_back")

	AllianceBossController.getInstance():startGetGroupInfo()

	registerScriptObserver(self, self.onEventRefreshCallAttack, "MSG_AllianceBossCallAttackCmd")
	if not self.m_entryId and AllianceBossController.getInstance().callAttackLeftTime then
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:callAttackCountDown(dt) end, 1, false)
		self:callAttackCountDown(0)
	end


end

function AllianceBossView:onDonateSelectedBack( ref )
	local tbl = dictToLuaTable(ref)
    if tbl.selectedNum then
	    dump(tbl, "AllianceBossView:onDonateSelectedBack")
	    local num = tonumber(tbl.selectedNum)
		AllianceBossController.getInstance():startBossDonate(num)
	end
end

function AllianceBossView:onExit(  )
	-- body
	CCSafeNotificationCenter:unregisterScriptObserver(self, "notify_allianceboss_groupinfo_back")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "allianceboss_iconcell_touched")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "allianceboss_donate_back")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "allianceboss_donate_selected_back")
	unregisterScriptObserver(self, "MSG_AllianceBossCallAttackCmd")
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end		
end

function AllianceBossView:onHelpButtonClick(  )
	-- body
	if (not isIOS()) then
		GlobalData:call("shared"):setProperty("isBind", true)
	end
	FaqHelper:call("showSingleFAQ", "45270")
end

function AllianceBossView:onDonateButtonClick(  )
	-- body
	local itemId = AllianceBossController.getInstance():getDonateItemId()
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	if nil == tinfo then
		return 
	end

	local cnt = tinfo:call("getCNT")
	if cnt <= 0 then
		-- 2910536    碎片不足
		-- CCCommonUtilsForLua:call("flyHint", "", "", getLang("2910536"))

		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        local view = ItemGetMethodView:create(itemId)
		PopupViewController:call("addPopupView", view)
		return
	end


	-- 批量捐献面板修改为ToolNumSelectView
	local ToolNumSelectView = Drequire("game.CommonPopup.ToolNumSelectView")
    
    local view = ToolNumSelectView:create(tostring(itemId), cnt, AllianceBossController.getInstance().donateItemNum, 6 , "2910537" , "151774" , true , "allianceboss_donate_selected_back" , 1)
    PopupViewController:addPopupView(view)

	-- local callBack = function ( num )
	-- 	AllianceBossController.getInstance():startBossDonate(num)
	-- end

	-- -- 2910537    请选择捐献数量
	-- local str = getLang("2910537")

	-- myRequire("game.CommonPopup.SelectLuaView")
	-- local view = SelectLuaView.create(cnt, callBack, str)
	-- PopupViewController:call("addPopupView", view)
end

function AllianceBossView:onTipClick(  )
	local view = Drequire("game.allianceBoss.AllianceBossTipView"):create()
	PopupViewController:addPopupView(view)
end

---攻击提醒
function  AllianceBossView:onClickAttackTipBtn()
  --只有r4 r5  才能有攻击提醒  
  
  AllianceBossController.getInstance():requestCallAttack()

  

end


function AllianceBossView:onEventRefreshCallAttack(tbl)
	if AllianceBossController.getInstance().callAttackLeftTime >0 then
		if not self.m_entryId then
			self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:callAttackCountDown(dt) end, 1, false)
			self:callAttackCountDown(0)
		end
	else
		if self.m_entryId then
			self:getScheduler():unscheduleScriptEntry(self.m_entryId)
			 self.m_entryId = nil
		end		

	end	

end


function AllianceBossView:callAttackCountDown(dt)	
	dump(AllianceBossController.getInstance().callAttackLeftTime,"callAttackCountDown---")

	 if  AllianceBossController.getInstance().callAttackLeftTime > 0 then
	 	self.m_labelCallAttack:setString( format_time(AllianceBossController.getInstance().callAttackLeftTime)) 
	 	AllianceBossController.getInstance().callAttackLeftTime = AllianceBossController.getInstance().callAttackLeftTime  - 1

	 else
	 	 CCCommonUtilsForLua:setButtonTitle(self.m_btnAttack, getLang("148180"))
	 	 	self.m_labelCallAttack:setString(getLang("148180")) 
	 	 if self.m_entryId then
			self:getScheduler():unscheduleScriptEntry(self.m_entryId)
			self.m_entryId = nil
		end

	 end

end


function AllianceBossIconCell:ctor( id, father )
	-- body
	self.id = id
	self.father = father

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "AllianceBossIcon"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)

	-- 101465=未开启
	self.m_noLabel:setString(getLang("101465"))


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

    local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)
  	self:setData(self.id)
end

function AllianceBossIconCell:setData( id )
	-- body
	MyPrint("AllianceBossIconCell:setData ", id)
	self.id = id
	self.m_coverSprite:setVisible(false)
	self.m_draIconNode:removeAllChildren()
	self.m_noLabel:setVisible(false)
	self.m_lightSprite:setVisible(false)
	

	local info = AllianceBossController.getInstance():getMyGroupInfoById(id)
	if nil == info then
		return
	end

	self.m_darNameLabel:setString(info:getName())

	local iconStr = info:getIconStr()
	local frame = CCLoadSprite:call("getSF", iconStr)
	if not frame then
		iconStr = "c7_dragonDefault.png"
	end
	
	local spr = CCLoadSprite:call("createSprite", iconStr)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 120, true)
	self.m_draIconNode:addChild(spr)

	MyPrint("info:isOpenToday ", info:isOpenToday())
	if info:isOpenToday() == false then
		-- 2910508=未开启
		self.m_noLabel:setVisible(true)
		self.m_coverSprite:setVisible(true)
	end

	if self.father.curGroupId == self.id then
		self.m_lightSprite:setVisible(true)
	end

end

function AllianceBossIconCell:onEnter(  )
	-- body
	local function onIconCellTouched( ref )
		self:setData(self.id)
	end
	local handler = self:registerHandler(onIconCellTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "allianceboss_iconcell_touched")

	self.touchlayer:setSwallowsTouches(false)
end

function AllianceBossIconCell:onExit(  )
	-- body
	CCSafeNotificationCenter:unregisterScriptObserver(self, "allianceboss_iconcell_touched")

end

function AllianceBossIconCell:onTouchBegan( x, y )
	-- body
	MyPrint("AllianceBossIconCell:onTouchBegan")
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x ,y) then
		return true
	end
	return false
end

function AllianceBossIconCell:onTouchEnded( x, y )
	-- body
	MyPrint("AllianceBossIconCell:onTouchEnded")
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
	if self.father.curGroupId == self.id then
		return
	end
	self.father.curGroupId = self.id
	CCSafeNotificationCenter:call("postNotification", "allianceboss_iconcell_touched")
end


function AllianceBossCell:ctor( id, father, idx )
	-- body
	self.id = id
	self.father = father
	self.isRequestingRwd = false

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "AllianceBossCell"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)

	local tlayer = cc.Layer:create()
    self.startTouchPt = cc.p(0, 0)
    self.touchlayer = tlayer
	local function touchHandle( eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	self:addChild(tlayer)
	tlayer:setTouchEnabled(true)
	tlayer:setSwallowsTouches(false)
	tlayer:registerScriptTouchHandler(touchHandle)

    self:addChild(node)

    local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)

  	local itemId = AllianceBossController.getInstance():getDonateItemId()
	local iconStr = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "icon") .. ".png"
	
  	local spr = CCLoadSprite:call("createSprite", iconStr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
  	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 30, true)
  	self.m_numIconNode:addChild(spr)

  	local info = AllianceBossController.getInstance():getMyAllianceBossInfoById(self.id)
  	-- if info then
  	-- 	self.m_numLabel:setString(CC_CMDITOA(info:getCostItemCnt()))
  	-- end

  	self:setData(self.id, idx)
end

function AllianceBossCell:setData( id, idx )
	-- body
	MyPrint("AllianceBossCell:setData ", id)
	self.id = id
	self.idx = idx
	self.isRequestingRwd = false
	local info = AllianceBossController.getInstance():getMyAllianceBossInfoById(self.id)
	if nil == info then
		return
	end
	local groupInfo = info:getMyGroupInfo()
	if  nil == groupInfo then
		return
	end

	self.m_picNode:removeAllChildren()
	local picStr = info:getPicStr()
	local frame = CCLoadSprite:call("getSF", picStr)
	if not frame then
		picStr = "Mail_caiji.png"
	end
	local spr = CCLoadSprite:call("createSprite", picStr)
	if not frame then
		spr:setScaleX(0.88)
		spr:setScaleY(0.9)
	end

	self.m_picNode:addChild(spr)

	self.m_lockSprite:setVisible(false)

	self.m_numNode:setVisible(true)
	-- self.m_Node1:setVisible(false)
	-- self.m_Node2:setVisible(false)
	-- self.m_Node3:setVisible(false)

	-- self.m_cornerNode1:setVisible(false)
	-- self.m_cornerNode2:setVisible(false)
	-- self.m_cornerNode3:setVisible(false)
	self.m_coverSprite:setVisible(false)

	local c_red = cc.RED
	local c_green = cc.c3b(0, 193, 19)
	local c_gold = cc.c3b(235, 199, 140)

	local activeId = AllianceBossController.getInstance():getAliveBossId()
	local putCntToday = AllianceBossController.getInstance().putCntToday
	local maxPutCnt = AllianceBossController.getInstance():getCanPutCountOneDay()
	local maxCanPutLevel = groupInfo:getCurrentMaxCanPutLevel()
	local level = info:getLevel()
	local needItemCnt = info:getCostItemCnt()
	local nowItemCnt = AllianceBossController.getInstance().donateItemNum
	local myRank = GlobalData:call("getPlayerInfo"):getProperty("allianceInfo"):getProperty("rank")
	local minRank = AllianceBossController.getInstance():getPutMinAllianceRank()
	MyPrint("lastputtime ", AllianceBossController.getInstance().lastPutBossEndTime)
	MyPrint("activeId ", activeId)
	MyPrint("putCntToday ", putCntToday)
	MyPrint("maxPutCnt ", maxPutCnt)
	MyPrint("maxCanPutLevel ", maxCanPutLevel)
	MyPrint("level ", level)
	MyPrint("needItemCnt ", needItemCnt)
	MyPrint("nowItemCnt ", nowItemCnt)
	MyPrint("myRank ", myRank)
	MyPrint("minRank ", minRank)
	if CCCommonUtilsForLua:isFunOpenByKey("alliance_boss_new") then 
		needItemCnt = 0
		self.m_numLabel:setString(getLang("152557"))
		self.m_awardLabelsNode:setVisible(true)
		for i=1, 5 do 
			--self.m_awardLabelsNode:getChildByTag(i):setString(CCCommonUtilsForLua:getPropByIdGroup("alliance_boss", self.id, "reward_promote") .. "%")
			self.m_awardLabelsNode:getChildByTag(i):setString(getLang("2910559"))
		end
	else
		self.m_numLabel:setString(CC_CMDITOA(info:getCostItemCnt()))
		self.m_awardLabelsNode:setVisible(false)
	end
	if groupInfo:isOpenToday() then
		if activeId == self.id then
			self.m_numNode:setVisible(false)
			-- 2910512=战斗中
			self.m_desLabel:setColor(c_green)
			local p = AllianceBossController.getInstance():getAliveBossPosition()
			self.m_desLabel:setString(getLang("2910512") .. " X:" .. tostring(p.x) .. " Y:" .. tostring(p.y))
		else

			if level > maxCanPutLevel then
				-- 等级太高
				-- 2910511=战胜上一等级解锁
				self.m_lockSprite:setVisible(true)
				self.m_coverSprite:setVisible(true)
				self.m_desLabel:setString(getLang("2910511"))
				self.m_desLabel:setColor(c_red)
				self.m_numLabel:setColor(c_red)
				CCCommonUtilsForLua:call("setSpriteGray", spr, true)
			else
				if self.idx == 1 and putCntToday == 0 then
					self.m_numLabel:setString(getLang("152557"))
					needItemCnt = 0
				end
				if nowItemCnt < needItemCnt then
					-- 碎片数量不足
					-- 2910510=需要足够碎片激活
					self.m_desLabel:setString(getLang("2910510"))
					self.m_desLabel:setColor(c_red)
					self.m_numLabel:setColor(c_red)
					self.m_coverSprite:setVisible(true)
				else
					if minRank > myRank then
						self.m_desLabel:setColor(c_red)
						-- 2910513
						self.m_desLabel:setString(getLang("2910513", "R" .. tostring(minRank)))
						self.m_numNode:setVisible(false)
						self.m_lockSprite:setVisible(true)
						self.m_coverSprite:setVisible(true)

						CCCommonUtilsForLua:call("setSpriteGray", spr, true)
					elseif putCntToday >= maxPutCnt then
						-- 2910518=本日次数已用尽

						self.m_desLabel:setString(getLang("2910518"))
						self.m_desLabel:setColor(c_red)
						self.m_numLabel:setColor(c_red)
						self.m_coverSprite:setVisible(true)
					else
						-- 可以放置
						-- 2910509=可挑战
						self.m_desLabel:setString(getLang("2910509"))
						self.m_desLabel:setColor(c_green)
						self.m_numLabel:setColor(c_gold)
					end
				end
			end
		end
	else
		if activeId == self.id then
			self.m_numNode:setVisible(false)
			-- 2910512=战斗中
			self.m_desLabel:setColor(c_green)
			local p = AllianceBossController.getInstance():getAliveBossPosition()
			self.m_desLabel:setString(getLang("2910512") .. " X:" .. tostring(p.x) .. " Y:" .. tostring(p.y))
		else
			self.m_lockSprite:setVisible(true)
			self.m_coverSprite:setVisible(true)
			-- 2910508=未开启
			self.m_desLabel:setString(getLang("2910508"))
			self.m_desLabel:setColor(c_red)
			self.m_numLabel:setColor(c_red)
			self.m_lockSprite:setVisible(true)
			CCCommonUtilsForLua:call("setSpriteGray", spr, true)
		end
	end

	self.m_numNode:setPositionX(self.m_desLabel:getPositionX() + self.m_desLabel:getContentSize().width + 25)

	self.m_levelNode:removeAllChildren()
	local sss = "<s 16>" .. info:getLevelDescriptionStrIncludeColor()
	MyPrint("sss::: ", sss)
	local levelDesLabel = IFHyperlinkText:call("create", sss, cc.size(500,0))
	levelDesLabel:setAnchorPoint(cc.p(0,0.5))
	self.m_levelNode:addChild(levelDesLabel)

	self:onEnterFrame()
end

function AllianceBossCell:onEnter(  )
	-- body
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function (  )
		self:onEnterFrame()
	end, 1.0, false)

	local function onRewardBack( ref )
		MyPrint("onRewardBack ", ref)
		-- if  nil == ref then
		-- 	return
		-- end
		-- MyPrint("return id ", ref:getCString())
		local info = AllianceBossController.getInstance():getMyAllianceBossInfoById(self.id)
		if nil == info then
			return
		end
		local rewardIds = info:getRewardId()
		-- MyPrint("1 rewardId ", rewardIds) -- 攻打奖励 + 击杀奖励
		-- if rewardIds ~= ref:getCString() then
		-- 	return
		-- end
		-- 解析奖励
		local rewardIdTbl = string.split(rewardIds, ";")
		local nilRewardTbl = {}
		local rewardContentTbl = {}
		if rewardIdTbl and #rewardIdTbl >= 2 then
			for k,v in pairs(rewardIdTbl) do
				local arr = GlobalData:call("getCachedRewardData", v)
				if nil == arr then
					table.insert(nilRewardTbl, v)
				else
					table.insert(rewardContentTbl, arrayToLuaTable(arr))
				end
			end
		end
		if nilRewardTbl and #nilRewardTbl > 0 then
			GlobalData:call("shared"):call("requestMultiRewardData", nilRewardTbl)
			self.isRequestingRwd = true
		elseif rewardContentTbl and #rewardContentTbl > 0 then
			dump(rewardContentTbl, "sdffgfghreewr")
			local showTbl = {}
			local tempTbl = {}
			if CCCommonUtilsForLua:isFunOpenByKey("alliance_boss_new") then
				showTbl[1] = {}
				showTbl[2] = {}
				tempTbl["type"] = 1000
				tempTbl["label"] = getLang("107059") --107059=奖励
				table.insert(showTbl[1], tempTbl)
				for a,b in pairs(rewardContentTbl[1]) do
					table.insert(showTbl[1], b)
				end
				local tempTbl = {}
				tempTbl["type"] = 1000
				tempTbl["label"] = getLang("134025") --134025=额外奖励
				table.insert(showTbl[1], tempTbl)
				for a,b in pairs(rewardContentTbl[3]) do
					table.insert(showTbl[1], b)
				end
				tempTbl["type"] = 1000
				tempTbl["label"] = getLang("107059") --107059=奖励
				table.insert(showTbl[2], tempTbl)
				for a,b in pairs(rewardContentTbl[2]) do
					table.insert(showTbl[2], b)
				end
				local tempTbl = {}
				tempTbl["type"] = 1000
				tempTbl["label"] = getLang("134025") --134025=额外奖励
				table.insert(showTbl[2], tempTbl)
				for a,b in pairs(rewardContentTbl[4]) do
					table.insert(showTbl[2], b)
				end
				local view = Drequire("game.allianceBoss.AllianceBossRewardView").create(showTbl)
				PopupViewController:call("addPopupView", view)
			else
				tempTbl["type"] = 1000
				tempTbl["label"] = getLang("103845")
				table.insert(showTbl, tempTbl)
				for i=1,#rewardContentTbl do
					for a,b in pairs(rewardContentTbl[i]) do
						table.insert(showTbl, b)
					end
					if i == 1 then
						local tempTbl = {}
						tempTbl["type"] = 1000
						tempTbl["label"] = getLang("103846")
						table.insert(showTbl, tempTbl)
					end
				end
				require("game.CommonPopup.RewardShowView_v2")
				local view = RewardShowView_v2.create(showTbl, getLang("138108"))
				PopupViewController:call("addPopupView", view)
			end
		end
	end
	local handler = self:registerHandler(onRewardBack)
	-- CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

	local function onDonateBack( ref )
		MyPrint("cell onDonateBack")
		self:setData(self.id)
	end
	local handler = self:registerHandler(onDonateBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "allianceboss_donate_back")


	self.touchlayer:setSwallowsTouches(false)
end

function AllianceBossCell:onExit(  )
	if nil ~= self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end

	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "allianceboss_donate_back")
end

function AllianceBossCell:onEnterFrame(  )
	-- body
	MyPrint("AllianceBossCell:onEnterFrame")
	self.m_timeNode:setVisible(false)
	local id = AllianceBossController.getInstance():getAliveBossId()
	if id == "" then
		return
	end
	if id == self.id then
		self.m_timeNode:setVisible(true)
		local now = GlobalData:call("getTimeStamp")
		local endTime = AllianceBossController.getInstance():getAliveBossDisappearTime()
		local left = endTime - now
		left = math.max(0, left)
		self.m_timeLabel:setString(format_time(left))
	else
		self.m_timeNode:setVisible(false)
	end
end

function AllianceBossCell:onTouchBegan( x, y )
	-- body
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_mainNode, x, y) == false then
		return false
	end
	if isTouchInside(self.father.m_listNode, x, y) == false then
		return false
	end
	self.m_mainNode:setScale(0.9)
	return true
end

function AllianceBossCell:onTouchMoved( x, y )
	-- body
	if isTouchInside(self.m_mainNode, x, y) == false then
		self.m_mainNode:setScale(1)
	end
end

function AllianceBossCell:onTouchEnded( x, y )
	-- body
	self.m_mainNode:setScale(1)
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
	self:selfTouched()
end

function AllianceBossCell:selfTouched(  )
	MyPrint("selfTouched self.id", self.id)
	local info = AllianceBossController.getInstance():getMyAllianceBossInfoById(self.id)
	if nil == info then
		MyPrint("info == nil")
		return
	end
	local groupInfo = info:getMyGroupInfo()
	if  nil == groupInfo then
		MyPrint("groupInfo == nil")
		return
	end

	local activeId = AllianceBossController.getInstance():getAliveBossId()
	local putCntToday = AllianceBossController.getInstance().putCntToday
	local maxPutCnt = AllianceBossController.getInstance():getCanPutCountOneDay()
	local maxCanPutLevel = groupInfo:getCurrentMaxCanPutLevel()
	local level = info:getLevel()
	local needItemCnt = info:getCostItemCnt()
	local nowItemCnt = AllianceBossController.getInstance().donateItemNum
	local myRank = GlobalData:call("getPlayerInfo"):getProperty("allianceInfo"):getProperty("rank")
	local minRank = AllianceBossController.getInstance():getPutMinAllianceRank()

	local function fun(  )
		local index = AllianceBossController.getInstance():getAliveBossWorldIndex()
		local point = AllianceBossController.getInstance():getAliveBossPosition()
		if SceneController:call("getCurrentSceneId") == 11 then
            WorldMapView:call("gotoTilePoint", point)
        else
            SceneController:call("gotoScene", 11, false, true, index)
        end
        PopupViewController:call("forceClearAll", true)
	end

	if groupInfo:isOpenToday() then
		if activeId == self.id then
			-- 跳转到世界上
			-- 2910519=是否跳转至世界查看boss
			YesNoDialog:call("show", getLang("2910519"), cc.CallFunc:create(fun))

		else
			if activeId ~= "" then
				-- 提示
				-- 2910521=已经有boss被召唤了，是否跳转至世界前往查看
				YesNoDialog:call("show", getLang("2910521"), cc.CallFunc:create(fun))
			else
				if level > maxCanPutLevel then
					-- 等级太高
					-- 2910555=您需要先挑战上一个难度
					CCCommonUtilsForLua:call("flyHint", "", "", getLang("2910555"))
				else
					if self.idx == 1 and putCntToday == 0 then
						needItemCnt = 0
					end
					if nowItemCnt < needItemCnt then
						-- 碎片数量不足
						CCCommonUtilsForLua:call("flyText", getLang("2910510"))
					else
						if minRank > myRank then
							-- 2910554=您没有召唤权限，需要求助盟主吗？
							-- 去世界放置
							local tempId = self.id
							local function fun(  )
								local nameDialog = CCCommonUtilsForLua:getPropByIdGroup("alliance_boss", tempId, "name")
								-- 2910553=盟主能召唤一下{0}吗？
								local desc = getLang("2910553", getLang(nameDialog) .. "[" .. info:getLevelDescriptionStr().. "]")
								ChatController:call("sendCountryOldChatFromStandalone", 1, 0, desc, "", "", "") -- 发送到联盟频道
								-- 4249724=求助成功，在联盟聊天中查看
								CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249724"))
							end
							YesNoDialog:call("show", getLang("2910554"), cc.CallFunc:create(fun))
							
						elseif putCntToday >= maxPutCnt then
							-- 2910518=本日次数已用尽
							CCCommonUtilsForLua:call("flyText", getLang("2910518"))
						else
							-- 去世界放置
							local function fun(  )
								MyPrint("funfunfun", self.id)
								WorldController:call("getInstance"):setProperty("allianceBossPutId", self.id)
								local point = WorldController:call("getInstance"):getProperty("selfPoint")
								if SceneController:call("getCurrentSceneId") == 11 then
									local playerInfo = GlobalData:call("getPlayerInfo")
									if playerInfo:getProperty("selfServerId") == playerInfo:getProperty("currentServerId") then
										local lastInputX = WorldController:call("getInstance"):getProperty("lastInputX")
										local lastInputY = WorldController:call("getInstance"):getProperty("lastInputY")
										MyPrint("lastInputX lastInputY ", lastInputX, lastInputY)
										if lastInputX ~= -1 then
											point.x = lastInputX
										else
											point.x = math.tonumber(UIComponent:call("getInstance"):call("getXCoord"))
										end
										if lastInputY ~= -1 then
											point.y = lastInputY
										else
											point.y = math.tonumber(UIComponent:call("getInstance"):call("getYCoord"))
										end
										MyPrint("pointx pointy ", point.x, point.y)
									end
									WorldController:call("getInstance"):setProperty("addMonsterPoint", WorldController:call("getIndexByPoint", point))
						            WorldMapView:call("gotoTilePoint", point)
						            CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
						        else
						        	WorldController:call("getInstance"):setProperty("addMonsterPoint", -1)
						            SceneController:call("gotoScene", 11, false, true, WorldController:call("getIndexByPoint", point))
						        end
						        PopupViewController:call("forceClearAll", true)
							end

							-- 2910522    您是否确定召唤{0}[{1}]？
							YesNoDialog:call("show", getLang("2910522", groupInfo:getName(), info:getLevelDescriptionStr()), cc.CallFunc:create(fun))
						end
					end
				end
			end
		end
	else
		if activeId == self.id then
			-- 跳转到世界上
			-- 2910519=是否跳转至世界查看boss
			YesNoDialog:call("show", getLang("2910519"), cc.CallFunc:create(fun))
		else
			-- 101465=未开启
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("101465"))
		end
	end
end

function AllianceBossCell:onAwardButtonClick(  )
	showAllianceBossReward(self.id)
end

return AllianceBossView
