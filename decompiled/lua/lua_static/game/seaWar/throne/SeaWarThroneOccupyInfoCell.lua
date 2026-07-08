-- 新海域王座占领信息cell
local SeaWarThroneOccupyInfoCell = class("SeaWarThroneOccupyInfoCell", function()
        return cc.Layer:create()
    end
)

SeaWarThroneOccupyInfoCell.__index = SeaWarThroneOccupyInfoCell

function SeaWarThroneOccupyInfoCell:create(idx)
    local ret = SeaWarThroneOccupyInfoCell.new()
    require("game.seaWar.throne.SeaWarThroneOccupyInfoCell_ui"):create(ret)
    return ret
end

function SeaWarThroneOccupyInfoCell:refreshCell(info, idx)
    local sprFrameFile = ""
    if tonumber(info.rank) == 1 then
        self.ui.m_sprRank:setVisible(true)
        self.ui.m_lblRank:setVisible(false)
        sprFrameFile = "Alliance_Ranking2.png"
    elseif tonumber(info.rank) == 2 then
        self.ui.m_sprRank:setVisible(true)
        self.ui.m_lblRank:setVisible(false)
        sprFrameFile = "Alliance_Ranking3.png"
    elseif tonumber(info.rank) == 3 then
        self.ui.m_sprRank:setVisible(true)
        self.ui.m_lblRank:setVisible(false)
        sprFrameFile = "Alliance_Ranking4.png"
    else
        self.ui.m_sprRank:setVisible(false)
        self.ui.m_lblRank:setVisible(true)
        self.ui.m_lblRank:setString(tostring(info.rank))
    end
    local ret = CCLoadSprite:call("getSF", sprFrameFile)
    if ret then
        self.ui.m_sprRank:setSpriteFrame(ret)
    end
    self.ui.m_serverName:setString("#" .. tostring(info.server))
    self.ui.m_serverTime:setString(CC_ITOA_K(atoi(info.buildScore)))
end

function SeaWarThroneOccupyInfoCell:onEnterFrame()

end

function SeaWarThroneOccupyInfoCell:onEnter()
    
end

function SeaWarThroneOccupyInfoCell:onExit()
    
end

return SeaWarThroneOccupyInfoCell
