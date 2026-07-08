-- 附属国列表cell
local FactionKingdomBelongCell = class("FactionKingdomBelongCell", function()
    return cc.Layer:create()
end)

function FactionKingdomBelongCell:create(idx)
    local ret = FactionKingdomBelongCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"FactionKingdomDeclareSelectCell.ccbi",0,nil,true)
    ret.ui.m_selectNode:setVisible(true)
    ret.ui.m_kingdomLbl:setVisible(true)
    ret.ui.m_signLbl:setVisible(true)
    ret.ui.m_kingdomLbl:setPositionX(0)
    ret.ui.m_signLbl:setPositionX(-225)
    ret.ui.m_scoreLbl:setPositionX(225)
    ret.ui.m_selectNode:removeAllChildren()
    return ret
end

function FactionKingdomBelongCell:refreshCell(info , idx)
    self.ui.m_kingdomLbl:setString("#" .. info.serverId)
    self.ui.m_selectNode:removeAllChildren()
    if idx == 0 then
        self.ui.m_signLbl:setString(getLang("671973"))
    else
        self.ui.m_signLbl:setString(getLang("671975")..idx)
    end
    self.ui.m_scoreLbl:setString(CC_CMDITOA(info.kingdomScore))
end

function FactionKingdomBelongCell:onEnter()
end

function FactionKingdomBelongCell:onExit()
end

function FactionKingdomBelongCell:getCellInfo()
    return self.m_info
end

function FactionKingdomBelongCell:resetSelectSign()
    self.ui.m_selectSign:setVisible(self.m_info.beSelect)
end

return FactionKingdomBelongCell