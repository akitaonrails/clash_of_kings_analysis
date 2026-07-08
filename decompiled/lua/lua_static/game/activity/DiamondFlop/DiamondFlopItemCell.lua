
--月基金奖励cell
local SuperClass = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell")
local DiamondFlopItemCell = class("DiamondFlopItemCell", SuperClass)
function DiamondFlopItemCell:create(idx)
    local view = DiamondFlopItemCell.new()
    Drequire("game.activity.DiamondFlop.DiamondFlopItemCell_ui"):create(view, 0)
    view.orgPosy = view.ui.m_rwdNode:getPositionY()
	view.orgScale = view:getScale()
    return view
end
function DiamondFlopItemCell:refreshCell(info, idx)
    self.super.refreshCell(self,info,idx)
    self.ui.m_nodeGet:setVisible(info.isGet)
end
    



return DiamondFlopItemCell