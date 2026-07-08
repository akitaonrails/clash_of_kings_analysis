-- 限时礼包道具Cell

local LimitTimeGiftItemCell = class("LimitTimeGiftItemCell", function() return CCTableViewCell:new() end)

function LimitTimeGiftItemCell:create()
    local cell = LimitTimeGiftItemCell.new()
    Drequire("game.LimitTimeGift.LimitTimeGiftItemCell_ui"):create(cell)
    if cell:initView() == false then
        return nil
    end
    return cell
end

function LimitTimeGiftItemCell:initView()
    return true
end

-- itemId: 道具id；num: 数量
function LimitTimeGiftItemCell:setData(itemId, num)
    -- 道具图标（无需展示数量）
    self.ui.m_itemNode:removeAllChildren()
    local sprNode = cc.Node:create()
    self.ui.m_itemNode:addChild(sprNode)
    local itemData = {
        type  = "7",
        value = { id = tostring(itemId), num = tostring(num or 1) },
    }
    LibaoCommonFunc.createRewardItemInfo(itemData, sprNode, 60, nil, nil, nil, true)
    -- 道具名称
    local name = utils.getItemNameByItemId(itemId) or ""
    self.ui.m_name:setString(name)

    self.ui.m_num:setString("x"..tostring(num))
end

return LimitTimeGiftItemCell
