-- 文明商团支线任务列表
local CivilizedBusinessGroupSingleTaskView = class("CivilizedBusinessGroupSingleTaskView",
	function()
		return PopupBaseView:create()
	end
)

function CivilizedBusinessGroupSingleTaskView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "CivilizedBusinessGroup_face")
	local view = CivilizedBusinessGroupSingleTaskView.new()
	Drequire("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupSingleTaskView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function CivilizedBusinessGroupSingleTaskView:initView()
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

	self.cbgCtrl = require("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupController").getInstance()

	self:setView()

	return true
end

function CivilizedBusinessGroupSingleTaskView:setView()
	self.m_params = self.cbgCtrl.m_subTasktbl
	if #self.m_params > 0 then
		local linkTaskId = self.m_params[1].curLinkId
		local name = CCCommonUtilsForLua:call("getPropByIdGroup", "business_task", linkTaskId, "name")
		self.ui.m_titleLabel:setString(getLang(name))
	end
	-- dump(self.m_params, "CivilizedBusinessGroupSingleTaskView:setView", 10)
	self.ui:setTableViewDataSource("m_listTableView", self.m_params)
end

function CivilizedBusinessGroupSingleTaskView:refreshView()
	self.m_params = self.cbgCtrl.m_subTasktbl
	local offset = nil
	if self.ui.m_listTableView then
        offset = self.ui.m_listTableView:getContentOffset()
	end
    if offset then
        self.ui.m_listTableView:setContentOffset(offset)
	end
	self.ui:setTableViewDataSource("m_listTableView", self.m_params)
end

function CivilizedBusinessGroupSingleTaskView:onEnter( )
	registerScriptObserver(self, self.refreshView, "MsgCivilizedBusinessGroupRefreshSingleTaskView")
	registerScriptObserver(self, self.onCloseButtonClick, "MsgCivilizedBusinessGroupCloseSingleTaskView")
end

function CivilizedBusinessGroupSingleTaskView:onExit( )
	unregisterScriptObserver(self, "MsgCivilizedBusinessGroupRefreshSingleTaskView")
	unregisterScriptObserver(self, "MsgCivilizedBusinessGroupCloseSingleTaskView")
end

function CivilizedBusinessGroupSingleTaskView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function CivilizedBusinessGroupSingleTaskView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function CivilizedBusinessGroupSingleTaskView:onCloseButtonClick()
	self:call("closeSelf")
end

return CivilizedBusinessGroupSingleTaskView