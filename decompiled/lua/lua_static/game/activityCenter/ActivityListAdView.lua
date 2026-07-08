-------------------------------------
-- created on: 2017-02-27 20:59:28 --
-------------------------------------


local ActivityListAdView  = class("ActivityListAdView", function (  )
	return cc.Layer:create()
end)

local ActivityListAdCell = class("ActivityListAdCell", function (  )
	return cc.TableViewCell:create()
end)

--
--  ActivityListAdView.cpp
--  IF
--
--  Created by chenfubi on 15/1/9.
--
--

local tableCellW = 640

local hd_ad_cell_width = 1536
local hd_ad_cell_height = 645
local hd_sc = hd_ad_cell_width / tableCellW

function ActivityListAdView:create()
	-- MyPrint('function : ActivityListAdView:create called!!')

	local ret = ActivityListAdView.new()
	if ret:init() == false then
		ret = nil
	end
	return ret
end

function ActivityListAdView:init()
	-- MyPrint('function : ActivityListAdView:init called!!')
	self.m_direction = 1
	CCLoadSprite:call("doResourceByCommonIndex", 506, true)
	self:ignoreAnchorPointForPosition(false)
	self:setAnchorPoint(cc.p(0,0))
	CCLoadSprite:call("loadDynamicResourceByName", "activity_ad")
	CCLoadSprite:call("loadDynamicResourceByName", "activity_ad_2")
	CCLoadSprite:call("loadDynamicResourceByName", "activity_res")

	-- local bg = CCBLoadFile("ActivityListAdView", this, this) --
	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "ActivityListAdView"
	local bg = CCBReaderLoad(ccbiUrl, proxy, self)
	if nil == bg then
		MyPrint('CCBReaderLoad error!!!' .. ccbiUrl)
		return false
	end
	self:addChild(bg)

	self:setContentSize(bg:getContentSize())
	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
		self:setAnchorPoint(cc.p(0.5, 0.5))
	end

	self.m_data = ActivityController:call("getInstance"):call("getSortedActivityIds")
	MyPrint("self.m_data count", self.m_data, self.m_data:count())
	self.m_data = arrayToLuaTable(self.m_data)

	self.m_tabView = cc.TableView:create(self.m_listNode:getContentSize())
	self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tabView:setDelegate()
	local function cellSizeForTable( view, idx )
		return self:tableCellSizeForIndex(view, idx)
	end

	local function tableCellAtIndex( view, idx )
		return self:tableCellAtIndex(view, idx)
	end

	local function numberOfCellsInTableView( view )
		return self:numberOfCellsInTableView(view)
	end

	self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tabView:setTouchEnabled(false)
	self.m_listNode:addChild(self.m_tabView)
	MyPrint("self.m_tabView:::", tostring(self.m_tabView))
	MyPrint("aaaaa")
	self.m_tabView:reloadData()
	MyPrint("bbbbbb")
	self.m_actTxt:setString(_lang("133103"))


	

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.m_startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(true)

	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then 
		local w = (1536.0 - self.m_listNode:getContentSize().width * self.m_listNode:getScaleX()) / 2.0
		local h = hd_ad_cell_height
		local layer1 = CCModelLayerColor:call("create")
		layer1:setAnchorPoint(cc.p(0, 0))
		layer1:setContentSize(cc.size(w, h))
		layer1:setPosition(-w, 0)
		layer1:setOpacity(255)
		layer1:setColor(cc.BLACK)
		layer1:setTouchPriority(-999)
		self.m_layerNode:addChild(layer1)

		layer1 = CCModelLayerColor:call("create")
		layer1:setAnchorPoint(cc.p(0, 0))
		layer1:setPosition(cc.p(self.m_listNode:getContentSize().width * self.m_listNode:getScaleX(), 0))
		layer1:setContentSize(cc.size(w, h))
		layer1:setOpacity(255)
		layer1:setColor(cc.BLACK)
		layer1:setTouchPriority(-999)
		self.m_layerNode:addChild(layer1)
		self.m_arrowNode:setPositionY(self.m_arrowNode:getPositionY()-80)
	end

	self:initPageNode(0)

	return true
end

function ActivityListAdView:onEnter()
	-- MyPrint('function : ActivityListAdView:onEnter called!!')

	self:setSwallowsTouches(true)
	self:setTouchEnabled(true)

	self:onGameTick()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        self:onGameTick()
    end, 3.0, false))
end

function ActivityListAdView:onExit()
	-- MyPrint('function : ActivityListAdView:onExit called!!')

	self:setTouchEnabled(false)

	if nil ~= self.entry then
	    self:getScheduler():unscheduleScriptEntry(self.entry)
	    self.entry = nil
	end
end

function ActivityListAdView:onGameTick()
	-- MyPrint('function : ActivityListAdView:onGameTick called!!')
	
	-- MyPrint("self, ", self)
	-- MyPrint("self.m_data::: ", self.m_data)

	if (#self.m_data <= 1) then
		return
	end
	local addX = 0
	local offSetX = 0
	if ( CCCommonUtilsForLua:call("isIosAndroidPad") == false) then 
		addX = -tableCellW * self.m_direction
		offSetX = math.int((self.m_tabView:getContentOffset().x + addX) / tableCellW) * tableCellW
	else 
		addX = -hd_ad_cell_width * self.m_direction
		offSetX = math.int((self.m_tabView:getContentOffset().x + addX) / hd_ad_cell_width) * hd_ad_cell_width
	end

	local minX = self.m_tabView:minContainerOffset().x
	-- MyPrint("minX , ", minX)
	if (offSetX > -0.00001) then 
		self.m_direction = 1
	elseif (offSetX <= minX) then
		self.m_direction = -1
	end
	if (offSetX > 0) then
		offSetX = 0
	else
	
		if (offSetX < minX) then
			offSetX = minX
		end
	end
	self.m_tabView:setContentOffsetInDuration(cc.p(offSetX, 0), 0.5)
	self:initPageNode(offSetX)
end

function ActivityListAdView:initPageNode(offSetX)
	MyPrint('function : ActivityListAdView:initPageNode called!!', offSetX)

	self.m_pageNode:removeAllChildren()
	local width = 30

	local count = 1
	if #self.m_data > 0 then
		count = #self.m_data
	end
	local m_startX = 0
	if (count%2 == 1) then
		m_startX = -math.int(count/2)*width
	else
		m_startX = -math.int(count/2)*width+width/2
	end
	local dataIndex = math.round(math.abs(offSetX) / tableCellW)
	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then 
		dataIndex = math.round(math.abs(offSetX) / hd_ad_cell_width)
	end
	MyPrint("dataIndex, ", dataIndex)
	for i=0,count - 1 do
		local spr = CCLoadSprite:call("createSprite", "Recharge_fanye.png")
		self.m_pageNode:addChild(spr)
		spr:setPositionX(m_startX+width*i)
		if (dataIndex == i) then
			local sp = CCLoadSprite:call("createSprite", "Recharge_fanye2.png")
			self.m_pageNode:addChild(sp)
			sp:setPositionX(m_startX+width*i)
		end
	end
end

function ActivityListAdView:onTouchBegan(x, y)
	-- MyPrint('function : ActivityListAdView:onTouchBegan called!!')
	self.m_startTouchPt = cc.p(x, y)
	if (isTouchInside(self.m_listNode, x, y)) then
		if nil ~= self.entry then
		    self:getScheduler():unscheduleScriptEntry(self.entry)
		    self.entry = nil
		end
		self.m_x = 9999
		return true
	end
	return false
end

function ActivityListAdView:onTouchMoved(x, y)
	-- MyPrint('function : ActivityListAdView:onTouchMoved called!!')

	if (isTouchInside(self.m_listNode, x, y)) then
		local dx = x - self.m_startTouchPt.x
		local st = false
		if (CCCommonUtilsForLua:call("isIosAndroidPad")) then 
			if (dx > 24 or dx < -24) then 
				st = true
			end
		else 
			if (dx > 10 or dx < -10) then 
				st = true
			end
		end
		if (st) then
			if (self.m_x == 9999) then
				self.m_x = self.m_tabView:getContentOffset().x
			end
			local offX = self.m_x + dx
			local min = self.m_tabView:minContainerOffset().x
			local max = 0
			if (offX > max) then
				offX = max
			end
			if (offX < min) then
				offX = min
			end
			self.m_tabView:setContentOffset(cc.p(offX, 0))
		end
	end
end

function ActivityListAdView:onTouchEnded(x, y)
	-- MyPrint('function : ActivityListAdView:onTouchEnded called!!')

	local addX = -tableCellW/2
	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then 
		addX = -hd_ad_cell_width / 2
	end
	local dx = self.m_startTouchPt.x - x
	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then 
		if (dx > 40) then
			addX = -hd_ad_cell_width
		elseif (dx < -40) then
			addX = 0
		end
	else 
		if (dx > 20) then
			addX = -tableCellW
		elseif (dx < -20) then
			addX = 0
		end
	end
	local offSetX = (math.int((self.m_tabView:getContentOffset().x + addX) / tableCellW)) * tableCellW
	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then 
		offSetX = (math.int((self.m_tabView:getContentOffset().x + addX) / hd_ad_cell_width)) * hd_ad_cell_width
	end
	local minX = self.m_tabView:minContainerOffset().x
	--CCLog("offSetX %d minX %d", offSetX, minX)
	if (offSetX > 0) then
		offSetX = 0
	end
	if (offSetX < minX) then
		offSetX = minX
	end
	self.m_tabView:getContainer():stopAllActions()
	self.m_tabView:setContentOffset(cc.p(offSetX, 0), true)
	if (#self.m_data <= 1) then
		return
	end
	self:initPageNode(offSetX)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        self:onGameTick()
    end, 3.0, false))
end


function ActivityListAdView:tableCellSizeForIndex(table, idx)
	-- MyPrint('function : ActivityListAdView:tableCellSizeForIndex called!!')

	if (idx >= #self.m_data) then
		return 0, 0
	end
	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
		return 1536, 645
	end
	return tableCellW, 250
end

function ActivityListAdView:tableCellAtIndex(table, idx)
	-- MyPrint('function : ActivityListAdView:tableCellAtIndex called!!')

	if (idx >= #self.m_data) then
		return nil
	end

	local cell = table:dequeueCell()
	local pstr = self.m_data[idx + 1]
	if (not pstr) then
		return nil
	end
	if (cell) then
		cell:setData(pstr)
	else
	
		cell = ActivityListAdCell:create(pstr, self.m_listNode)
	end

	return cell
end

function ActivityListAdView:numberOfCellsInTableView(table)
	-- MyPrint('function : ActivityListAdView:numberOfCellsInTableView called!!', "#self.m_data", #self.m_data)

	return #self.m_data
end



-------------class cell
function ActivityListAdCell:create(actId, boundTouchNode)
	-- MyPrint('function : ActivityListAdCell:create called!!')

	local ret = ActivityListAdCell.new(boundTouchNode)
	if ret:init(actId) == false then
		ret = nil
	end
	return ret
end

function ActivityListAdCell:ctor( boundTouchNode)
	self.m_boundTouchNode = boundTouchNode


end

function ActivityListAdCell:init(actId)
	-- MyPrint('function : ActivityListAdCell:init called!!')

	CCLoadSprite:call("doResourceByCommonIndex", 506, true)
	-- local bg = CCBLoadFile("ActivityListAdCell", this, this) --
	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "ActivityListAdCell"
	local bg = CCBReaderLoad(ccbiUrl, proxy, self)
	if nil == bg then
		MyPrint('CCBReaderLoad error!!!' .. ccbiUrl)
		return false
	end
	self:addChild(bg)


	self:setContentSize(self.m_bgNode:getContentSize())
	bg:setContentSize(self.m_bgNode:getContentSize())
	self.m_clipNode = CCClipNode:call("create", self.m_bgNode:getContentSize().width, self.m_bgNode:getContentSize().height)
	self.m_bgNode:addChild(self.m_clipNode)

	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then 
		bg:setPositionY(-90)
		self.m_clipNode:setPositionY(80)
		self.m_textNode:setPositionY(self.m_textNode:getPositionY()+90)
		self:setScale(hd_sc)
	end

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.m_startTouchPt = cc.p(0, 0)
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

	self:setData(actId)
	return true
end

function ActivityListAdCell:setData(actId)
	-- MyPrint('function : ActivityListAdCell:setData called!!')

	self.m_id = actId
	local obj = ActivityController:call("getInstance"):call("getActObj", self.m_id)
	if (not obj) then
		return
	end
	self:onGameTick(0)
	self.m_nameTTF:setString(obj:getProperty("name"))
	self.m_infoTTF:setString(_lang(obj:getProperty("desc_info")))
	self.m_infoTTF:setDimensions(450,0)
	self.m_nameTTF:setColor(cc.c3b(250,250,210))
	self.m_infoTTF:setColor(cc.c3b(255,234,139))
	self.m_timeLabel1:setColor(cc.c3b(255,234,139))
	self.m_timeLabel1:setPositionY(self.m_infoTTF:getPositionY()-self.m_infoTTF:getContentSize().height-5)
	local scaleY = (self.m_nameTTF:getContentSize().height + self.m_timeLabel1:getContentSize().height + self.m_infoTTF:getContentSize().height)/83
	self.m_LabelBG:setScaleY(scaleY)
	local bgImg = nil
	local sf = obj:getAdFrame()
	if (sf) then
		bgImg = cc.Sprite:createWithSpriteFrame(sf)
	else
	
		bgImg = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
	end
	bgImg:setAnchorPoint(cc.p(0, 0))
	self.m_clipNode:removeAllChildren()
	self.m_clipNode:addChild(bgImg)
end

function ActivityListAdCell:onEnter()
	-- MyPrint('function : ActivityListAdCell:onEnter called!!')

	self.touchLayer:setTouchEnabled(true)

	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        self:onGameTick()
    end, 3.0, false))

end

function ActivityListAdCell:onExit()
	-- MyPrint('function : ActivityListAdCell:onExit called!!')

	self.touchLayer:setTouchEnabled(false)
	if nil ~= self.entry then
	    self:getScheduler():unscheduleScriptEntry(self.entry)
	end
end

function ActivityListAdCell:onGameTick()
	-- MyPrint('function : ActivityListAdCell:onGameTick called!!')

	local m_actObj = ActivityController:call("getInstance"):call("getActObj", self.m_id)
	if (m_actObj == nil) then
		return
	end

	self.m_timeLabel1:setString(m_actObj:call("getGameTickStr"))

end

function ActivityListAdCell:onTouchBegan(x, y)
	self.m_startTouchPt = cc.p(x, y)
	if (isTouchInside(self.m_activityAdImg, x, y) and isTouchInside(self.m_boundTouchNode, x, y)) then
		return true
	end
	return false
end

function ActivityListAdCell:onTouchEnded(x, y)
	-- MyPrint('function : ActivityListAdCell:onTouchEnded called!!')

	local dis = 10
	if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
		dis = 24
	end
	if (cc.pGetDistance(cc.p(x, y), self.m_startTouchPt) > dis) then
		return
	end

	-- ActivityController:call("getInstance"):call("shouActUIById", self.m_id)
	ActivityController.getInstance():shouActUIById(self.m_id)
end


return ActivityListAdView
