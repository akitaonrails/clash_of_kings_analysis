--7日签到好礼界面
local SpuerClass = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell")
local SignGiftActRewardCell = class("SignGiftActRewardCell", SpuerClass)

function SignGiftActRewardCell:create()
	local view = SignGiftActRewardCell.new()
	Drequire("game.activity.SignGiftAct.SignGiftActRewardCell_ui"):create(view, 0)
	view.orgPosy = view.ui.m_rwdNode:getPositionY()
	view.orgScale = view:getScale()
	return view
end

function SignGiftActRewardCell:refreshCell(info, idx)
	self.super.refreshCell(self,info,idx)
	self.ui.m_sprDuihao:setVisible(info.isGet)
	self.ui.m_sprLock:setVisible(info.isBuy ~= nil and info.isBuy == false)
end


return SignGiftActRewardCell