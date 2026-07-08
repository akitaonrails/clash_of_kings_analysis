--[[
    KingRoadRewardCell_v2021
    王者之路2021 - 奖励项Cell
]]

local KingRoadRewardCell_v2021 = class("KingRoadRewardCell_v2021",  cc.TableViewCell)

function KingRoadRewardCell_v2021:create(reward, idx)
    local view = KingRoadRewardCell_v2021.new()
    Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadRewardCell_v2021_ui"):create(view, 0)
    if view ~= nil and view:initView(reward, idx) then
        return view
    end
end


function KingRoadRewardCell_v2021:initView(reward, idx)
    self:setData(reward, idx)
    return true
end

function KingRoadRewardCell_v2021:setData(reward, idx)
    self.m_data = reward
    self.m_idx = idx

    if not self.m_data then
        return
    end

    -- 显示图标（带tip）
    self.ui.m_rewardNode:removeAllChildren()
    LibaoCommonFunc.createDataItemTouchNode({
        itemData = {
            type = 0,
            itemId = self.m_data.value.id,
            num = atoi(self.m_data.value.num)
        },
        iconNode = self.ui.m_rewardNode,
        iconSize = 100,
        numLabel = self.ui.m_iconNumLabel,
        beTouch = true,   -- 默认可以触摸
        touchParentNode = self:getParent(),
    })
end


return KingRoadRewardCell_v2021