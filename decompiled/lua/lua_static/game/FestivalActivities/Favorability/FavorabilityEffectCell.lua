local FavorabilityEffectCell = class("FavorabilityEffectCell", cc.TableViewCell)

function FavorabilityEffectCell:create()
    local cell = FavorabilityEffectCell.new()
    Drequire("game.FestivalActivities.Favorability.FavorabilityEffectCell_ui"):create(cell, 0)
    return cell
end

function FavorabilityEffectCell:ctor()

end

function FavorabilityEffectCell:refreshCell(info, idx)
    self.m_info = info
	self.m_idx = idx
	if self.m_info.effectValue and self.m_info.effectDialog then
		self.ui.m_desLabel:setString(getLang(self.m_info.effectDialog, self.m_info.effectValue))
		local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(self.m_info.icon .. ".png")
		if frame then
			self.ui.m_iconSprite:setSpriteFrame(frame)
		end
	end
end

return FavorabilityEffectCell