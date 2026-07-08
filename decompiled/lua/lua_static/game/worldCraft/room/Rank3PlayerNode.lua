local Rank3PlayerNode = class("Rank3PlayerNode", Drequire("game.CommonPopup.commonRank.CommonRank3PlayerNode"))

function Rank3PlayerNode:create(rank, info, parent)
    local cell = Rank3PlayerNode.new()
    Drequire("game.worldCraft.room.Rank3PlayerNode_ui"):create(cell, 0)
    cell:initNode(rank, info, parent)
    return cell
end

function Rank3PlayerNode:refreshScore()
    local instance = require("game.worldCraft.room.RoomController").getInstance()
    local phaseName = instance:getPhaseName(self.info.phaseId, self.info.star)
    self.ui.m_powerLabel:setString(phaseName)

    local icon = instance:getPhaseSmallIcon(self.info.phaseId)
    local sf = CCLoadSprite:call("loadResource", icon)
    if sf then 
        self.ui.m_phaseIcon:setSpriteFrame(sf)
        self.ui.m_phaseIcon:setVisible(true)
    end
end

return Rank3PlayerNode