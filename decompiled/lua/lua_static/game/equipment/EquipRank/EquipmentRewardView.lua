local EquipmentRewardView = class("EquipmentRewardView",
	function() 
		return PopupBaseView:create()
	end
)

function EquipmentRewardView:create(rewardTab, index, titleName, tipsDes)
	local view = EquipmentRewardView.new()
	Drequire("game.equipment.EquipRank.EquipmentRewardView_ui"):create(view, 0)
	if view:initView(rewardTab, index, titleName, tipsDes) then
		return view
	end
end

function EquipmentRewardView:initView(rewardTab, index, titleName, tipsDes)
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
function EquipmentRewardView:setExtraPram(extraParam)
	self.extraParam = extraParam
	self.ui.m_btnReward:setVisible(extraParam.isBtnVisible)
	self.ui.m_btnReward:setEnabled(extraParam.isBtnEnabled)
	self.ui.m_tipsLabel:setVisible(extraParam.isBtnVisible == nil )
end
function EquipmentRewardView:onClickReward()
	if self.extraParam and self.extraParam.btnCallBack then
		self.extraParam.btnCallBack()
	end
	self:call("closeSelf")
end
function EquipmentRewardView:onCloseBtnClick()
	self:call("closeSelf")
end

return EquipmentRewardView