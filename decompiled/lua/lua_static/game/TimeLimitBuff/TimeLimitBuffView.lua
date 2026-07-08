local TimeLimitBuffView = class("TimeLimitBuffView",
	function()
		return PopupBaseView:create() 
	end
)

local TimeLimitBuffCell = class("TimeLimitBuffCell",
	function (  )
		return cc.TableViewCell:create()
	end
)

--------------------------------TimeLimitBuffView Start--------------------------------
function TimeLimitBuffView:ctor(  )
	self.m_data = {}
end

function TimeLimitBuffView.create()
	local view  = TimeLimitBuffView.new()
	if(view:initView()) then 
		return view
	end
	return nil
end

function TimeLimitBuffView:initView(  )
	self:init(true, 0)
	self:setHDPanelFlag(true)

	CCLoadSprite:call("doResourceByCommonIndex", 105, true)
	CCLoadSprite:call("doResourceByCommonIndex", 5, true)
	CCLoadSprite:call("loadDynamicResourceByName", "science")
	CCLoadSprite:call("loadDynamicResourceByName", "equipment")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")

	self:setContentSize(cc.Director:getInstance():getIFWinSize())

	local proxy = cc.CCBProxy:create()
	local ccbiUrl = "TimeLimitBuffView.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	if node == nil then 
		MyPrint("TimeLimitBuffView loadccbi error")
		return false
	end

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self:registerScriptHandler(onNodeEvent)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType,x,y )
		-- body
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




	
	self:addChild(node)
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		self.m_middleNode:setScale(2)
	end
	self.m_titleLabel:setString(getLang("113233"))
	self.m_desLabel1:setString(getLang("113234"))
	self.m_desLabel2:setString(getLang("113235"))

	self.m_listNode:removeAllChildren()

	local TimeLimitBuffManager = require("game.TimeLimitBuff.TimeLimitBuffManager").getInstance()
	self.m_data = TimeLimitBuffManager:getBuffData() or {}

	if #self.m_data == 0 then
		return false
	end
	self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
	
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:setPosition(cc.p(0, 0))
	self.m_tableView:setAnchorPoint(cc.p(0, 0))
	self.m_listNode:addChild(self.m_tableView)
	return true
end
function TimeLimitBuffView:onEnter()
	self.m_tableView:reloadData()

	local mindy = self.m_tableView:minContainerOffset().y
	local dy = self.m_tableView:getContentOffset().y
	if (dy < mindy) then
		self.m_tableView:setContentOffset(ccp(0, mindy))
	end
	
end

function TimeLimitBuffView:onExit()
end


function TimeLimitBuffView:onTouchBegan( x, y )
	-- body
	if isTouchInside(self.m_touchNode, x, y) == false then
		return true
	end
	return false
end

function TimeLimitBuffView:onTouchEnded( x, y )
	-- body
	if isTouchInside(self.m_touchNode, x, y) == false then
		self:call("closeSelf")
	end
end

function TimeLimitBuffView:cellSizeForTable( table, idx )
	-- body
	return 520, 135
end
function TimeLimitBuffView:tableCellAtIndex(table, idx)
	if idx >= #self.m_data then
		return nil
	end
	local cell = table:dequeueCell()
	if cell then
		cell:setData(self.m_data[idx + 1])
	else
		cell = TimeLimitBuffCell.create(self.m_data[idx+1])
	end
	return cell
end

function TimeLimitBuffView:numberOfCellsInTableView(table)
	-- body
	return #self.m_data
end

function TimeLimitBuffView:onCloseBtnClick(  )
	self:call("closeSelf")
end

--------------------------------TimeLimitBuffView End--------------------------------



--------------------------------TimeLimitBuffCell Start--------------------------------
function TimeLimitBuffCell.create(data)
	-- body
	
	local node = TimeLimitBuffCell.new()
	if (node:initNode(data)) then
		return node
	end
	return nil
end

function TimeLimitBuffCell:initNode(data)
	-- body
	local proxy = cc.CCBProxy:create()
   	local ccbiUrl = "TimeLimitBuffCell.ccbi"
   	local node = CCBReaderLoad(ccbiUrl, proxy, self)
   	if node == nil then 
   		MyPrint("TimeLimitBuffCell loadccbi error")
   		return false
   	end
   	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		elseif event == "cleanup" then
			--self:cleanup()
		end
	end
	node:registerScriptHandler(onNodeEvent)
   	self:addChild(node)
   	self:setData(data)
   	return true
end
function TimeLimitBuffCell:setData(data)
	self.m_iconNode:removeAllChildren()
	if nil == data then
		MyPrint("data == nil !!!")
		return 
	end
	local sp = CCLoadSprite:call("createSprite", data.buff_icon .. ".png")
	self.m_iconNode:addChild(sp)
	CCCommonUtilsForLua:call("setSpriteMaxSize", sp, 90, true)

	self.m_nameLabel:setString(getLang(data.buff_name))
	local decArr = data.buff_dec:split("|")
	self.m_detailLabel:setString(getLang(decArr[1],decArr[2]))
	MyPrint("TimeLimitBuffCell:setData",data.buff_effect)
	self.m_buffNum = tonumber(data.buff_effect)
	self.m_remainTime = (GlobalData:call("getEndTimeByStatus", tonumber(data.buff_effect)) - getWorldTime())
	self.m_timeLabel:setColor(cc.c3b(0, 255, 0))
	self.m_timeLabel:setString(getLang("105805", format_time(self.m_remainTime)))
end


function TimeLimitBuffCell:onEnter()
	self:onEnterFrame(0)
	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false))
end
   
function TimeLimitBuffCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function TimeLimitBuffCell:onEnterFrame( dt )
	
	self.m_remainTime = (GlobalData:call("getEndTimeByStatus", self.m_buffNum) - getWorldTime())
	-- MyPrint("TimeLimitBuffCell:onEnterFrame", self.m_remainTime)
	if self.m_remainTime >= 0 then
		self.m_timeLabel:setString(getLang("105805", format_time(self.m_remainTime)))
	end
end

--------------------------------TimeLimitBuffCell End--------------------------------
return TimeLimitBuffView