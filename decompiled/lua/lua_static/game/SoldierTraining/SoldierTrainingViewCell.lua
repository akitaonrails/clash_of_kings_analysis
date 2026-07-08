local SoldierTrainingViewCell = class("SoldierTrainingViewCell", function()
    return cc.Layer:create()
end)

function SoldierTrainingViewCell:create(index, info)
	local view = SoldierTrainingViewCell.new()
    Drequire("game.SoldierTraining.SoldierTrainingViewCell_ui"):create(view)
    view:initView(info, index)
	return view
end

function SoldierTrainingViewCell:ctor(info)
    
end

function SoldierTrainingViewCell:initView(info, index)
    if not info then
        return
    end
    self:refreshCell(info, index)
end

function SoldierTrainingViewCell:refreshCell(info, index)
    if not info then
        return
    end
    local icon = tostring(info:call("getBodyIcon"))
	local frame = CCLoadSprite:call("getSF", icon)
	self.ui.m_spIcon:setSpriteFrame(frame)
end

return SoldierTrainingViewCell