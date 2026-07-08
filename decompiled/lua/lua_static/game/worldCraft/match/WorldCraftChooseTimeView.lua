-- 选择时间view
local WorldCraftChooseTimeView = class("WorldCraftChooseTimeView",
	function()
		return PopupBaseView:create()
	end
)

function WorldCraftChooseTimeView:create()
	local view = WorldCraftChooseTimeView.new()
	Drequire("game.worldCraft.match.WorldCraftChooseTimeView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function WorldCraftChooseTimeView:initView()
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
	self.ctrl = require("game.worldCraft.match.MatchController").getInstance()

	self.sourceData = {}
	self.chooseIndex = 0
	for k=1, 4 do
		local value = {}
		value.txt = string.format( "%d:00-%d:00", (k-1)*6, k*6)
		value.isChoose = 0
		value.fn = function ()
			self:updateData(k)
		end
		table.insert( self.sourceData, #self.sourceData+1,value)
	end

	self.ui:setTableViewDataSource("m_listTableView", self.sourceData)

	return true
end

function WorldCraftChooseTimeView:updateData(index)
	self.chooseIndex = index
	for k, v in ipairs (self.sourceData) do
		if index == k then
			v.isChoose = 1
		else
			v.isChoose = 0
		end
	end

	local offset = nil
	if self.ui.m_listTableView then
		offset = self.ui.m_listTableView:getContentOffset()
	end
	self.ui:setTableViewDataSource("m_listTableView", self.sourceData)
	if offset then
		self.ui.m_listTableView:setContentOffset(offset)
	end
end

function WorldCraftChooseTimeView:onEnter( )
	
end

function WorldCraftChooseTimeView:onExit( )
	
end

function WorldCraftChooseTimeView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function WorldCraftChooseTimeView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:onClickConfirm()
end

function WorldCraftChooseTimeView:onCloseButtonClick()
	self:onClickConfirm()
end

function WorldCraftChooseTimeView:onClickConfirm()
	if self.chooseIndex > 0 then
		self.ctrl:createTeam(nil, self.chooseIndex)
		self:closeSelf()
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("140273"))
	end
end

return WorldCraftChooseTimeView