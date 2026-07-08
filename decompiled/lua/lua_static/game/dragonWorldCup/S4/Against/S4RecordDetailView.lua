-- 世界杯S4对战详细信息
local S4RecordDetailView = class("S4RecordDetailView",
	function()
		return PopupBaseView:create()
	end
)

function S4RecordDetailView:create(params)
	local view = S4RecordDetailView.new()
	Drequire("game.dragonWorldCup.S4.Against.S4RecordDetailView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function S4RecordDetailView:initView(params)
	self.params = params

	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	self:getData()
	return true
end

function S4RecordDetailView:getData()
	utils.requestServer('dragonBattle8.groupTeamDetail', {{"group",CCInteger:create(self.params)}}, nil, function ( tbl )
		-- dump( tbl, 'dragonBattle8.groupTeamDetail,,,' , 10)
		local source_data = {{}}
		for k, v in ipairs(tbl.teams or {}) do
			table.insert( source_data, #source_data+1, v )
		end
		self.ui:setTableViewDataSource("m_listTableView", source_data)
	end )
end

function S4RecordDetailView:onEnter( )
	
end

function S4RecordDetailView:onExit( )
	
end

function S4RecordDetailView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function S4RecordDetailView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

return S4RecordDetailView