local SoldierRankPointCell = class("SoldierRankPointCell",cc.Node)

function SoldierRankPointCell:create(info)
    local node = SoldierRankPointCell.new()
    Drequire("game.soldier.soldierRank.SoldierRankPointCell_ui"):create(node)
    node:initInfo(info)
    return node
end

function SoldierRankPointCell:initInfo(info)
    local name = info.Dialog_id
    local value = info.DialogVuale
    self.ui.m_nameLabel:setString(getLang(name))
    self.ui.m_scoreLabel:setString("+"..value)
end

return SoldierRankPointCell