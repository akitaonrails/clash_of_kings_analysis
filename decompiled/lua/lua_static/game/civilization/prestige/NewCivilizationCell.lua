
local NewCivilizationCell = class("NewCivilizationCell", function()
    return cc.Layer:create()
end)

function NewCivilizationCell:create(idx)
    local ret = NewCivilizationCell.new()
    Drequire("game.civilization.prestige.NewCivilizationCell_ui"):create(ret)
    return ret
end

function NewCivilizationCell:refreshCell(info , idx)
	self.m_info = info
	self.m_idx = idx
	if self.m_info.effectValue and self.m_info.dialog then
		self.ui.m_desLabel:setString(getLang(self.m_info.effect_dialog, self.m_info.effectValue))
		local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(self.m_info.effect_icon..".png")
		if ret then
			self.ui.m_iconSprite:setSpriteFrame(CCLoadSprite:call("loadResource", self.m_info.effect_icon..".png"))
		end
	end
end

function NewCivilizationCell:onEnter()
end

function NewCivilizationCell:onExit()
end


return NewCivilizationCell