--排行榜积分规则cell
local knightActRankScoreCell = class("knightActRankScoreCell",function (  )
    return CCTableViewCell:new()
end)

local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

function knightActRankScoreCell:ctor( )
    utils.getExtendClass( "Template_ui" ):create(self,"knightActRankScoreCell.ccbi",0,nil,true,{})
end

function knightActRankScoreCell:refreshCell(info, idx)
    self.ui.m_bgSpr1:setVisible(idx%2 == 0)
    self.ui.m_bgSpr2:setVisible(not (idx%2 == 0))
    self.ui.m_titleLabel:setString(getLang(info.name).."+"..info.subLevel)
    self.ui.m_addValueLbl:setString("+"..info.rank_score)
end

return knightActRankScoreCell