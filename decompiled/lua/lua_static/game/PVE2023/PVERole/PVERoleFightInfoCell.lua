local PVERoleFightInfoCell = class("PVERoleFightInfoCell",
    function()
        return cc.Layer:create()
    end
)

PVERoleFightInfoCell.__index = PVERoleFightInfoCell

function PVERoleFightInfoCell:create(idx)
    local ret = PVERoleFightInfoCell.new()
    require("game.PVE2023.PVERole.PVERoleFightInfoCell_ui"):create(ret)
    return ret
end

function PVERoleFightInfoCell:refreshCell(info, idx)
    self.ui.m_lbl1:setString(getLang(info.name))
    self.ui.m_lbl2:setString(info.value)
end

function PVERoleFightInfoCell:onEnterFrame()
end

function PVERoleFightInfoCell:onEnter()
end

function PVERoleFightInfoCell:onExit()
end

return PVERoleFightInfoCell
