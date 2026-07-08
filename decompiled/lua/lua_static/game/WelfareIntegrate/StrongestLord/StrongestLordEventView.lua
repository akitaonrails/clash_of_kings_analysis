--[[
    StrongestLordEventView
    最强领主-活动主页面-获取积分途径
]]

local StrongestLordEventView = class("StrongestLordEventView",
	function() 
		return PopupBaseView:create()
	end
)

function StrongestLordEventView:create(eventArr)
	local view = StrongestLordEventView.new()
	Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordEventView_ui"):create(view, 0)
	if view:initView(eventArr) then
		return view
	end
end

function StrongestLordEventView:initView(eventArr)
	-- self.m_eventArr = eventArr
	self.ui.m_titleLabel:setString(getLang("165226")) --165226=如何获取积分
	self.ui:setTableViewDataSource("m_listTableView", eventArr)
	return true
end

function StrongestLordEventView:onCloseBtnClick()
	self:call("closeSelf")
end

return StrongestLordEventView