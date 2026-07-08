

local SkyCityScienceAllInfoCell = class("SkyCityScienceAllInfoCell", cc.Layer)

function SkyCityScienceAllInfoCell:create()
    local cell = SkyCityScienceAllInfoCell.new()
    Drequire("game.SkyCity.Science.SkyCityScienceAllInfoCell_ui"):create(cell, 0)
    return cell
end

function SkyCityScienceAllInfoCell:refreshCell(data, idx)
    if idx%2 ~= 0 then 
        self.ui.m_bg:setVisible(false)
    else
        self.ui.m_bg:setVisible(true)
    end

    self.ui.m_curLevelBg:setVisible(false)
    -- dump(data)

    if data.level ~= nil then 
        self.ui.m_name:setString(data.level)
        self.ui.m_value:setString(DataController.LuaEffectController:getEffectFormatStr( data.effect, tostring(data.value) ))
        if tostring(data.curLevel) == data.level then 
            self.ui.m_curLevelBg:setVisible(true)
        end
    else
        self.ui.m_name:setString(getLang(DataController.LuaEffectController:getEffectDescStr( data.effect )))
        self.ui.m_value:setString(DataController.LuaEffectController:getEffectFormatStr( data.effect, tostring(data.value) ))
    end
end

return SkyCityScienceAllInfoCell