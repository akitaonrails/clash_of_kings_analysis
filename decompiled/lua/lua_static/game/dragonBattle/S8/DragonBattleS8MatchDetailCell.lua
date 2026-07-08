-- 巨龙s8匹配信息
local DragonBattleS8MatchDetailCell =class("DragonBattleS8MatchDetailCell",
    function()
        return cc.Layer:create()
    end
)

DragonBattleS8MatchDetailCell.__index = DragonBattleS8MatchDetailCell

function DragonBattleS8MatchDetailCell:create(idx)
    local ret = DragonBattleS8MatchDetailCell.new()
    Drequire("game.dragonBattle.S8.DragonBattleS8MatchDetailCell_ui"):create(ret)
    return ret
end

function DragonBattleS8MatchDetailCell:refreshCell(info, idx)
    self.ui.m_lbl1:setString(info.des1)
    self.ui.m_lbl2:setString(info.des2)
    
end

function DragonBattleS8MatchDetailCell:onEnterFrame()

end

function DragonBattleS8MatchDetailCell:onEnter()
    
end

function DragonBattleS8MatchDetailCell:onExit()
    
end

return DragonBattleS8MatchDetailCell
