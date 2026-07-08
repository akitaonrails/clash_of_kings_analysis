local AutoQueueMainCell = class("AutoQueueMainCell", cc.TableViewCell)

function AutoQueueMainCell:create(idx)
    local cell = AutoQueueMainCell.new()
    Drequire("game.autoQueue.AutoQueueMainCell_ui"):create(cell, 0)
    return cell
end

function AutoQueueMainCell:ctor()
    self.ctrl = require("game.autoQueue.AutoQueueController").getInstance()
end

function AutoQueueMainCell:refreshCell(info, idx)
    self.itemId = info
    
    self.ui.m_itemNode:removeAllChildren()
    LibaoCommonFunc.createDataItemTouchNode(
        {
            itemData = {
                            type = 0,
                            itemId = atoi(self.itemId),
                        },
            iconNode = self.ui.m_itemNode,
            iconSize = 68,
            beTouch = true,
        }
    )

    local num = self.ctrl:getSaveItemNum(tostring(self.itemId))
    self.ui.m_numLabel:setString(CC_CMDITOA(num))
end

return AutoQueueMainCell