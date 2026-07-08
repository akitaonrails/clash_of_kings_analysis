local DragonSkillSuitInfoCell = class("DragonSkillSuitInfoCell", function()
    return cc.Layer:create()
end)

DragonSkillSuitInfoCell.__index = DragonSkillSuitInfoCell

function DragonSkillSuitInfoCell:create()
	local view = DragonSkillSuitInfoCell.new()
    Drequire("game.NewDragon.NewDragon_V2.DragonSkillSuitInfoCell_ui"):create(view)
    view:initView()
	return view
end

function DragonSkillSuitInfoCell:ctor()
end

function DragonSkillSuitInfoCell:initView()
end

function DragonSkillSuitInfoCell:refreshCell(info)
    self.info = info
    local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(info.effect))
	local value = DataController.LuaEffectController:getEffectFormatStr(info.effect, info.effect_value)
    self.ui.m_lblSuitNum:setString(getLang("161026") .. string.format(":%d", self.info.activited_num))
    self.ui.m_lblSuitEffect:setString(desc)
    self.ui.m_lblEffectNum:setString(value)
    if self.info.is_act then
        self.ui.m_lblSuitNum:setColor(cc.c3b(182, 158, 119))
        self.ui.m_lblSuitEffect:setColor(cc.c3b(182, 158, 119))
        self.ui.m_lblEffectNum:setColor(cc.c3b(182, 158, 119))
    else
        self.ui.m_lblSuitNum:setColor(cc.c3b(137, 137, 137))
        self.ui.m_lblSuitEffect:setColor(cc.c3b(137, 137, 137))
        self.ui.m_lblEffectNum:setColor(cc.c3b(137, 137, 137))
    end
end

return DragonSkillSuitInfoCell