local FunApplyEntryView = class("FunApplyEntryView", Drequire("game.worldCraft.match.ApplyEntryView"))

function FunApplyEntryView:create()
    return FunApplyEntryView.new()
end

function FunApplyEntryView:initOther()
    -- self.ui.m_rewardNode:setVisible(false)
    self.ui.m_titleTxt:setString(getLang("671071"))
end

function FunApplyEntryView:apply(room)
    self.ctrl:apply(room, true)
    self:call("closeSelf")
end

return FunApplyEntryView