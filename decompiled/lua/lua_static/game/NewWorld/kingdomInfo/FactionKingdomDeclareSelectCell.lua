-------------------------------------------- FactionKingdomDeclareSelectCell Start --------------------------------------------
local FactionKingdomDeclareSelectCell = class("FactionKingdomDeclareSelectCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function FactionKingdomDeclareSelectCell:create(idx)
    local ret = FactionKingdomDeclareSelectCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"FactionKingdomDeclareSelectCell.ccbi", 0, nil,true,{
		}
	)
    ret.ui.m_selectNode:setVisible(true)
    ret.ui.m_kingdomLbl:setVisible(true)
    ret.ui.m_signLbl:setVisible(false)
    return ret
end

function FactionKingdomDeclareSelectCell:refreshCell(info , idx)
    self.m_info = info
    local data = info.data
    self.ui.m_kingdomLbl:setString('#'..data.serverId)
    self.ui.m_scoreLbl:setString(data.kingdomScore)
    self.ui.m_selectSign:setVisible(info.beSelect)
    self.ui.m_selectBg:setVisible(info.beKing)
end

function FactionKingdomDeclareSelectCell:onEnter()
end

function FactionKingdomDeclareSelectCell:onExit()
end

function FactionKingdomDeclareSelectCell:getCellInfo()
    return self.m_info
end

function FactionKingdomDeclareSelectCell:resetSelectSign()
    self.ui.m_selectSign:setVisible(self.m_info.beSelect)
end

-------------------------------------------- FactionKingdomDeclareSelectCell End --------------------------------------------

return FactionKingdomDeclareSelectCell