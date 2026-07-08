local HolyLandFactionKingdomCell = class("HolyLandFactionKingdomCell", cc.Node)

function HolyLandFactionKingdomCell:create()
    local cell = HolyLandFactionKingdomCell.new()
    Drequire("game.holyland.ui.HolyLandFactionKingdomCell_ui"):create(cell, 0)
    return cell
end

function HolyLandFactionKingdomCell:updateInfo(data)
    self.ui.m_pKingdomRankingLabel:setString(tostring(data.ranking))
    -- self.ui.m_pKingdomIcon:setSpriteFrame()
    self.ui.m_pKingdomName:setString(data.kingdomName)
    self.ui.m_pKingdomPower:setString(tostring(data.kingdomPower))

    local index = clampForScalar(data.ranking, 1, 3)
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pRewardBtn, "shengyu_zhenyin_baoxiang"..index..".png")
end

function HolyLandFactionKingdomCell:onRewardBtnClicked()

end

return HolyLandFactionKingdomCell