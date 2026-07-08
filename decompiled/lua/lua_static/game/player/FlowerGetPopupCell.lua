local FlowerGetPopupCell = class("FlowerGetPopupCell", function()
    return cc.Layer:create()
end)

function FlowerGetPopupCell:create(idx)
    local ret = FlowerGetPopupCell.new()
    Drequire("game.player.FlowerGetPopupCell_ui"):create(ret,0)
    return ret
end


function FlowerGetPopupCell:refreshCell(info , idx)

    -- 164360={0}向你赠送了{1}朵鲜花。
    
	local para = tonumber(CCCommonUtilsForLua:call("getPropById", info.itemID, "para"))
	local desc = getLang("164360", info.name, para * tonumber(info.count))

    --local desc = getLang("164360", "123", "123")
	self.ui.m_nameLabel:setString(desc)
end


return FlowerGetPopupCell
