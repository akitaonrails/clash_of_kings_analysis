-------------------------------------------- ConsumeActivityPointCell Start --------------------------------------------
local ConsumeActivityPointCell = class("ConsumeActivityPointCell", function()
    return cc.Layer:create()
end)

function ConsumeActivityPointCell:create(idx)
    local ret = ConsumeActivityPointCell.new()
    Drequire("game.activity.consumePoint.ConsumeActivityPointCell_ui"):create(ret)
    ret.ui.nodeccb:setPositionY(-10)
    return ret
end

function ConsumeActivityPointCell:refreshCell(info , idx)
    self.ui.m_curPointLbl:setString(getLang("9401200", info.level))

    if info.isGet then
        self.ui.m_rewardEmptySp:setVisible(true)
        self.ui.m_rewardSp:setVisible(false)
        self.ui.m_progress:setVisible(true)
    else
        self.ui.m_rewardEmptySp:setVisible(false)
        self.ui.m_rewardSp:setVisible(true)
        self.ui.m_progress:setVisible(false)
    end
    self.m_info = info
end

function ConsumeActivityPointCell:onEnter()
end

function ConsumeActivityPointCell:onExit()
end

-------------------------------------------- ConsumeActivityPointCell End --------------------------------------------

return ConsumeActivityPointCell