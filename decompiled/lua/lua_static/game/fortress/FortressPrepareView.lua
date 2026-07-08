require("game.CommonPopup.ActivityDetailBase")
require("game.fortress.FortressController")
FortressPrepareView = class("FortressPrepareView", ActivityDetailBase)

function FortressPrepareView:ctor( id, textId )
	ActivityDetailBase.ctor(self, id)
	self.v_textId = textId
	CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	CCLoadSprite:call("loadDynamicResourceByName", "fortress_face")

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "FortressPrepareView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

	registerNodeEventHandler(self)
	self:refreshView()
end

function FortressPrepareView:onEnterFrame(  )
	local obj = self:getObj()
	if nil == obj then
		return
	end

	self.m_timeLabel2:setString("")
	local now = GlobalData:call("getWorldTime")
	local target = obj:getProperty("endTime")
	local left = target - now
	left = math.max(0, left)
	self.m_timeLabel1:setString(format_time(left))

	-- 170102={0}后匹配完成
	-- 170970={0}后开始匹配
	-- 170971={0}后活动开始
	local stage = FortressController.getInstance():getCurStage()
	if stage == 2 then
		self.m_timeLabel2:setString(getLang("170971", ""))
	elseif stage == 0 then
		self.m_timeLabel2:setString(getLang("170970", ""))
	elseif stage == 1 then
		self.m_timeLabel2:setString(getLang("170102", ""))
	end

	local total = self.m_timeLabel1:getContentSize().width + self.m_timeLabel2:getContentSize().width
	self.m_timeLabel1:setPositionX((538.0 - total) * 0.5)
	self.m_timeLabel2:setPositionX(self.m_timeLabel1:getPositionX() + self.m_timeLabel1:getContentSize().width)
end

function FortressPrepareView:onEnter(  )
	if not self.v_textId then
		self:onEnterFrame()
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
			self:onEnterFrame()
		end, 1.0, false))
		local function onPointDataBack( ref )
			self:refreshView()
		end
		local handler1 = self:registerHandler(onPointDataBack)
		CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "msg_fortress_point_data_back")
	end
end

function FortressPrepareView:onExit(  )
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_fortress_point_data_back")
end

function FortressPrepareView:refreshView(  )
	local stage = FortressController.getInstance():getCurStage()
	if stage > 2 then
		return
	end

	self.countryData = FortressController.getInstance().countryData
	if self.countryData then
		local size = #self.countryData
		if size >= 2 then
			self.m_vsNode:setVisible(false)
			local listViewSize = self.m_nodeDes:getContentSize()
			if nil == self.m_tabView then
				local delegate = {}
				delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
				delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
				delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
				delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

				self.m_tabView = require("game.utility.TableViewMultiCol").new(listViewSize)
				self.m_tabView:setDelegate(delegate)
				self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
				self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
				self.m_nodeDes:addChild(self.m_tabView)
			end
			self.m_tabView:reloadData()
			if size == 2 then
				self.m_tabView:setContentOffset(cc.p(0, (listViewSize.height - 160) / 2))
			end
			if size >= 5 then
				self.m_timeLabel1:setPositionY(120)
				self.m_timeLabel2:setPositionY(120)
				self.m_tabView:setTouchEnabled(true)
			else
				self.m_tabView:setTouchEnabled(false)
			end
		elseif size >= 1 then
			self.m_vsNode:setVisible(true)
			self.m_leftCountryLabel:setString(tostring(self.countryData[1].name or ""))
			-- 添加远征连胜星级
			if CCCommonUtilsForLua:call("isFunOpenByKey", "country_star") then
				if self.countryData[1] then
					local param1 = {num = tonumber(self.countryData[1].countryStar) or 0,scale = 0.45,parent = self.m_leftCountryStarNode}
					Drequire("game.fortress.ExpeditionStarNode"):create(param1)
				end
			end

			if stage == 0 then
				self.m_rightCountryLabel:setString(getLang("170946"))-- 170946=等待匹配
			else
				self.m_rightCountryLabel:setString(getLang("140008"))-- 140008=匹配对手中
			end
		end
	else
		self.m_vsNode:setVisible(true)
		if stage == 0 then
			self.m_leftCountryLabel:setString(getLang("170946"))-- 170946=等待匹配
			self.m_rightCountryLabel:setString(getLang("170946"))-- 170946=等待匹配
		else
			self.m_leftCountryLabel:setString(getLang("140008"))-- 140008=匹配对手中
			self.m_rightCountryLabel:setString(getLang("140008"))
		end
	end

	self:onEnterFrame()
end

function FortressPrepareView:gridSizeForTable( tab, idx )
	return 180, 160
end

function FortressPrepareView:gridAtIndex( tab, idx )
	if idx >= #self.countryData then 
		return nil
	end
    idx = idx + 1
	local cell = tab:dequeueGrid()
	local data = self.countryData[idx]
	data.isSelect = false
	data.parent = nil
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:refreshCell(data, idx) end
	else
	 	local node = Drequire("game.fortress.FortressKingdomCell"):create(data, idx)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end

	return cell
end

function FortressPrepareView:numberOfCellsInTableView( tab )
	return math.ceil(#self.countryData / 2)
end

function FortressPrepareView:numberOfGridsInCell( multiTable )
	return 2
end