local HighTechChapterView = class("HighTechChapterView", function (  )
	return PopupBaseView:call("create")
end)
--------------------------------HighTechChapterView--------------------------------

function HighTechChapterView.create( bookId )
	local ret = HighTechChapterView.new(bookId)
	if ret:initView() == false then
		ret = nil
	end
	return ret
end

function HighTechChapterView:ctor( bookId )
	self.bookId = bookId
	self.data = {}
	self.scienceIds = {}
	self.curPage = 1
	self.prePage = self.curPage
	self.isFirstIn = true
end

function HighTechChapterView:initView(  )
	if self:init(true, 0) == false then
		MyPrint("HighTechChapterView init error")
    	return false	
	end

	self:setHDPanelFlag(true)

	self:refreshData()
	if #self.data == 0 then
		return false
	end

	local winsize = getWinSize()
	local isPad = CCCommonUtilsForLua:call("isIosAndroidPad")

	local dh = 0
	if isPad then
		self:setContentSize(cc.size(1536, 2048))
		dh = winsize.height - 2048
		dh = dh / 2.4
	else
		self:setContentSize(cc.size(640, 852))
		dh = winsize.height - 852
	end

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HighTechChapterView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    local height = 0
    while math.abs(height) < winsize.height do
    	local spr = CCLoadSprite:call("createSprite", "hightech_muban.png")
    	spr:setAnchorPoint(cc.p(0, 1))
    	spr:setPositionX(0)
    	spr:setPositionY(height)
    	self.m_bgNode:addChild(spr)
    	height = height - spr:getContentSize().height + 3
    end

    self.m_midBgNode:setPositionY(self.m_midBgNode:getPositionY() - dh)
    self.m_midBgNode:setContentSize(cc.size(self.m_midBgNode:getContentSize().width, self.m_midBgNode:getContentSize().height + dh))
    self.m_shu_xia:setPositionY(self.m_shu_xia:getPositionY() - dh)
    self.m_pageNode:setPositionY(self.m_pageNode:getPositionY() - dh)
    self.m_listNode:setPositionY(self.m_listNode:getPositionY() - dh)
    self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height + dh))
    self.m_huaSpr:setPositionY(self.m_huaSpr:getPositionY() - dh * 0.5)

    height = 0
    local midBgHeight = self.m_midBgNode:getContentSize().height
    while math.abs(height) < midBgHeight do
    	local spr = CCLoadSprite:call("createSprite", "hightech_shu_zhong.png")
    	spr:setAnchorPoint(cc.p(0, 0))
    	spr:setPositionX(0)
    	spr:setPositionY(height)
    	self.m_midBgNode:addChild(spr)
    	height = height + spr:getContentSize().height
    end

    local nowH_shuqian = self.m_shuqian:getContentSize().height * self.m_shuqian:getScaleY()
    nowH_shuqian = nowH_shuqian + dh
    local scaley = nowH_shuqian / self.m_shuqian:getContentSize().height
    scaley = math.min(1, scaley)
    self.m_shuqian:setScaleY(scaley)

    local nowH_hua = self.m_huaSpr:getContentSize().height * self.m_huaSpr:getScaleY()
    nowH_hua = nowH_hua + dh
    scaley = nowH_hua / self.m_huaSpr:getContentSize().height
    scaley = math.min(1, scaley)
    self.m_huaSpr:setScale(scaley)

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

	self.scrollView = cc.ScrollView:create()
	self.scrollView:setViewSize(self.m_listNode:getContentSize())
	self.m_listNode:addChild(self.scrollView)
	self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.scrollView:setContentSize(self.m_listNode:getContentSize())
	self.scrollView:setDelegate()
	self.scrollView:setPosition(cc.p(0, 0))
	self.scrollView:setAnchorPoint(cc.p(0, 0))
	self.m_cellNode = cc.Node:create()
	self.m_cellNode:setPositionX(320)
	self.m_lineNode = cc.Node:create()
	self.m_lineNode:setPositionX(320)
	self.scrollView:addChild(self.m_lineNode)
	self.scrollView:addChild(self.m_cellNode)

	-- 此处会引起死循环调用，导致崩溃，暂时关闭
	-- local function scrollViewDidScroll( view )
	-- 	return self:scrollViewDidScroll(view)
	-- end
	-- self.scrollView:registerScriptHandler(scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
end

function HighTechChapterView:scrollViewDidScroll( view )
	local viewsize = self.scrollView:getContentSize()
	local listsize = self.m_listNode:getContentSize()
	local off = self.scrollView:getContentOffset()
	if off.y < listsize.height - viewsize.height then
		off.y = listsize.height - viewsize.height
		self.scrollView:setContentOffset(off)
	end
end

function HighTechChapterView:onEnter(  )
	-- 146514=研习秘术
	-- self:call("setTitleName", getLang("146514"))
	self:call("setTitleName", getLang(HighTechController.getInstance():getBookNameByBookId(self.bookId)))
	local function onGetMsgPageBtnTouched( ref )
		MyPrint("HighTechChapterView onGetMsgPageBtnTouched")
		if nil == ref then
			return
		end
		local page = ref:getValue()
		if page == self.curPage then
			return
		end

		self.prePage = self.curPage
		self.curPage = page
		self.isFirstIn = true
		self:refreshScienceIds()
		self:refreshPageView()
	end
	local handler1 = self:registerHandler(onGetMsgPageBtnTouched)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_hightech_page_touched")

	local function onGetMsgHighTechResearchImmediate( ref )
		-- MyPrint("HighTechChapterView onGetMsgHighTechResearchImmediate")
		self:refreshData()
		self:refreshView()
	end
	local handler2 = self:registerHandler(onGetMsgHighTechResearchImmediate)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg_hightech_immediate")

	local function onGetMsgFinishSearch(ref)
		-- MyPrint("HighTechChapterView onGetMsgFinishSearch")
		self:refreshData()
		self:refreshView()

		HighTechController.getInstance():checkAndShowNpcAni()
	end
	local handler3 = self:registerHandler(onGetMsgFinishSearch)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, "msg_hightech_finishSearch")

	self.touchLayer:setTouchEnabled(true)

	self:refreshData()
	self:refreshView()

	HighTechController.getInstance():showCachedUpView()
	HighTechController.getInstance():checkAndShowNpcAni()
end

function HighTechChapterView:onExit(  )
	self.touchLayer:setTouchEnabled(false)
	--getRefreshPosition：记录Exit之前scrollView的位置
	self.getRefreshPosition = self.scrollView:getContentOffset()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_hightech_page_touched")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_hightech_immediate")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_hightech_finishSearch")
end

function HighTechChapterView:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	self.startTime = os.time()
	MyPrint("self.startTime", self.startTime)
	if isTouchInside(self.m_listNode, x, y) == false then
		return false
	end
	return true
end

function HighTechChapterView:onTouchEnded( x, y )
	if isTouchInside(self.m_listNode, x, y) == false then
		return 
	end
	local angle = math.atan2(y - self.startTouchPt.y, x - self.startTouchPt.x) / math.pi * 180
	if angle > -150 and angle < -30 then
		return
	end
	if angle > 30 and angle < 150 then
		return
	end
	MyPrint("os.time", os.time())
	if os.time() - self.startTime > 1 then
		return
	end
	local winsize = getWinSize()
	if math.abs(x - self.startTouchPt.x) < winsize.width * 0.2 then
		return
	end
	if x - self.startTouchPt.x > 0 then
		self:changePage(false)
	else
		self:changePage(true)
	end
end

-- 翻页
function HighTechChapterView:changePage( be_plus )
	if #self.data == 0 then
		return
	end
	self.isFirstIn = true
	if be_plus == true then
		if self.curPage >= #self.data then
			return
		end
		self.prePage = self.curPage
		self.curPage = self.curPage + 1
	else
		if self.curPage <= 1 then
		 	return 
		end
		self.prePage = self.curPage
		self.curPage = self.curPage - 1
	end
	self:refreshScienceIds()
	self:refreshPageView()
	self:refreshPageNode()
end

function HighTechChapterView:refreshData()
	self.data = HighTechController.getInstance():getValidChaperIdsByBookId(self.bookId)

	local invalidChapter = HighTechController.getInstance():getInvalidPageChapterIdByBookId(self.bookId)
	if nil ~= invalidChapter then
		MyPrint("invalidChapter", invalidChapter)
		self.data[#self.data + 1] = tostring(invalidChapter)
	end

	if #self.data == 0 then
		self.scienceIds = {}
		self.curPage = 1
		self.prePage = 1
		return
	end

	if self.curPage > #self.data then
		self.curPage = #self.data
	end

	self.prePage = self.curPage
	self:refreshScienceIds()
end

function HighTechChapterView:setViewByChapterId( chapterId )
	if nil == self.data then
		return
	end
	chapterId = tostring(chapterId)
	local page = 1
	for i=1,#self.data do
		if self.data[i] == chapterId then
			page = i
		end
	end
	CCSafeNotificationCenter:call("postNotification", "msg_hightech_page_touched", CCInteger:create(page))
end

function HighTechChapterView:refreshScienceIds(  )
	if nil == self.data[self.curPage] then
		return
	end
	self.scienceIds = HighTechController.getInstance():getValidScienceIdsByChapterBookId(self.bookId, self.data[self.curPage])
end

function HighTechChapterView:refreshPageView(  )
	if self.prePage ~= self.curPage then
		local dis = -640
		if self.curPage < self.prePage then
			dis = 640
		end
		local posy = self.m_listNode:getPositionY()
		local move1 = cc.MoveTo:create(0.1, cc.p(dis, posy))

		local fun1 = function (  )
			self.m_listNode:setPositionX(-dis)
			self:refreshScrollView()
		end
		local callFun1 = cc.CallFunc:create(fun1)

		local move2 = cc.MoveTo:create(0.1, cc.p(0, posy))

		local fun2 = function (  )
			self.m_listNode:setPositionX(0)
			self.prePage = self.curPage
		end
		local callFun2 = cc.CallFunc:create(fun2)

		self.m_listNode:stopAllActions()
		self.m_listNode:runAction(cc.Sequence:create(move1, callFun1, move2, callFun2))
	else
		self.m_listNode:stopAllActions()
		self.m_listNode:setPositionX(0)
		self:refreshScrollView()
	end
	if nil ~= self.scienceIds and nil ~= self.scienceIds[1] then
		local sdata = HighTechController.getInstance():getScienceDataById(self.scienceIds[1])
		if nil ~= sdata then
			-- self:call("setTitleName", getLang(sdata:getChapterName()))
			self.m_titLabel:setString(getLang(sdata:getChapterName()))
			local width = self.m_titLabel:getContentSize().width
			local posx = self.m_titLabel:getPositionX()
			self.m_leftSpr:setPositionX(posx - width * 0.5 - 10)
			self.m_rightSpr:setPositionX(posx + width * 0.5 + 10)
		end
	end
end

function HighTechChapterView:refreshScrollView(  )
	self:refreshCells()
	self:refreshLines()
end

local cell_dw = 100
local cell_dh = 97

function HighTechChapterView:drawLine( sl, sr, el, er, bActive )
	local spx = -200 + (sr - 1) * cell_dw
	local spy = -(sl - 1) * cell_dh
	local epx = -200 + (er - 1) * cell_dw
	local epy = -(el - 1) * cell_dh
	local picName = "hightech_line_unact.png"
	if bActive == true then
		picName = "hightech_line_act.png"
	end
	local length = cc.pGetDistance(cc.p(spx, spy), cc.p(epx, epy))
	local spr = CCLoadSprite:call("createScale9Sprite", picName)
	spr:setAnchorPoint(cc.p(0.5, 0))
	local size = spr:getContentSize()
	spr:setPreferredSize(cc.size(size.width, length))
	spr:setContentSize(cc.size(size.width, length))
	spr:setPosition(cc.p(spx, spy))
	spr:setRotation(90 + (-math.atan2(epy - spy, epx - spx) / math.pi * 180))
	self.m_lineNode:addChild(spr)
end

function HighTechChapterView:refreshLines(  )
	self.m_lineNode:removeAllChildren()

	local cnt = #self.scienceIds

	for i=1,cnt do
		local scienceId = self.scienceIds[i]
		local data = HighTechController.getInstance():getScienceDataById(scienceId)
		if nil ~= data then
			local relatedIds = data:getRelatedIds()
			for j=1,#relatedIds do
				local tdata = HighTechController.getInstance():getScienceDataById(relatedIds[j])
				local shouldDraw = false
				if tdata ~= nil and tdata:getIsHide() == false then
					-- if tdata:getCurLevel() == 0 and tdata:isThisScienceOk(scienceId) == false then
					-- elseif data:getCurLevel() == 0 and data:isThisScienceOk(relatedIds[j]) == false then
					-- else
						-- 用原条件
						shouldDraw = true
					-- end
				end
				
				if shouldDraw == true then
					self:drawLine(data:getLine(), data:getRow(), tdata:getLine(), tdata:getRow(), data:isLocked() == false or tdata:isLocked() == false)
				end
			end
		end
	end
	
	self.m_lineNode:setPositionX(self.m_cellNode:getPositionX())
	self.m_lineNode:setPositionY(self.m_cellNode:getPositionY())
end

function HighTechChapterView:refreshCells(  )
	self.m_cellNode:removeAllChildren()

	local cnt = #self.scienceIds

	local HighTechOneCell = Drequire("game.HighTech.HighTechOneCell")
	local totalh = 0
	for i=1,cnt do
		local scienceId = self.scienceIds[i]
		local data = HighTechController.getInstance():getScienceDataById(scienceId)
		if data ~= nil then
			local cell = HighTechOneCell.create(scienceId)
			if nil ~= cell then
				cell:setTouchBoundNode(self.m_listNode)
				local line = data:getLine()
				local row = data:getRow()
				local posx = -200 + (row - 1) * cell_dw
				local posy = -(line - 1) * cell_dh
				cell:setPosition(cc.p(posx, posy))
				if math.abs(posy) > math.abs(totalh) then
					totalh = math.abs(posy)
				end
				self.m_cellNode:addChild(cell)
			end
		end
	end

	-- 加上上下两半圆
	totalh = totalh + 200

	local listW = self.m_listNode:getContentSize().width
	local listH = self.m_listNode:getContentSize().height

	local offset = self.scrollView:getContentOffset()
	if totalh > listH then
		self.scrollView:setContentSize(cc.size(listW, totalh))
		self.m_cellNode:setPositionY(totalh - 75)
	else
		self.scrollView:setContentSize(cc.size(listW, listH))
		self.m_cellNode:setPositionY(listH * 0.5 + totalh * 0.5 - 75)
	end
	local scrollH = self.scrollView:getContentSize().height
	self.scrollView:setContentOffset(cc.p(0, listH - scrollH))
	--fix:解决秘术升级以后滚动条回到0，0位置的问题
	if self.getRefreshPosition then
		self.scrollView:setContentOffset(self.getRefreshPosition)
	end

	if not self.isFirstIn and offset then
		self.scrollView:setContentOffset(offset)
	end
	self.isFirstIn = false
end

function HighTechChapterView:refreshPageNode(  )
	self.m_pageNode:removeAllChildren()

	local cnt = #self.data
	if cnt <= 0 then
		return
	end

	local HighTechPageCell = Drequire("game.HighTech.HighTechPageCell")
	local totalW = (cnt - 1) * 61
	local originx = -totalW * 0.5
	for i=1,cnt do
		local cell = HighTechPageCell.create(i)
		cell:setPositionY(0)
		cell:setPositionX(originx + (i - 1) * 68)
		if i == self.curPage then
			cell:setBeActive(true)
		end
		self.m_pageNode:addChild(cell)
	end
end

function HighTechChapterView:refreshView(  )
	self:refreshPageView()
	self:refreshPageNode()
end

return HighTechChapterView