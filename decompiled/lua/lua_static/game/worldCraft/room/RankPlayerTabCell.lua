local RankPlayerTabCell = class("RankPlayerTabCell", Drequire("game.CommonPopup.commonRank.CommonRankPlayerTblCell"))

function RankPlayerTabCell:create(idx)
    local cell = RankPlayerTabCell.new()
    Drequire("game.worldCraft.room.RankPlayerTabCell_ui"):create(cell, 0)
    return cell
end

function RankPlayerTabCell:refreshScore(info)
    local instance = require("game.worldCraft.room.RoomController").getInstance()
    local phaseName = instance:getPhaseName(info.data.phaseId, info.data.star)
    self.ui.m_numLabel:setString(phaseName)

    local icon = instance:getPhaseSmallIcon(info.data.phaseId)
    local sf = CCLoadSprite:call("loadResource", icon)
    if sf then 
        self.ui.m_phaseIcon:setSpriteFrame(sf)
    end
end

return RankPlayerTabCell