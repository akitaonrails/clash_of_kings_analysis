-- 世界杯S4匹配信息
local S4MatchDetailCell =class("S4MatchDetailCell",
    function()
        return cc.Layer:create()
    end
)

S4MatchDetailCell.__index = S4MatchDetailCell

function S4MatchDetailCell:create(idx)
    local ret = S4MatchDetailCell.new()
    Drequire("game.dragonWorldCup.S4.Against.S4MatchDetailCell_ui"):create(ret)
    return ret
end

function S4MatchDetailCell:refreshCell(info, idx)
    self.ui.m_lbl1:setString(info.des1)
    self.ui.m_lbl2:setString(info.des2)
    
end

function S4MatchDetailCell:onEnterFrame()

end

function S4MatchDetailCell:onEnter()
    
end

function S4MatchDetailCell:onExit()
    
end

return S4MatchDetailCell
