local NationalWarFightServerCell =
    class(
    "NationalWarFightServerCell",
    function()
        return cc.Layer:create()
    end
)

NationalWarFightServerCell.__index = NationalWarFightServerCell

function NationalWarFightServerCell:create(idx)
    local ret = NationalWarFightServerCell.new()
    require("game.NationalWar.NationalWarFightServerCell_ui"):create(ret)
    return ret
end

function NationalWarFightServerCell:refreshCell(info, idx)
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
    self.ui.m_serverName:setString("#" .. tostring(info.serverId))
    self.m_occupyTime = tonumber(info.time)
    self.ui.m_serverTime:setString(format_time((self.m_occupyTime)/1000))
end

function NationalWarFightServerCell:onEnterFrame()

end

function NationalWarFightServerCell:onEnter()
    
end

function NationalWarFightServerCell:onExit()
    
end

return NationalWarFightServerCell
