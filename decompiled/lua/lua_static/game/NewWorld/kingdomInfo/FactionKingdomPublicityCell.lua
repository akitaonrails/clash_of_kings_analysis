-------------------------------------------- FactionKingdomPublicityCell Start --------------------------------------------
local FactionKingdomPublicityCell = class("FactionKingdomPublicityCell", function()
    return cc.Layer:create()
end)
local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()

function FactionKingdomPublicityCell:create(idx)
    local ret = FactionKingdomPublicityCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"FactionKingdomKingShowNewCell.ccbi", 0, nil,true,{
		}
	)
    return ret
end

function FactionKingdomPublicityCell:refreshCell(params , idx)
    self.m_data = params
    local info = self.m_data
    self.ui.m_kingName:setVisible(true)
    self.ui.m_kingNameBg:setVisible(true)
    self.ui.m_kingName:setString('#'..info.serverId)
    local spr = require("game.NewWorld.FactionController").getInstance():getAvatarIcon(info.avatar)
    spr:setScale(0.4)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(spr)
    if info.showPaticle and FactionCtrlIns:checkShowPaticleState() then
        self:addButtonPaticle()
    end

    local perentBuff ,buffValue=  FactionCtrlIns:getKingdomBuff(self.m_data.serverId)

    if buffValue > 0 then 
        self.ui.m_pNodeBuff:setVisible(true)
        self.ui.m_pLabelBuff:setString(perentBuff)
    else 
        local isS3Open = FactionCtrlIns:isS3Open()
        if isS3Open then
            self.ui.m_pSpritebuff:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_buff_minus.png"))
            local buffValue = perentBuff
            if perentBuff ~= "0%" then
                buffValue = string.sub(perentBuff,2)
                self.ui.m_pLabelBuff:setString(buffValue)
                self.ui.m_pLabelBuff:setColor(cc.c3b(255,0,0))
            else
                self.ui.m_pNodeBuff:setVisible(false)    
            end
            
        else
            self.ui.m_pNodeBuff:setVisible(false)
        end
    end 

end

function FactionKingdomPublicityCell:onEnter()
end

function FactionKingdomPublicityCell:onExit()
end

function FactionKingdomPublicityCell:getCellInfo()
    return self.m_data
end

function FactionKingdomPublicityCell:resetSelectSign()
    self.ui.m_selectSign:setVisible(self.m_info.beSelect)
end

function FactionKingdomPublicityCell:addButtonPaticle()
    local particleNode = cc.Node:create()
    local PaticleEff = ParticleController:call("createParticle", "Upgradegift4_0")--1 紫色 2 蓝色 3金色 4 小
    self.ui.m_iconNode:addChild(PaticleEff)
    local PaticleEff2 = ParticleController:call("createParticle", "Upgradegift4_1")
    particleNode:addChild(PaticleEff2)
    self.ui.m_iconNode:addChild(particleNode)
end

-------------------------------------------- FactionKingdomPublicityCell End --------------------------------------------

return FactionKingdomPublicityCell