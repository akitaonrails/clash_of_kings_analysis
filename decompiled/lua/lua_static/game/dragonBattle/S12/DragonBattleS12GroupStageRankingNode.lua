local DragonBattleS12GroupStageRankingNode = class("DragonBattleS12GroupStageRankingNode", cc.Layer)

function DragonBattleS12GroupStageRankingNode:create()
    local cell = DragonBattleS12GroupStageRankingNode.new()
    Drequire("game.dragonBattle.S12.DragonBattleS12GroupStageRankingNode_ui"):create(cell, 0)
    return cell
end

function DragonBattleS12GroupStageRankingNode:refreshNode(data, index)
    if index == 1 then
        self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "DBS12_julong12_bg_05.png"))
    elseif index == 2 then
        self.ui.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "DBS12_julong12_bg_06.png"))
    else
        self.ui.m_bg:setVisible(false)
    end

    self.m_height = 19
    for i=#data, 1, -1 do
        local cell = Drequire("game.dragonBattle.S12.DragonBattleS12GroupStageRankingCell"):create()
        cell:refreshCell(data[i], index)
        self.ui.m_content2:addChild(cell)
        if i ~= 1 then
            cell:setPosition(ccp(22, self.m_height))
            if i == 2 then
                self.m_height = self.m_height + 63
            else
                self.m_height = self.m_height + 67
            end
        else
            cell:setPosition(ccp(8, self.m_height))
            self.m_height = self.m_height + 51
        end
    end
    self.ui.m_bg:setPreferredSize(cc.size(636, self.m_height))
end

return DragonBattleS12GroupStageRankingNode