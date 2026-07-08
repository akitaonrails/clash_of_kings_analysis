-- 新海域战场总览子阶段node
local SW_SubPhaseNode = class("SW_SubPhaseNode", cc.TableViewCell)

function SW_SubPhaseNode:create()
    local cell = SW_SubPhaseNode.new()
    Drequire("game.seaWar.SW_SubPhaseNode_ui"):create(cell, 0)
    return cell
end

function SW_SubPhaseNode:refreshCell(data)
    self.data = data
    self.ui.m_sprBg:setSpriteFrame(utils.getSafeSpriteFrame(data.picBg))
    self.ui.m_nodeAni:removeAllChildren()
    if data.isCur then
        local particleTypeName = "xuanwo_1_"
        for i = 1, 2 do
            local particle = ParticleController:call("createParticle", particleTypeName .. i)
            self.ui.m_nodeAni:addChild(particle)
        end
        local particle = ParticleController:call("createParticle", particleTypeName .. "6")
        self.ui.m_nodeAni:addChild(particle)
    end
    self.ui.m_sprIcon:setSpriteFrame(utils.getSafeSpriteFrame(data.pic))
    self.ui.m_lblTitle:setString(getLang(data.title))
end

function SW_SubPhaseNode:onEnter()
    
end

function SW_SubPhaseNode:onExit()
    
end

function SW_SubPhaseNode:onClickBtnInfo()
    local params = {}
    params.title = getLang(self.data.title)
    params.info = getLang(self.data.des) 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return SW_SubPhaseNode