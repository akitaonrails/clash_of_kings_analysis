local RankPlayerTabCell = class("RankPlayerTabCell", Drequire("game.CommonPopup.commonRank.CommonRankPlayerTblCell"))

function RankPlayerTabCell:create(idx)
    local cell = RankPlayerTabCell.new()
    Drequire("game.worldCraft.room.RankPlayerTabCell_ui"):create(cell, 0)
    return cell
end

function RankPlayerTabCell:refreshScore(info)
    local instance = require("game.Battlefield.room.RoomManager").getInstance()
    local phaseName = instance:getPhaseName(info.data.phaseId)
    self.ui.m_numLabel:setString(getLang(phaseName, info.data.star))

    local icon = instance:getPhaseIcon(info.data.phaseId)
    local sf = CCLoadSprite:call("loadResource", icon .. ".png")
    if sf then 
        self.ui.m_phaseIcon:setSpriteFrame(sf)
        CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_phaseIcon, 58, true)

        local x = self.ui.m_numLabel:getPositionX()
        local size = self.ui.m_numLabel:getContentSize()
        self.ui.m_phaseIcon:setPositionX(x - size.width / 2 - 30)
    end
end

return RankPlayerTabCell