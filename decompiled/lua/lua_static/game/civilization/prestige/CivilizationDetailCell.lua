local cellWidth = 110
local cellDeltaWidth = 16
-------------------------------------------- CivilizationDetailCell Start --------------------------------------------
local CivilizationDetailCell = class("CivilizationDetailCell", function()
    return cc.Layer:create()
end)

function CivilizationDetailCell:create(idx)
    local ret = CivilizationDetailCell.new()
    Drequire("game.civilization.prestige.CivilizationDetailCell_ui"):create(ret)
    return ret
end

function CivilizationDetailCell:refreshCell(info , idx)
    self.m_nowData = info.data
    self.ui.m_iconListNode:removeAllChildren()
    -- dump(self.m_nowData, " CivilizationDetailCell:refreshCell info is: ")
    local unlock_level = info.level
    local cellNum = 0
    local tempNode = cc.Node:create()
    self.ui.m_iconListNode:addChild(tempNode)

    local curPrestige = CivilizationController:getCivilizationPrestige()
    local curLevel = CivilizationController:getReputaTionLevelByPoint(curPrestige)

    for _, data in pairs(self.m_nowData) do
        local heroCell = Drequire("game.civilization.prestige.CivilizationDetailIconCell"):create(data, curLevel, info.touchFunc, info.parent)
        if heroCell then
            tempNode:addChild(heroCell)
            heroCell:setPositionX(cellNum * (cellDeltaWidth + cellWidth))
            cellNum = cellNum + 1
            tempNode:setPositionX(-(cellWidth / 2 + (cellNum - 1) * (cellDeltaWidth + cellWidth) / 2))
        end
        -- 所有的unlock_level 必然一致
        -- unlock_level = data.unlock_level
    end

    -- 获取等级数据
    local data = CivilizationController:getReputationLevelDatabyLevel(unlock_level)
    if data.value then
        self.ui.m_rankLabel:setString(getLang(data.dialog) .. getLang(data.value))
    else
        self.ui.m_rankLabel:setString(getLang(data.dialog))
    end
    --color
    local color = CivilizationController:getTitleColorByLevel(tonumber(unlock_level))
    self.ui.m_rankLabel:setColor(color)

    if data.icon then
        local spr = CCLoadSprite:call("createSprite",data.icon..".png")
        if spr then
            self.ui.m_rankNode:removeAllChildren()
            self.ui.m_rankNode:addChild(spr)
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 64, true)
        end
    end
end

function CivilizationDetailCell:onEnter()
end

function CivilizationDetailCell:onExit()
end

-------------------------------------------- CivilizationDetailCell End --------------------------------------------

return CivilizationDetailCell