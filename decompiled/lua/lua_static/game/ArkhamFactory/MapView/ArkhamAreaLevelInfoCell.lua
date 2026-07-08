--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                          区域 房间地图 等级信息 作用号列表cell                                   *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamAreaLevelInfoCell = class("ArkhamAreaLevelInfoCell",
function()
    return cc.Layer:create()
end
)

--[[********************************************************************************************
* create -- 初始化试图                                                                          *
*                                                                                             *
*=============================================================================================]]
function ArkhamAreaLevelInfoCell:create()
    local cell = ArkhamAreaLevelInfoCell.new()
    Drequire("game.ArkhamFactory.MapView.ArkhamAreaLevelInfoCell_ui"):create(cell, 0)
    return cell
end

--[[********************************************************************************************
* refreshCell -- 刷新                                                                          *
*                                                                                             *
*=============================================================================================]]
function ArkhamAreaLevelInfoCell:refreshCell(data, idx)
    self.ui.m_level:setString("Lv."..data.area_level)

    local des = ""
    local attrs = string.split(data.attr, ";")
    local values = string.split(data.value, ";")
    for i,v in pairs(attrs) do
        local desc = getLang(DataController.LuaEffectController:getEffectDescStr(v))
        local value = DataController.LuaEffectController:getEffectFormatStr(v, values[i])
        if des == "" then 
            des = des .. desc .. value
        else
            des = des .. '\n' .. desc .. value
        end
    end

    self.ui.m_des:setString(des)
end


return ArkhamAreaLevelInfoCell