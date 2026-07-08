local LocalMainNode = class("LocalMainNode", Drequire("game.flower.MainNode"))

function LocalMainNode:initUI()
--    self.ui.m_knightNode:setVisible(false)
end

function LocalMainNode:reqData()
    self.ctrl:getLocalData()
end

return LocalMainNode