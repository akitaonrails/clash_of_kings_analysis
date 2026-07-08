local Glory6StrengthenBlessInfoCell = class("Glory6StrengthenBlessInfoCell",function ()
    return CCTableViewCell:new()
end)
local FontColorType = {
    [1]=cc.c3b(255,255,255),--白
    [2]=cc.c3b(132,233,170),--绿
    [3]=cc.c3b(61,164,198),--蓝
    [4]=cc.c3b(156,100,174),--紫
    [5]=cc.c3b(208,124,68),--橙
    [6]=cc.c3b(236,220,170),--金
}

function Glory6StrengthenBlessInfoCell:create()
    local cell = Glory6StrengthenBlessInfoCell.new()
    Drequire("game.Glory6.Glory6StrengthenBlessInfoCell_ui"):create(cell,0)
    return cell
end

function Glory6StrengthenBlessInfoCell:refreshCell(info,idx)
    local color = tonumber(info.color) or 1
    local dialog = info.dialog_id    
    self.ui.m_propLabel:setString(getLang(dialog,info.value))
    local fontColor = FontColorType[color]
    self.ui.m_propLabel:setColor(fontColor)
end

return Glory6StrengthenBlessInfoCell