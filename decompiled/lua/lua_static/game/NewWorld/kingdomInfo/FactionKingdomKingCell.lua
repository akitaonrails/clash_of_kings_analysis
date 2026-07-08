
local FactionKingdomKingCell = class('FactionKingdomKingCell', cc.Layer)

local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()

function FactionKingdomKingCell:create(params)
    local view = FactionKingdomKingCell.new()
	
    if view:initView(params) then
        return view
    end
end

function FactionKingdomKingCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomKingCell.ccbi", 0,nil,true,{
        "onClickKingCell",
		}
	)
end

function FactionKingdomKingCell:initView( params)
    self.ui.m_kingCellBtn:setSwallowsTouches(false)
    return true
end

function FactionKingdomKingCell:refreshCell(params)
    self.m_data = params
    local info = self.m_data.info

    
    self.ui.m_iconNode:removeAllChildren()
    if info == nil then
        self.ui.m_kingName:setVisible(false)
        self.ui.m_kingNameBg:setVisible(false)
        self.ui.m_pNodeBuff:setVisible(false)
    else
        self.ui.m_kingName:setVisible(true)
        self.ui.m_kingNameBg:setVisible(true)
        self.ui.m_kingName:setString(info.serverId)
        local spr = require("game.NewWorld.FactionController").getInstance():getAvatarIcon(info.avatar)
        spr:setScale(0.4)
        self.ui.m_iconNode:addChild(spr)
         
        local perentBuff ,buffValue=  FactionCtrlIns:getKingdomBuff(info.serverId)

        if buffValue > 0 then 
            self.ui.m_pNodeBuff:setVisible(true)
            self.ui.m_pSpritebuff:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_buff_xiao.png"))
            self.ui.m_pLabelBuff:setString(perentBuff)
            self.ui.m_pLabelBuff:setColor(cc.c3b(0,255,0))
        else 
            --self.ui.m_pNodeBuff:setVisible(false)
            local isS3Open = FactionCtrlIns:isS3Open()
            if isS3Open then
                self.ui.m_pSpritebuff:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_buff_minus.png"))
                local buffValue = perentBuff
                if perentBuff ~= "0%" then
                    buffValue = string.sub(perentBuff,2)
                    self.ui.m_pLabelBuff:setString(buffValue)
                    self.ui.m_pLabelBuff:setColor(cc.c3b(255,0,0))
                    self.ui.m_pNodeBuff:setVisible(true)
                else
                    self.ui.m_pNodeBuff:setVisible(false)    
                end
                
            else
                self.ui.m_pNodeBuff:setVisible(false)
            end
        end 

    end


end

function FactionKingdomKingCell:onClickKingCell()
    if self.m_data.callBack then
        self.m_data.callBack(self.m_data)
    end
end

return FactionKingdomKingCell