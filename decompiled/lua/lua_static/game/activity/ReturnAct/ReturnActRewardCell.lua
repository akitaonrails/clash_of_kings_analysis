--7日签到好礼界面
local SpuerClass = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell")
local ReturnActRewardCell = class("ReturnActRewardCell", SpuerClass)

function ReturnActRewardCell:create()
	local view = ReturnActRewardCell.new()
	Drequire("game.activity.ReturnAct.ReturnActRewardCell_ui"):create(view, 0)
	view.orgPosy = view.ui.m_rwdNode:getPositionY()
	view.orgScale = view:getScale()
	return view
end

function ReturnActRewardCell:refreshCell(info, idx)
	if info.boxProgressReward then
	   info.pic = "ReturnAct_huoyue.png"
	   info.name = getLang("52247473")
	   info.desc = getLang("52247474")
	   LibaoCommonFunc.createItemInfoShow(info, self.ui.m_iconSpNode, 94, nil, nil, nil, true)
	   self.ui.m_iconNumLabel:setString("x"..info.boxProgressReward)
	   return
	end
	self.super.refreshCell(self,info,idx)
	if info.isReward then
		self.ui.m_sprDuihao:setVisible(info.isReward == "1")
		--self.ui.m_sprGuang:setVisible( info.isReward == "0" and info.isLogin == "1")
	end
end


return ReturnActRewardCell