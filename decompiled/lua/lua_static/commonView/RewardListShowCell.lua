-------------------------------------------- RewardListShowCell Start --------------------------------------------
local RewardListShowCell = class("RewardListShowCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function RewardListShowCell:create(idx)
    local ret = RewardListShowCell.new()
    Drequire("game.activity.NewbeeCastle.NewbeeCastlePopupCell_ui"):create(ret)
    -- ret.ui.nodeccb:setPositionY(-10)
    -- registerTouchHandler(ret)
    -- ret:setTouchEnabled(true)
    -- ret:setSwallowsTouches(false)

    return ret
end

function RewardListShowCell:refreshCell(info , idx)
    self.m_info = info
    
    self.ui.m_iconNode:removeAllChildren()
    if not info.reward.type then
        LibaoCommonFunc.createItemInfoShow(info.reward, self.ui.m_iconNode, 60, self.ui.m_nameLabel, self.ui.m_numLabel,nil,true)
        return
    end
    LibaoCommonFunc.createRewardItemTouchNode({
            reward = info.reward,
            iconNode = self.ui.m_iconNode,
            iconSize = 60,
            nameLabel = self.ui.m_nameLabel,
            numLabel = self.ui.m_numLabel,
            touchParentNode = info.touchParentNode
        })
end

function RewardListShowCell:onEnter()
end

function RewardListShowCell:onExit()
end

-------------------------------------------- RewardListShowCell End --------------------------------------------

return RewardListShowCell