-- @Author: yanwei
-- @Date:   2019-12-24 10:17:04
-- @Last Modified by:   yanwei
-- @Last Modified time: 2019-12-24 10:18:44

local DarkCivRewardItemCell = class("DarkCivRewardItemCell", function()
    return cc.Layer:create()
end)

function DarkCivRewardItemCell:create(idx)
    local view = DarkCivRewardItemCell.new()
    Drequire("game.CivFortress.Barrack.CampIconCell_ui"):create(view, 0)
    return view
end

---     1 = {
---         "type"  = "7"
---         "value" = {
---             "id"  = "200065"
---             "num" = "1000"
---         }
---     }
function DarkCivRewardItemCell:refreshCell(info , idx)
    -- CCCommonUtilsForLua:createGoodsIcon(info.value.id, self.ui.m_iconNode, CCSizeMake(90, 90))
    -- self.ui.m_numLabel:setString(CC_CMDITOA(info.value.num))
    self.ui.m_iconNode:removeAllChildren()
    LibaoCommonFunc.createRewardItemTouchNode({
            reward = info,
            iconNode = self.ui.m_iconNode,
            iconSize = 90,
            -- nameLabel = self.ui.m_nameLabel,
            numLabel = self.ui.m_numLabel,
            -- touchParentNode = info.touchParentNode
        })
end

function DarkCivRewardItemCell:setData(info)
    -- CCCommonUtilsForLua:createGoodsIcon(info.value.id, self.ui.m_iconNode, CCSizeMake(90, 90))
    -- self.ui.m_numLabel:setString(CC_CMDITOA(info.value.num))
    self.ui.m_iconNode:removeAllChildren()
    LibaoCommonFunc.createRewardItemTouchNode({
            reward = info,
            iconNode = self.ui.m_iconNode,
            iconSize = 90,
            -- nameLabel = self.ui.m_nameLabel,
            numLabel = self.ui.m_numLabel,
            -- touchParentNode = info.touchParentNode
        })
end

return DarkCivRewardItemCell