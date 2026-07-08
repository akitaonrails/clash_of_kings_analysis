local BuildGatherNode = class("BuildGatherNode", cc.Node)

function BuildGatherNode:ctor(data, mini)
    Drequire("game.worldCraft.battle.BuildGatherNode_ui"):create(self, 0)
    self:refreshNode(data.now, data.max)
    if mini then self:miniMode() end
end

function BuildGatherNode:refreshNode(now, max)
    self.ui.m_gatherText:setString(getLang("180037", now, max))
end

function BuildGatherNode:miniMode()
    self.ui.m_iconSp:setScale(0.6)
    self.ui.m_tipNode:setVisible(false)
end

return BuildGatherNode