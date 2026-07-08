
-- 海战主界面信息详情界面
local SW_MainInfoDetailView = class("SW_MainInfoDetailView",
	function()
		return PopupBaseView:create()
	end
)

function SW_MainInfoDetailView:create(params)
	local view = SW_MainInfoDetailView.new()
	Drequire("game.seaWar.SW_MainInfoDetailView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function SW_MainInfoDetailView:initView(params)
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
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	
	if params.needRequest then
		self.swCtrl:reqFightKingBuffInfo()
	else
		self.ui:setTableViewDataSource("m_tableView", params)
	end
	
	return true
end

function SW_MainInfoDetailView:refreshView(data)
	local showData = {}
	if data.buff then
		local xmlData = CCCommonUtilsForLua:getGroupByKey("sa_buff_name")
		if xmlData then
			for k, v in pairs(data.buff) do
				local tmp = {}
				for _, value in pairs(xmlData) do
					if value.buffid == k then
						tmp.buff_type = value.type
						tmp.buff_dialog = value.buff_dialog
						tmp.buff_num = v
						tmp.id = value.id
						table.insert(showData, tmp)
						break
					end
				end
			end
		end
	end
	table.sort(showData, function (a, b)
		return atoi(a.id) < atoi(b.id)
	end)
	self.ui:setTableViewDataSource("m_tableView", showData)
end

function SW_MainInfoDetailView:onEnter( )
	gNotifierCenter:listen("MsgUpdateFightKingBuffInfo", self.refreshView, self)
end

function SW_MainInfoDetailView:onExit( )
	gNotifierCenter:ignoreScope(self)
end

function SW_MainInfoDetailView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function SW_MainInfoDetailView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function SW_MainInfoDetailView:onCloseButtonClick()
	self:call("closeSelf")
end

return SW_MainInfoDetailView