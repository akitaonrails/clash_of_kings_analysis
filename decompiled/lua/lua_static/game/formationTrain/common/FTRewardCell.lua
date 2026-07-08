-- @Author: haoyanwei
-- @Date:   2020-02-28 10:56:15
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-03-09 17:53:32
-- 分解奖励cell
local FTRewardCell = class("FTRewardCell",function ( )
    return CCTableViewCell:new()
end)

function FTRewardCell:create()
    local cell = FTRewardCell.new()
    Drequire("game.formationTrain.common.FTRewardCell_ui"):create(cell)
    if cell:init() then
        return cell
    end
end

function FTRewardCell:init()
    return true
end

-- 获取装备类型
function FTRewardCell:getItemType(tpe)
    if tpe == 2 then
        return 1
    elseif tpe == 3 then
        return 2
    else
        return 0
    end
end

function FTRewardCell:refreshCell(info, idx)
    local itemId = info.value.itemId
    local createDataItemType = self:getItemType(info.type)
    -- 显示图标（带tip）
    local itemData = {
        type = createDataItemType,
        itemId = itemId,
        num = 1
    }

    LibaoCommonFunc.createDataItemTouchNode({
                itemData = itemData,
                iconNode = self.ui.m_picNode,
                iconSize = 66,
                numLabel = nil,
                -- beTouch = false,   --默认可以触摸
                -- -- touchParentNode = self.m_info.parent,
                beTouch = true,   --默认可以触摸
                touchParentNode = self:getParent(),
                })

    --装备
    if createDataItemType == 1 then
        local id = tostring(itemId)
        local name = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", id, "name")
        self.ui.m_nameLabel:setString(getLang(name))
    else
        local toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
        if toolInfo then
            local name = toolInfo:call("getName")
            self.ui.m_nameLabel:setString(name)
        end
    end
    self.ui.m_levelLabel:setString('+'..info.value.rewardAdd)
end

return FTRewardCell