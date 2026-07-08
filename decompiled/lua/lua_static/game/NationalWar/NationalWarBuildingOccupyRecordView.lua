local NationalWarBuildingOccupyRecordView = class("NationalWarBuildingOccupyRecordView",
	function()
		return PopupBaseView:create()
	end
)

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarBuildingOccupyRecordView:create()
	local view = NationalWarBuildingOccupyRecordView.new()
	Drequire("game.NationalWar.NationalWarBuildingOccupyRecordView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function NationalWarBuildingOccupyRecordView:initView()
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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

	nwCtl:requestOccupyData()

	return true
end

function NationalWarBuildingOccupyRecordView:refreshView(dict)
    if dict then
		local tbl = dictToLuaTable(dict)
		if tbl.occupyList then
			local sourceData = tbl.occupyList
			self.ui:setTableViewDataSource("m_listTableView", sourceData)
		end
	end
end

function NationalWarBuildingOccupyRecordView:onEnter( )
	local function callback1(pObj) self:refreshView(pObj) end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "NationalOccupyInfoMsg")
end

function NationalWarBuildingOccupyRecordView:onExit( )
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "NationalOccupyInfoMsg")
end

function NationalWarBuildingOccupyRecordView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function NationalWarBuildingOccupyRecordView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function NationalWarBuildingOccupyRecordView:onCloseButtonClick()
	self:call("closeSelf")
end

return NationalWarBuildingOccupyRecordView