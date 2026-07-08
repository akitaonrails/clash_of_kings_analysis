-------------------------------------------- RechargeFeedBackCell Start --------------------------------------------
local RechargeFeedBackCell = class("RechargeFeedBackCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

local timeLine = 0.2
function RechargeFeedBackCell:create(idx)
    local ret = RechargeFeedBackCell.new()
    Drequire("game.LiBao.RechargeFeedBack.RechargeFeedBackCell_ui"):create(ret)
    if idx < 5 then
        ret.ui.m_baseNode:setScale(0.01)
        local delayTime = timeLine*idx
        local delay = cc.DelayTime:create(delayTime)
        local s1 = cc.ScaleTo:create(timeLine, 1)
        local sequence = cc.Sequence:create(delay, s1)
        ret.ui.m_baseNode:runAction(sequence)
    end
    return ret
end

function RechargeFeedBackCell:refreshCell(info , idx)
    self.m_info = info
    LibaoCommonFunc.createItemInfoShow(info, self.ui.m_iconNode, 58, self.ui.m_nameLabel, self.ui.m_numLabel, false, true, self.m_info.parent, self.ui.nodeccb)
end

function RechargeFeedBackCell:onEnter()
end

function RechargeFeedBackCell:onExit()
end

-------------------------------------------- RechargeFeedBackCell End --------------------------------------------

return RechargeFeedBackCell