-- 远征捐献王国buff cell
local ExpeditionDonateBuffCell = class("ExpeditionDonateBuffCell", function()
        return cc.Layer:create()
    end
)

ExpeditionDonateBuffCell.__index = ExpeditionDonateBuffCell

function ExpeditionDonateBuffCell:create(idx)
    local ret = ExpeditionDonateBuffCell.new()
    require("game.fortress.donate.ExpeditionDonateBuffCell_ui"):create(ret)
    ret.ctrl = require("game.fortress.donate.ExpeditionDonateController").getInstance()
    return ret
end

function ExpeditionDonateBuffCell:refreshCell(data, idx)
    self.ui.m_lbl1:setString(getLang(data.dialog))
    local valueStr = ""
    if atoi(data.valueType) == 0 then
        valueStr = data.value
    else
        valueStr = string.format("%s%%", data.value)
    end
    
    local isAct = self.ctrl.level >= atoi(data.level)
    local color = isAct and cc.c3b(255, 243, 176) or cc.c3b(163, 227, 248)
    if isAct then
        valueStr = string.format("%s(%s)", valueStr, getLang("130088"))
    end
    self.ui.m_lbl2:setString(valueStr)
    self.ui.m_lbl1:setColor(color)
    self.ui.m_lbl2:setColor(color)
end

function ExpeditionDonateBuffCell:onEnterFrame()

end

function ExpeditionDonateBuffCell:onEnter()
    
end

function ExpeditionDonateBuffCell:onExit()
    
end

return ExpeditionDonateBuffCell
