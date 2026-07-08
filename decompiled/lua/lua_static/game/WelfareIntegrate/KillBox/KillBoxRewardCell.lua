local KillBoxRewardCell = class("KillBoxRewardCell",
    function()
        return cc.Layer:create()
    end
)
KillBoxRewardCell.__index = KillBoxRewardCell

function KillBoxRewardCell:create()
    local ret = KillBoxRewardCell.new()
    Drequire("game.WelfareIntegrate.KillBox.KillBoxRewardCell_ui"):create(ret)
    return ret
end

function KillBoxRewardCell:refreshCell(info, idx)
	LibaoCommonFunc.createItemInfoShow({type=0, itemId=info.value.id, num=info.value.num}, self.ui.m_nodeItem, 80, nil, self.ui.m_iconNumLabel, nil, true)
end

return KillBoxRewardCell