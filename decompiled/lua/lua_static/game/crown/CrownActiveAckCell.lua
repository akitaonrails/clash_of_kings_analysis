local CrownActiveAckCell = class("CrownActiveAckCell", function()
    return cc.Layer:create()
end)

function CrownActiveAckCell:create()
    local ret = CrownActiveAckCell.new()
    require("game.crown.CrownActiveAckCell_ui"):create(ret)
    return ret
end

-- 1 = {
--     "isUpSkill" = false
--     "skill"     = "113817"
--     "tail"      = "%"
--     "value"     = 0.7
-- }
function CrownActiveAckCell:refreshCell(info , idx)
	-- dump(info,"CrownActiveAckCell:refreshCell+++"..idx)
	self.ui.m_labeBufName:setString(getLang(info.skill))
    local front = info.isUpSkill and "+" or "-"
    local value = string.format("%.2f", info.value)
    local txt = front..value..info.tail
    self.ui.m_labeBufValue:setString(txt)
    local upPic = info.isUpSkill and "new_crown_up.png" or "new_crown_down.png"
    local new_crown_up = CCLoadSprite:call("createSprite", upPic)
	self.ui.m_nodeUpdownIcon:removeAllChildren()
    self.ui.m_nodeUpdownIcon:addChild(new_crown_up)
end


return CrownActiveAckCell