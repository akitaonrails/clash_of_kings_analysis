-- 高级科技界面

local HighTechBookView = class("HighTechBookView", function (  )
	return PopupBaseView:call("create")
end)
local HighTechBookCell = class("HighTechBookCell", function (  )
	return cc.TableViewCell:create()
end)

local canShow = false
HighTechUpCellType =
{
	GOODS = 1,
	RESOURCE = 2, 
	BUILDING = 3,
	SCIENCE = 4,
	QUEUE = 5, -- 当前是否有正在研究的新科技队列
}
ccb["HighTechBookCell"] = ccb["HighTechBookCell"] or {}

function HighTechBookView.create(targetBookId, targetChapterId)
	local ret = HighTechBookView.new(targetBookId, targetChapterId)
	if ret:initView() == false then
		ret = nil
	end
	return ret
end

function HighTechBookView:ctor(targetBookId, targetChapterId)
	--打开的书与章节
	self.targetBookId = targetBookId
	self.targetChapterId = targetChapterId
end

function HighTechBookView:initView( )
    if FunOpenController:isUnlock("fun_analyse", true) == false then
        return false
    end
	MyPrint("HighTechBookView:initView")

	if self:init(true, 0) == false then
		MyPrint("NewFunTipsView init error")
    	return false	
	end
	self:setHDPanelFlag(true)

	if DynamicResourceController2:call("checkDynamicResource", "HighTech_face") == false then
		DynamicResourceController2:call("bringFront", "HighTech_face")
		-- E100091=领主大人，资源下载中，请稍后尝试操作。
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
		return false
	end
	if CCLoadSprite:call("loadDynamicResourceByName", "science") == false then
		-- E100091=领主大人，资源下载中，请稍后尝试操作。
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
		return false
	end
	
	CCLoadSprite:call("loadDynamicResourceByName", "HighTech_face")
	self.data = {}
	local winsize = getWinSize()
	local isPad = CCCommonUtilsForLua:call("isIosAndroidPad")
	

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HighTechBookView.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end

    self:addChild(node)

    --显示特效和跳转
    canShow = false
    local animState = cc.UserDefault:getInstance():getStringForKey("HighTechBookView_animState", "") -- 动画状态，默认空，显示1次后变成"1"
    if "" == animState then
    	canShow = true
	    cc.UserDefault:getInstance():setStringForKey("HighTechBookView_animState", "1")
		cc.UserDefault:getInstance():flush()
	end

    local height = 0
    local posy = -100 - winsize.height/2
    local conut_height = winsize.height+100
    while math.abs(height) < conut_height do
    	local spr = CCLoadSprite:call("createSprite", "technology_09.png")
    	spr:setAnchorPoint(cc.p(0, 1))
    	self.m_bgNode:addChild(spr)
    	spr:setPositionY(height)
    	height = height - spr:getContentSize().height
    	-- posy   = posy - spr:getContentSize().height
    end 

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)
	self.index = 0
	self:initTabView()
	self:initClipNode()
    self.m_entryId2 = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.1, false)
	return true
end

function HighTechBookView:initClipNode()
	 local nodesize = self.m_sizeNode:getContentSize()
    self.clipNode = CCClipNode:call("create",nodesize.width, nodesize.height)
    self.clipNode = tolua.cast(self.clipNode, "cc.Node")
    self.clipNode:setAnchorPoint(cc.p(0, 0))
    self.clipNode:setPosition(cc.p(0, 0))
    self.m_proSpr:removeFromParent()
    self.m_proSpr:setPosition(cc.p(0, 0))
    self.clipNode:addChild(self.m_proSpr)
    self.m_sizeNode:addChild(self.clipNode)
end

function HighTechBookView:initParticle()
	local particle1 = ParticleController:call("createParticle", "UICandle_1")
    local particle2 = ParticleController:call("createParticle", "UICandle_2")
    self.m_candle1Node:addChild(particle1)
    self.m_candle1Node:addChild(particle2)
    local particle3 = ParticleController:call("createParticle", "UICandle_1")
    local particle4 = ParticleController:call("createParticle", "UICandle_2")
    self.m_candle2Node:addChild(particle3)
    self.m_candle2Node:addChild(particle4)
    MyPrint("initParticle")
end

function HighTechBookView:update(t)
	if self.m_entryId2 and self.index >= 3 then
        	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId2)
        	self.m_entryId2 = nil 
    end
    if self.index == 0 then 
		CCLoadSprite:call("doResourceByCommonIndex", 4, true)
		CCLoadSprite:call("doResourceByCommonIndex", 5, true)
		CCLoadSprite:call("doResourceByCommonIndex", 11, true)
		CCLoadSprite:call("doResourceByCommonIndex", 105, true)
    	CCLoadSprite:call("doResourceByCommonIndex", 306, true)
    	CCLoadSprite:call("doResourceByCommonIndex", 500, true)
    	CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    	CCLoadSprite:call("doResourceByCommonIndex", 505, true)
		CCLoadSprite:call("loadDynamicResourceByName", "buildExtension_face")
    	self:refreshData()
   		self:refreshView()
    elseif self.index == 1 then 
    	-- self:initTabView()
    	self:initParticle()
    elseif self.index == 2 then 
    	HighTechController.getInstance():checkAndShowNpcAni()
		self:onEnterFrame()
		self:checkTarget()
		
  	end
  	self.index = self.index + 1
end

function HighTechBookView:initTabView()
	local winsize = getWinSize()
	local dh = 0
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		self:setContentSize(cc.size(1536, 2048))
		dh = winsize.height - 2048
		dh = dh / 2.4
	else
		self:setContentSize(cc.size(640, 852))
		dh = winsize.height - 852
	end
	self.m_listNode:setPositionY(self.m_listNode:getPositionY() - dh)
    self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height + dh))
    self.m_list_originsize = self.m_listNode:getContentSize()

    -- self:refreshData()

    self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_listNode:addChild(self.m_tableView)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	local function scrollViewDidScroll( view )
		return self:scrollViewDidScroll(view)
	end

	local function cellSizeForTable( view, idx )
		return self:cellSizeForTable(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tableView:registerScriptHandler(scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
	self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

	self.m_tableView:setAnchorPoint(cc.p(0, 0))
	self.m_tableView:setTouchEnabled(true)
	self.m_proNode:setVisible(false)
end

function HighTechBookView:refreshData(  )
	local validBooks = HighTechController.getInstance():getValidBookIds()
	self.data = {}
	for i=1,#validBooks do
		if i ~= 13 then 
			if i % 3 == 1 then
				self.data[#self.data + 1] = {}
			end
			local t = self.data[#self.data]
			t[#t + 1] = validBooks[i]
		elseif (CCCommonUtilsForLua:isFunOpenByKey("saga_tower_science_book_13")) then -- 永生之书
			if i % 3 == 1 then
				self.data[#self.data + 1] = {}
			end
			local t = self.data[#self.data]
			t[#t + 1] = validBooks[i]
		end
	end

	-- 额外再加1行
	self.data[#self.data + 1] = {}

	dump(self.data, "self.data")
end

function HighTechBookView:refreshView()
	MyPrint("HighTechBookView:refreshView")
	local data = HighTechController.getInstance():getCurResearchingHighTechData()
	MyPrint("data", data)
	dump(self.m_list_originsize, "m_list_originsize")
	if nil == data then
		self.m_listNode:setContentSize(self.m_list_originsize)
		self.m_proNode:setVisible(false)
	else
		self.m_listNode:setContentSize(cc.size(640, self.m_proNode:getPositionY() - self.m_listNode:getPositionY()))
		self.m_proNode:setVisible(true)
	end
	dump(self.m_listNode:getContentSize(), "self.m_listNode:getContentSize()")
	self.m_tableView:setViewSize(self.m_listNode:getContentSize())
	self.m_tableView:reloadData()
	if (CCCommonUtilsForLua:isFunOpenByKey("saga_tower_science_book_13") and canShow) then
		--自动跳转到最后
		local maxPos = self.m_tableView:maxContainerOffset()
		self.m_tableView:setContentOffset(maxPos)
	end
end

function HighTechBookView:onClickGoBtn( )
	local data = HighTechController.getInstance():getCurResearchingHighTechData()
	if nil == data then
		return
	end
	local HighTechUpView = Drequire("game.HighTech.HighTechUpView")
	local view = HighTechUpView.create( data.itemId )
	PopupViewController:call("addPopupView", view)
end

function HighTechBookView:scrollViewDidScroll( view )
	
end

function HighTechBookView:cellSizeForTable( view, idx )
	return 640, 287
end

function HighTechBookView:tableCellAtIndex( view, idx )
	idx = idx+1
    if idx > #self.data then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.data[idx])
    else
        cell = HighTechBookCell.create(self.data[idx], self.m_listNode)
    end
    return cell
end

function HighTechBookView:numberOfCellsInTableView( view )
	return #self.data
end

-- 9200126=幸运日效果消失还有{0}
function HighTechBookView:onEnterFrame(  )
	-- MyPrint("HighTechBookView:onEnterFrame")
	local data = HighTechController.getInstance():getCurResearchingHighTechData()
	-- dump(data, "data")
	if nil == data then
		self.m_childNode:setVisible(false)
	else
		self.m_childNode:setVisible(true)
		local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_HIGHTECH)
		local qinfo = QueueController:call("getQueueInfoByQid", qid)
		if qid < QID_MAX and qinfo then
			local leftTime = qinfo:getProperty("finishTime") - GlobalData:call("getWorldTime")
			local totalTime = qinfo:getProperty("totalTime")
			local pro = 1 - leftTime / totalTime
			pro = math.min(1, pro)
			pro = math.max(0, pro)
			self.clipNode:setContentSize(cc.size(self.m_sizeNode:getContentSize().width * pro, self.m_sizeNode:getContentSize().height))
			self.m_proLabel:setString(format_time(leftTime))
		end
		self.m_upingLabel:setString(getLang(data:getName()))
	end

	self.m_luckyLabel:setString("")
	if CLuckdayController.getInstance():isInHighTechLuckyDay() then
		local left = CLuckdayController:call("getRemainTimes")
		if left > 0 then
			self.m_luckyLabel:setString(getLang("9200126", format_time(left)))
		end
	end
end

function HighTechBookView:checkTarget()
	-- 打开指定的书和章节
	if self.targetBookId and self.targetChapterId then
		local HighTechChapterView = Drequire("game.HighTech.HighTechChapterView")
		local chapterview = HighTechChapterView.create(self.targetBookId)
        PopupViewController:call("addPopupInView", chapterview)
        if nil ~= chapterview then
            chapterview:setViewByChapterId(self.targetChapterId)
		end
		self.targetBookId = nil
		self.targetChapterId = nil
	end
end

function HighTechBookView:onEnter(  )
	-- 146514=研习秘术
	self:call("setTitleName", getLang("146514"))
	-- self:refreshData()
	-- self:refreshView()
	-- self:onEnterFrame()
	-- HighTechController.getInstance():checkAndShowNpcAni()

	local function onGetMsgFinishSearch( ref )
		HighTechController.getInstance():checkAndShowNpcAni()
		self:refreshData()
		self:refreshView()
	end
	local handler1 = self:registerHandler(onGetMsgFinishSearch)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_hightech_finishSearch")

	local function onGetMsgHighTechResearchImmediate( ref )
		HighTechController.getInstance():checkAndShowNpcAni()
		self:refreshData()
		self:refreshView()
	end
	local handler2 = self:registerHandler(onGetMsgHighTechResearchImmediate)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg_hightech_immediate")

	self.entry = tonumber(cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame(dt) end, 1.0, false))
	HighTechController.getInstance():showCachedUpView()
    -- 140236=详情
    CCCommonUtilsForLua:call("setButtonTitle", self.m_goBtn, getLang("140236"))
    -- 146512=研习上古贤者留下的秘术，可以大幅提升您的能力！
	self.m_tipLabel:setString(getLang("146512"))
	if self.m_tableView ~= nil then 
		self.m_tableView:setTouchEnabled(true)
	end
end

function HighTechBookView:onExit(  )
	self.m_tableView:setTouchEnabled(false)
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
	if self.m_entryId2 then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId2)
		self.m_entryId2 = nil 
	end
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_hightech_finishSearch")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_hightech_immediate")
end

function HighTechBookCell.create( data, parentListNode )
	local ret = HighTechBookCell.new(data, parentListNode)
	return ret
end

function HighTechBookCell:ctor( data, parentListNode )
	MyPrint("HighTechBookCell:ctor")
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HighTechBookCell"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self.parentListNode = parentListNode
    self:addChild(node)

	self.am = ccb["HighTechBookCell"]["mAnimationManager"]

    self:setData(data)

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
			self.touchLayer:setTouchEnabled(true)
	    elseif event == "exit" then
			self.touchLayer:setTouchEnabled(false)
	    end
	end
	self:registerScriptHandler(onNodeEvent)
	
end

function HighTechBookCell:setData( data )
	dump(data, "HighTechBookCell:setData")
	self.data = data
	local frame = CCLoadSprite:call("getSF", "hightech_book.png")
	if frame ~= nil then
		self.m_book1:setSpriteFrame(frame)
		self.m_book2:setSpriteFrame(frame)
		self.m_book3:setSpriteFrame(frame)
	end
	
	self.m_touchNode1:removeAllChildren()
	self.m_touchNode2:removeAllChildren()
	self.m_touchNode3:removeAllChildren()
	if nil ~= self.data[1] then
		local name = HighTechController.getInstance():getBookNameByBookId(self.data[1])
		local icon = HighTechController.getInstance():getBookIconByBookId(self.data[1])
		if "" ~= icon then
			local sp = CCLoadSprite:call("loadResource", icon .. ".png")
			self.m_book1:setSpriteFrame(sp)
		end
		self.m_label1:setString(getLang(name))
		self.m_book1:setOpacity(255)

		--【Awen】加new标志
		local _bookId = self.data[1]
		if HighTechController.getInstance():isBookShowNew(_bookId) then
			Dprint("HighTechBookCell:setData 1", _bookId)
			local _newFlag = CCLoadSprite:call("createSprite", "new_func_Icon.png")
			if _newFlag then
				_newFlag:setPosition(cc.p(140, 160))
				self.m_touchNode1:addChild(_newFlag)
			end
		end
	else 
		self.m_label1:setString("")
		self.m_book1:setOpacity(100)
	end
	if nil ~= self.data[2] then
		local name = HighTechController.getInstance():getBookNameByBookId(self.data[2])
		local icon = HighTechController.getInstance():getBookIconByBookId(self.data[2])
		if "" ~= icon then
			local sp = CCLoadSprite:call("loadResource", icon .. ".png")
			self.m_book2:setSpriteFrame(sp)
		end
		self.m_label2:setString(getLang(name))
		self.m_book2:setOpacity(255)

		--【Awen】加new标志
		local _bookId = self.data[2]
		if HighTechController.getInstance():isBookShowNew(_bookId) then
			Dprint("HighTechBookCell:setData 2", _bookId)
			local _newFlag = CCLoadSprite:call("createSprite", "new_func_Icon.png")
			if _newFlag then
				_newFlag:setPosition(cc.p(140, 160))
				self.m_touchNode2:addChild(_newFlag)
			end
		end	
	else
		self.m_label2:setString("")
		self.m_book2:setOpacity(100)
	end
	if nil ~= self.data[3] then
		local name = HighTechController.getInstance():getBookNameByBookId(self.data[3])
		local icon = HighTechController.getInstance():getBookIconByBookId(self.data[3])
		if "" ~= icon then
			local sp = CCLoadSprite:call("loadResource", icon .. ".png")
			self.m_book3:setSpriteFrame(sp)
		end
		self.m_label3:setString(getLang(name))
		self.m_book3:setOpacity(255)

		--【Awen】加new标志
		local _bookId = self.data[3]
		if HighTechController.getInstance():isBookShowNew(_bookId) then
			Dprint("HighTechBookCell:setData 3", _bookId)
			local _newFlag = CCLoadSprite:call("createSprite", "new_func_Icon.png")
			if _newFlag then
				_newFlag:setPosition(cc.p(140, 160))
				self.m_touchNode3:addChild(_newFlag)
			end
		end		
	else
		self.m_label3:setString("")
		self.m_book3:setOpacity(100)
	end

	CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_book1, 200, true)
	CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_book2, 200, true)
	CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_book3, 200, true)

	self:refreshPro()
	if(CCCommonUtilsForLua:isFunOpenByKey("saga_tower_science_book_13") and canShow) then
		--动画
		self:showAnim("13")
	end
end

function HighTechBookCell:showAnim( bookId )
	local tempNode = nil
	for i,v in ipairs(self.data) do
		if i == 1 then 
			tempNode = self.m_node1
		elseif i == 2 then 
			tempNode = self.m_node2
		elseif i == 3 then 
			tempNode = self.m_node3
		end
		if v == bookId then
			tempNode:getChildByTag(1):setVisible(true)
		else
			tempNode:getChildByTag(1):setVisible(false)
		end
	end
	self.am:runAnimationsForSequenceNamed("Loop")
end
function HighTechBookCell:onTouchBegan( x, y )
	if isTouchInside(self.parentListNode, x, y) then
		self.startTouchPt = cc.p(x, y)
		if isTouchInside(self.m_touchNode1, x, y) and nil ~= self.data[1] then
			self.m_book1:setColor(cc.GRAY)
			return true
		end
		if isTouchInside(self.m_touchNode2, x, y) and nil ~= self.data[2] then
			self.m_book2:setColor(cc.GRAY)
			return true
		end
		if isTouchInside(self.m_touchNode3, x, y) and nil ~= self.data[3] then
			self.m_book3:setColor(cc.GRAY)
			return true
		end
	end
	return false
end

function HighTechBookCell:setWhite(  )
	self.m_book1:setColor(cc.WHITE)
	self.m_book2:setColor(cc.WHITE)
	self.m_book3:setColor(cc.WHITE)
end

function HighTechBookCell:onTouchEnded( x, y )
	self:setWhite()
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
	local bookId = nil
	if isTouchInside(self.m_touchNode1, x, y) then
		bookId = self.data[1]
	elseif isTouchInside(self.m_touchNode2, x, y) then
		bookId = self.data[2]
	elseif isTouchInside(self.m_touchNode3, x, y) then
		bookId = self.data[3]
	end
	local HighTechChapterView = Drequire("game.HighTech.HighTechChapterView")
	local view = HighTechChapterView.create(bookId)
	PopupViewController:call("addPopupInView", view)
end

function HighTechBookCell:refreshPro(  )
	self.m_proNode1:setVisible(false)
	self.m_proNode2:setVisible(false)
	self.m_proNode3:setVisible(false)

	self.m_maxNode1:removeAllChildren()
	self.m_maxNode2:removeAllChildren()
	self.m_maxNode3:removeAllChildren()

	if nil ~= self.data[1] then
		local pro = HighTechController:getInstance():getBookPro(self.data[1])
		self.m_pro1:setScaleX(pro)
		self.m_proNode1:setVisible(true)
		if pro >= 1 then
			self:addMaxIcon(self.m_maxNode1)
		end
	end

	if nil ~= self.data[2] then
		local pro = HighTechController:getInstance():getBookPro(self.data[2])
		self.m_pro2:setScaleX(pro)
		self.m_proNode2:setVisible(true)
		if pro >= 1 then
			self:addMaxIcon(self.m_maxNode2)
		end
	end

	if nil ~= self.data[3] then
		local pro = HighTechController:getInstance():getBookPro(self.data[3])
		self.m_pro3:setScaleX(pro)
		self.m_proNode3:setVisible(true)

		if pro >= 1 then
			self:addMaxIcon(self.m_maxNode3)
		end
	end
end

function HighTechBookCell:addMaxIcon(maxNode)
	if maxNode then	
		local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("TxtMax.png")
		if frame then
			local icon = cc.Sprite:createWithSpriteFrame(frame)
			maxNode:addChild(icon)
		end
	end
end
-------------------------------------------------------------------------------------



return HighTechBookView

