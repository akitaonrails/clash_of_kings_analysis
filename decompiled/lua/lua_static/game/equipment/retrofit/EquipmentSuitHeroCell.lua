-- @Author: yanwei
-- @Date: 2022-02-11 15:58:10
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-11 15:58:10
-- 套装详情cell
local EquipmentSuitHeroCell = class('EquipmentSuitHeroCell', cc.Node)
function EquipmentSuitHeroCell:create()
    local cell = EquipmentSuitHeroCell.new()
    cell:initCell()
    return cell
end

function EquipmentSuitHeroCell:initCell()
    -- icon
    self.m_icon = CCLoadSprite:createSprite('suit_1.png')
    self.m_icon:setScale(0.25)
    self:addChild(self.m_icon)
    self.m_icon:setVisible(false)
    -- lbl1
    self.m_lblEffect = cc.Label:create()
    self.m_lblEffect:setSystemFontSize(18)
    self:addChild(self.m_lblEffect)
end

function EquipmentSuitHeroCell:refreshCell(desc, suitIcon)
    --刷新
    self.m_lblEffect:setString(desc)
    if suitIcon then
        self.m_icon:setVisible(true)
        self.m_icon:setSpriteFrame(CCLoadSprite:loadResource(suitIcon..'.png'))
        self.m_icon:setPositionX(-self.m_lblEffect:getContentSize().width/2-20)
    end
end

function EquipmentSuitHeroCell:setCellColor(color)
    self.m_lblEffect:setColor(color)
end

function EquipmentSuitHeroCell:setEffectFontSize(size)
    self.m_lblEffect:setSystemFontSize(size)
end

return EquipmentSuitHeroCell