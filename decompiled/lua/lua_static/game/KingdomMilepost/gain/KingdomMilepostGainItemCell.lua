

local KingdomMilepostGainItemCell = class("KingdomMilepostGainItemCell", function (  )
	return cc.Layer:create()
end)

function KingdomMilepostGainItemCell:create()
    local view = KingdomMilepostGainItemCell.new()
    Drequire("game.KingdomMilepost.gain.KingdomMilepostGainItemCell_ui"):create(view, 0)
    return view
end

--[[
    info结构
    {
        index = 1
        effect_desc = "2323"
        effect_value = "20"
        active = true
    }
]]
function KingdomMilepostGainItemCell:refreshCell(info)
    self.ui.m_index:setString(info.index)
    -- local ret = DataController.LuaEffectController:getEffectFormatStr(info.effectid, info.value)
    self.ui.m_des:setString(getLang(info.effect_desc))
    local value = DataController.LuaEffectController:getEffectFormatStr(info.effectid, info.effect_value)
    self.ui.m_value:setString(value)

    --如果是激活状态，则不改变颜色值
    if info.active == false then 
        self.ui.m_index:setColor(cc.c3b(255, 255, 255))
        self.ui.m_des:setColor(cc.c3b(255, 255, 255))
        self.ui.m_value:setColor(cc.c3b(255, 255, 255))
    end
end

return KingdomMilepostGainItemCell