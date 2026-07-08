--[[
    StrongestLordRankRewardView_v2021
    最强领主-准备页面-奖励预览
]]

local StrongestLordRankRewardView_v2021 = class("StrongestLordRankRewardView_v2021",
	function() 
		return PopupBaseView:create()
	end
)

function StrongestLordRankRewardView_v2021:create(rewardTab, index, titleName, tipsDes)
	local view = StrongestLordRankRewardView_v2021.new()
	Drequire("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordRankRewardView_v2021_ui"):create(view, 0)
	if view:initView(rewardTab, index, titleName, tipsDes) then
		return view
	end
end

function StrongestLordRankRewardView_v2021:initView(rewardTab, index, titleName, tipsDes)
	if titleName then
		self.ui.m_titleLabel:setString(titleName)
	else
		self.ui.m_titleLabel:setString(getLang("102139"))
	end
	if tipsDes then
		self.ui.m_tipsLabel:setString(tipsDes)
	else
		self.ui.m_tipsLabel:setString(getLang("221122"))
	end
	
	self.ui:setTableViewDataSource("m_listTableView", rewardTab)
	local offsetIndex = #rewardTab - index
	local height = self.ui.m_listNode:getContentSize().height
	local offset = height - offsetIndex * 60
	local maxOffset = 0
	local minOffset = height - self.ui.m_listTableView:getContentSize().height
	if offset > maxOffset then
		offset = maxOffset
	end
	if offset < minOffset then
		offset = minOffset
	end
	self.ui.m_listTableView:setContentOffset(cc.p(0, offset))
	return true
end

function StrongestLordRankRewardView_v2021:onCloseBtnClick()
	self:call("closeSelf")
end

return StrongestLordRankRewardView_v2021