-- 士兵重训技能池Cell
local ArmySkillRefinePoolCell = class("ArmySkillRefinePoolCell",
    function()
        return cc.Layer:create()
    end
)

ArmySkillRefinePoolCell.__index = ArmySkillRefinePoolCell

function ArmySkillRefinePoolCell:create(data)
    local ret = ArmySkillRefinePoolCell.new()
	Drequire("game.army.ArmySkillRefinePoolCell_ui"):create(ret)
	if ret:initView(data) then
		return ret
    end
    return nil
end

function ArmySkillRefinePoolCell:initView(data)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.isAutoChoose = 0
    return true
end

function ArmySkillRefinePoolCell:refreshCell(data, idx)
    -- dump(data, "ArmySkillRefinePoolCell:refreshCell", 10)
    self.data = data
    for k=1, 2 do
        self.ui["m_node" .. k]:setVisible(not table.isNilOrEmpty(data[k]))
        if not table.isNilOrEmpty(data[k]) then
            self.ui["m_sprBg" .. k]:setVisible(atoi(data[k].isChoose) == 1)
            self.ui["m_lblSkill" .. k]:setString(data[k].name)
        end
    end
end

function ArmySkillRefinePoolCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_sprBg1, x, y) and self.ui.m_node1:isVisible()
    or isTouchInside(self.ui.m_sprBg2, x, y) and self.ui.m_node2:isVisible() then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function ArmySkillRefinePoolCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end   
    if isTouchInside(self.ui.m_sprBg1, x, y) and self.ui.m_node1:isVisible() then
        self:updateData(1)
    elseif isTouchInside(self.ui.m_sprBg2, x, y) and self.ui.m_node2:isVisible() then
        self:updateData(2)
    end
end

function ArmySkillRefinePoolCell:updateData(k)
    if table.isNilOrEmpty(ArmyController.chooseEffectArr) then
        ArmyController.chooseEffectArr = {}
    end
    if ArmyController.chooseEffectArr[self.data[k].index] then
        ArmyController.chooseEffectArr[self.data[k].index].isChoose = not self.ui["m_sprBg" .. k]:isVisible()
    else
        ArmyController.chooseEffectArr[self.data[k].index] = {
            effectId = self.data[k].effectId,
            isChoose = not self.ui["m_sprBg" .. k]:isVisible(), 
        }
    end
    self.ui["m_sprBg" .. k]:setVisible(not self.ui["m_sprBg" .. k]:isVisible())
    if self.data[k].fn then 
        self.data[k].fn()
    end
end

function ArmySkillRefinePoolCell:onEnter()
    
end

function ArmySkillRefinePoolCell:onExit()
    
end

return ArmySkillRefinePoolCell
