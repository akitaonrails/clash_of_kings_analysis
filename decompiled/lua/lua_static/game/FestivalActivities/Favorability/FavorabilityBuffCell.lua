local FavorabilityBuffCell = class("FavorabilityBuffCell", cc.TableViewCell)

local cellWidth = 110
local cellDeltaWidth = 16

function FavorabilityBuffCell:create()
    local cell = FavorabilityBuffCell.new()
    Drequire("game.FestivalActivities.Favorability.FavorabilityBuffCell_ui"):create(cell, 0)
    return cell
end

function FavorabilityBuffCell:ctor()
    self.ctrl = require("game.FestivalActivities.Favorability.FavorabilityController").getInstance()
end

function FavorabilityBuffCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx

    local name = self.ctrl:getFavorabilityName(self.m_info.traveler_level)
    self.ui.m_rankLabel:setString(name)

    local effect_icons = splitString(self.m_info.effect_icon, "|")
    local effect_dialogs = splitString(self.m_info.effect_dialog, "|")
    local dialogs = splitString(self.m_info.dialog, "|")
    local effectStrs = splitString(self.m_info.effectStr, "|")
    local effects = {}
    for _, effectStr in ipairs(effectStrs) do
        local effect = splitString(effectStr, ";")
        if #effect == 2 then
            table.insert(effects, atoi(effect[2]))
        end
    end

    self.ui.m_iconListNode:removeAllChildren()
    
    local cNode = cc.Node:create()
    self.ui.m_iconListNode:addChild(cNode)

    local cellNum = 0
    dump(effect_icons, "effect_icons")
    dump(effect_dialogs, "effect_dialogs")
    dump(dialogs, "dialogs")
    dump(effects, "effects")
    if #effect_icons == #effect_dialogs and #effect_dialogs == #dialogs and #dialogs == #effects then
        local count = #effect_icons
        for index = 1, count, 1 do
            
            local data = {}
            data.icon = effect_icons[index]
            data.dialog = getLang(dialogs[index])
            data.effectDialog = getLang(effect_dialogs[index], CC_CMDITOA(atoi(effects[index])))
            data.level = atoi(self.m_info.traveler_level)
            
            local icon = Drequire("game.FestivalActivities.Favorability.FavorabilityBuffIcon"):create(data, self.m_info.curLv)
            if icon then
                cNode:addChild(icon)
                icon:setPositionX(cellNum * (cellDeltaWidth + cellWidth))
                cellNum = cellNum + 1
                cNode:setPositionX(-(cellWidth / 2 + (cellNum - 1) * (cellDeltaWidth + cellWidth) / 2))
            end
            
        end
    end
end

return FavorabilityBuffCell