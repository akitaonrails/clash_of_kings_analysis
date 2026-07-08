local FactionDonateRankCell = class("FactionDonateRankCell", cc.Layer)
function FactionDonateRankCell:create(idx)
    local ret = FactionDonateRankCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"FactionDonateRankCell.ccbi", 0, nil,true)
    return ret
end

function FactionDonateRankCell:refreshCell(info , idx)
    self.m_info = info
    local data = info.data
    self.ui.m_rankLbl:setString(info.rank)
    self.ui.m_nameLbl:setString(info.u_info.name)
    self.ui.m_scoreLbl:setString(info.score)
end

return FactionDonateRankCell