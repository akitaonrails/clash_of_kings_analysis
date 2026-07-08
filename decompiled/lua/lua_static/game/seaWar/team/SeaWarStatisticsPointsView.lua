
-- 新海域阵营统计积分界面
local SeaWarStatisticsPointsView = class("SeaWarStatisticsPointsView",
	function()
		return PopupBaseView:create()
	end
)

function SeaWarStatisticsPointsView:create(params)
	local view = SeaWarStatisticsPointsView.new()
	Drequire("game.seaWar.team.SeaWarStatisticsPointsView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function SeaWarStatisticsPointsView:initView(params)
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

	self.params = params
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()

	local data = {}

	for k, v in pairs(params) do
		local tmp = {score=0, camps={}}
		for _, value in ipairs(v) do 
			tmp.unionId = value.unionId
			local showScore = self.swCtrl:getClientShowPoint(atoi(value.score))
			tmp.score = tmp.score + showScore
			table.insert(tmp.camps, value.campId)
		end
		table.insert(data, tmp)
	end
	table.sort(data, function (a, b)
		return atoi(a.score) > atoi(b.score)
	end)

	self.ui:setTableViewDataSource("m_listTableView", data)
	
	return true
end

function SeaWarStatisticsPointsView:onEnter( )
	
end

function SeaWarStatisticsPointsView:onExit( )
	
end

function SeaWarStatisticsPointsView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function SeaWarStatisticsPointsView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function SeaWarStatisticsPointsView:onCloseButtonClick()
	self:call("closeSelf")
end

return SeaWarStatisticsPointsView