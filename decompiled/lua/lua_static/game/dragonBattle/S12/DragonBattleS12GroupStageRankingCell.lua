local DragonBattleS12GroupStageRankingCell = class("DragonBattleS12GroupStageRankingCell", cc.TableViewCell)

function DragonBattleS12GroupStageRankingCell:create()
    local cell = DragonBattleS12GroupStageRankingCell.new()
    Drequire("game.dragonBattle.S12.DragonBattleS12GroupStageRankingCell_ui"):create(cell, 0)
    return cell
end

function DragonBattleS12GroupStageRankingCell:refreshCell(info, idx)
    self.info = info
    self.idx = idx

    local color = cc.c3b(204, 240, 236)

    if self.info.title then
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_rankingNode:setVisible(false)
        self.ui.m_lbTitle:setString(self.info.title)
        if idx == 1 then
            self.ui.m_bg1:setSpriteFrame(CCLoadSprite:call("loadResource", "DBS12_julong12_bg_03.png"))
        else
            self.ui.m_bg1:setSpriteFrame(CCLoadSprite:call("loadResource", "DBS12_julong12_bg_04.png"))
        end
        self.ui.m_bg1:setPreferredSize(cc.size(618, 40))

        self.ui.m_lbTitle:setColor(color)
    else
        self.ui.m_titleNode:setVisible(false)
        self.ui.m_rankingNode:setVisible(true)
        self.ui.m_lbRanking:setString(self.info.rank)
        self.ui.m_lbAlliance:setString("#" .. self.info.serverId .. " " .. self.info.abbr)
        self.ui.m_lbWin:setString(self.info.winTimes)
        self.ui.m_lbScore:setString(self.info.winScore)
        self.ui.m_lbIntegral:setString(self.info.totalScore)

        self.ui.m_lbRanking:setColor(color)
        self.ui.m_lbAlliance:setColor(color)
        self.ui.m_lbWin:setColor(color)
        self.ui.m_lbScore:setColor(color)
        self.ui.m_lbIntegral:setColor(color)
    end
    for i=1,2 do
        self.ui["m_bg"..i]:setVisible(idx ~= 3)
    end
end

return DragonBattleS12GroupStageRankingCell