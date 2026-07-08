local GodGiftLuckyGuyCell = class("GodGiftLuckyGuyCell", cc.Layer)

function GodGiftLuckyGuyCell:create(idx)
    local cell = GodGiftLuckyGuyCell.new()
    Drequire("game.WelfareIntegrate.godGift.GodGiftLuckyGuyCell_ui"):create(cell, 0)
    return cell
end

function GodGiftLuckyGuyCell:refreshCell(info, idx)    
    if idx % 2 == 1 then
        self.ui.m_bg:setVisible(false)
    else
        self.ui.m_bg:setVisible(true)
    end

    self.ui.m_labelItem:setString("")
    self.ui.m_labelName:setString(info.name)

    local tInfo = ToolController:call("getToolInfoForLua", atoi(info.item))
    if tInfo then
        local tName = tInfo:call("getName")
        self.ui.m_labelItem:setString(tName)
    end

    local itemNum = atoi(info.num)
    local scoreStr = "X" .. CC_CMDITOA(itemNum)
    self.ui.m_labelScore:setString(scoreStr)

    local color = require("game.WelfareIntegrate.godGift.GodGiftController").getInstance():getColorByNum(itemNum)
    self.ui.m_labelName:setColor(color)
    self.ui.m_labelItem:setColor(color)
    self.ui.m_labelScore:setColor(color)
end

return GodGiftLuckyGuyCell
