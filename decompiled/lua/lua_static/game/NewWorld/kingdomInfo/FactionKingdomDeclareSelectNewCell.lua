-------------------------------------------- FactionKingdomDeclareSelectNewCell Start --------------------------------------------
local FactionKingdomDeclareSelectNewCell = class("FactionKingdomDeclareSelectNewCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local  ctl =  require('game.NewWorld.FactionController').getInstance()
function FactionKingdomDeclareSelectNewCell:create(idx)
    CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    local ret = FactionKingdomDeclareSelectNewCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"FactionKingdomDeclareSelectNewCell.ccbi", 0, nil,true,{
		}
	)
    ret.ui.m_selectNode:setVisible(true)
    ret.ui.m_kingdomLbl:setVisible(true)
    ret.ui.m_signLbl:setVisible(false)
    return ret
end

function FactionKingdomDeclareSelectNewCell:refreshCell(info , idx)
    self.m_info = info
    local data = info.data
    self.ui.m_kingdomLbl:setString('#'..data.serverId)
    self.ui.m_scoreLbl:setString(data.kingdomScore)
    self.ui.m_selectSign:setVisible(info.beSelect)
    self.ui.m_selectBg:setVisible(info.beKing)
    
    local perentBuff =  ctl:getKingdomBuff(data.serverId)

    self.ui.m_buffLbl:setString(perentBuff)
end

function FactionKingdomDeclareSelectNewCell:onEnter()
end

function FactionKingdomDeclareSelectNewCell:onExit()
end

function FactionKingdomDeclareSelectNewCell:getCellInfo()
    return self.m_info
end

function FactionKingdomDeclareSelectNewCell:resetSelectSign()
    self.ui.m_selectSign:setVisible(self.m_info.beSelect)
end

-------------------------------------------- FactionKingdomDeclareSelectNewCell End --------------------------------------------

return FactionKingdomDeclareSelectNewCell