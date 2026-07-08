--[[ 
    领主死斗：战斗列表单元格
    2020-3-16   Awen
 ]]
local FightDeathVoteListCell = class("FightDeathVoteListCell", function() return cc.Layer:create() end)

function FightDeathVoteListCell:create()
    local view = FightDeathVoteListCell.new()
    Drequire("game.fightDeath.FightDeathVoteListCell_ui"):create(view)
    return view
end

function FightDeathVoteListCell:refreshCell(info, idx)
    if info then
        -- 9900322=领主{0}支持了领主{1}人气值{2}
        self.ui.m_label:setString(getLang("9900322", info.supporter, info.suffSupporter, info.popularity))
    end
end

return FightDeathVoteListCell