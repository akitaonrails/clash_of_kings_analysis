local EquipmentSuitHeroNewCell = class("EquipmentSuitHeroNewCell",
    function()
        return cc.Layer:create()
    end
)
EquipmentSuitHeroNewCell.__index = EquipmentSuitHeroNewCell

function EquipmentSuitHeroNewCell:create()
    local ret = EquipmentSuitHeroNewCell.new()
	Drequire("game.equipment.retrofit.EquipmentSuitHeroNewCell_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function EquipmentSuitHeroNewCell:initView()
    
    return true
end

function EquipmentSuitHeroNewCell:refreshCell(type, desc, buff, suitIcon)
    if type == 1 then
        self.ui.m_lbSuitName:setString(desc)
        self.ui.m_nodeTitle:setVisible(true)
        self.ui.m_nodeContent:setVisible(false)
    elseif type == 2 then
        self.ui.m_lbEffectName2:setString(desc)
        self.ui.m_nodeTitle:setVisible(false)
        self.ui.m_nodeContent:setVisible(true)
    else
        self.ui.m_lbEffectName:setString(desc)
        self.ui.m_nodeTitle:setVisible(false)
        self.ui.m_nodeContent:setVisible(true)
    end
    if suitIcon then
        self.ui.m_spSuit:setSpriteFrame(CCLoadSprite:loadResource(suitIcon..'.png'))
        self.ui.m_spSuit:setVisible(true)
    end
    if buff then
        self.ui.m_lbEffectValue:setString(buff)
    end
end

function EquipmentSuitHeroNewCell:setCountIndex(count)
    self.ui.m_bg:setVisible(count % 2 ~= 0)
end

function EquipmentSuitHeroNewCell:setCellColor(color)
    self.ui.m_lbSuitName:setColor(color)
    self.ui.m_lbEffectName:setColor(color)
    self.ui.m_lbEffectName2:setColor(color)
    self.ui.m_lbEffectValue:setColor(color)
end

function EquipmentSuitHeroNewCell:setEffectFontSize(size)
    -- self.ui.m_lbSuitName:setSystemFontSize(size)
    -- self.ui.m_lbEffectName:setSystemFontSize(size)
    -- self.ui.m_lbEffectName2:setSystemFontSize(size)
    -- self.ui.m_lbEffectValue:setSystemFontSize(size)
end

return EquipmentSuitHeroNewCell