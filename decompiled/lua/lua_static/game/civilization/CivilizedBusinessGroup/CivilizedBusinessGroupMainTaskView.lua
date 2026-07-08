-- 文明商团主线任务列表
local CivilizedBusinessGroupMainTaskView = class("CivilizedBusinessGroupMainTaskView",
	function()
		return PopupBaseView:create()
	end
)

function CivilizedBusinessGroupMainTaskView:create(params)
	CCLoadSprite:call("loadDynamicResourceByName", "CivilizedBusinessGroup_face")
	local view = CivilizedBusinessGroupMainTaskView.new()
	Drequire("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupMainTaskView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function CivilizedBusinessGroupMainTaskView:initView(params)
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

	self.m_params = params
	self:refreshView()

	return true
end

function CivilizedBusinessGroupMainTaskView:refreshView()
	-- dump(self.m_params, "CivilizedBusinessGroupMainTaskCell:refreshView", 10)
	self.ui:setTableViewDataSource("m_listTableView", self.m_params)
end

function CivilizedBusinessGroupMainTaskView:onEnter( )
	registerScriptObserver(self, self.closeSelf, "MsgCivilizedBusinessGroupCloseMainTaskView")
end

function CivilizedBusinessGroupMainTaskView:onExit( )
	unregisterScriptObserver(self, "MsgCivilizedBusinessGroupCloseMainTaskView")
end

function CivilizedBusinessGroupMainTaskView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function CivilizedBusinessGroupMainTaskView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function CivilizedBusinessGroupMainTaskView:onCloseButtonClick()
	self:call("closeSelf")
end

return CivilizedBusinessGroupMainTaskView