-------------------------------------------- FactionKingdomPublicityAnnounceCell Start --------------------------------------------
local FactionKingdomPublicityAnnounceCell = class("FactionKingdomPublicityAnnounceCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local  ctl =  require('game.NewWorld.FactionController').getInstance()
function FactionKingdomPublicityAnnounceCell:create(idx)
    local ret = FactionKingdomPublicityAnnounceCell.new()
     

    local isViewBuff =  false 
    local ccbi  =  isViewBuff and "FactionKingdomDeclareSelectNewCell.ccbi"  or  "FactionKingdomDeclareSelectCell.ccbi"
    

    utils.getExtendClass( "Template_ui" ):create(ret,ccbi, 0, nil,true,{
		}
	)
    ret.ui.m_selectNode:setVisible(true)
    ret.ui.m_kingdomLbl:setVisible(true)
    ret.ui.m_signLbl:setVisible(true)
    -- ret.ui.m_selectNode:setVisible(fasle)
    ret.ui.m_signLbl:setString(getLang("671970"))
    ret.ui.m_selectNode:removeAllChildren()
    return ret
end

function FactionKingdomPublicityAnnounceCell:refreshCell(info , idx)
    local strName = info.rebel == '1' and '52248085' or '52248030'
    self.ui.m_kingdomLbl:setString(getLang(strName, info.faction))
    self.ui.m_selectNode:removeAllChildren()
    if info.m_fightState then
        self.ui.m_scoreLbl:setString(CC_CMDITOA(info.fightScore or 0 ))
        self.ui.m_signLbl:setVisible(false)
        if info.isDef == "1" then
            sprName = "clash_faction_rank_def.png"
            local iconSpr = CCLoadSprite:createSprite(sprName)
            self.ui.m_selectNode:addChild(iconSpr)
        else
            local sprName = string.format("clash_faction_rank_0%d.png", idx + 1)
            local iconSpr = CCLoadSprite:createSprite(sprName)
            self.ui.m_selectNode:addChild(iconSpr)
        end
    else
        self.ui.m_scoreLbl:setString(info.kingdomScore)
        if info.isDef == "1" then
            self.ui.m_signLbl:setString(getLang("114332"))
        else
            self.ui.m_signLbl:setString(getLang("671970"))
        end
        self.ui.m_signLbl:setVisible(true)
    end
    
    -- local perentBuff =  ctl:getKingdomBuff(info.serverId)

    -- self.ui.m_buffLbl:setString(perentBuff)

      
end

function FactionKingdomPublicityAnnounceCell:onEnter()
end

function FactionKingdomPublicityAnnounceCell:onExit()
end

function FactionKingdomPublicityAnnounceCell:getCellInfo()
    return self.m_info
end

function FactionKingdomPublicityAnnounceCell:resetSelectSign()
    self.ui.m_selectSign:setVisible(self.m_info.beSelect)
end

-------------------------------------------- FactionKingdomPublicityAnnounceCell End --------------------------------------------

return FactionKingdomPublicityAnnounceCell