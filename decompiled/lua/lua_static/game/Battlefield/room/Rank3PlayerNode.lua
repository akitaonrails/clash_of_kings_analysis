local Rank3PlayerNode = class("Rank3PlayerNode", Drequire("game.CommonPopup.commonRank.CommonRank3PlayerNode"))

function Rank3PlayerNode:create(rank, info, parent)
    local cell = Rank3PlayerNode.new()
    Drequire("game.worldCraft.room.Rank3PlayerNode_ui"):create(cell, 0)
    cell:initNode(rank, info, parent)
    return cell
end

function Rank3PlayerNode:refreshScore()
    local instance = require("game.Battlefield.room.RoomManager").getInstance()
    local phaseName = instance:getPhaseName(self.info.phaseId)
    self.ui.m_powerLabel:setString(getLang(phaseName, self.info.star))

    local icon = instance:getPhaseIcon(self.info.phaseId)
    local sf = CCLoadSprite:call("loadResource", icon .. ".png")
    if sf then 
        self.ui.m_phaseIcon:setSpriteFrame(sf)
        self.ui.m_phaseIcon:setVisible(true)
        CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_phaseIcon, 58, true)

        local x = self.ui.m_powerLabel:getPositionX()
        local size = self.ui.m_powerLabel:getContentSize()
        self.ui.m_phaseIcon:setPositionX(x - size.width / 2 - 30)
    end
end

return Rank3PlayerNode