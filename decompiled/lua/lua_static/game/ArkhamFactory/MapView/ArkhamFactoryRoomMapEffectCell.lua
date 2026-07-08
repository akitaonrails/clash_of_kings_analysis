--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                              区域 房间地图 底部 作用号 列表cell                                 *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamFactoryRoomMapEffectCell = class("ArkhamFactoryRoomMapEffectCell",
function()
    return cc.Layer:create()
end
)

function ArkhamFactoryRoomMapEffectCell:create()
    local cell = ArkhamFactoryRoomMapEffectCell.new()
    Drequire("game.ArkhamFactory.MapView.ArkhamFactoryRoomMapEffectCell_ui"):create(cell, 0)
    return cell
end

function ArkhamFactoryRoomMapEffectCell:refreshCell(data, idx)
    -- dump(data, "作用号列表数据")
    -- self.ui.m_des:setString( data.effectId )
    -- self.ui.m_value:setString( data.value )
    local desc = DataController.LuaEffectController:getEffectDescStr(data.effectId)
    self.ui.m_des:setString(getLang(desc))
    self.ui.m_des:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT);

    local value = DataController.LuaEffectController:getEffectFormatStr(data.effectId,data.value)
    self.ui.m_value:setString(value)
end

return ArkhamFactoryRoomMapEffectCell