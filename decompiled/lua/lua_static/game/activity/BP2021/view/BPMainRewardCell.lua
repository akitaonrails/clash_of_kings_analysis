-- @Author: yanwei
-- @Date: 2021-12-20 16:58:16
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-20 16:58:16
-- 主页奖励cell
local BPMainRewardCell = class('BPMainRewardCell', CCTableViewCell)

function BPMainRewardCell:create()
    local cell = BPMainRewardCell.new()
    -- Drequire("game.activity.BP2021.BPMainRewardCell_ui"):create(cell, 1)
    CCBLoadFile('BPMainRewardCell', cell)
    return cell
end

function BPMainRewardCell:refreshCell(info, idx, tab)
    -- refresh
    self.m_info = info
    local rwdData = info.rwdData
    local unlockInfo = info.unlockInfo
    self.m_nodeItem:removeAllChildren()
    local node = cc.Node:create()
    self.m_nodeItem:addChild(node)
    rwdData.txtBg = true
    LibaoCommonFunc.createRewardItemInfo(rwdData, node, 75, nil, self.m_lblNum, nil, true)

    local sf = CCLoadSprite:call("getSF", string.format("ab_reward_bg_%d.png", info.rdType))
    if sf then
        self.m_sprItemBg:initWithSpriteFrame(sf)
    end
    local index = info.rdType - 1
    self.m_sprLock:setVisible(info.rdType~=1 and not unlockInfo[index].buy)
end

function BPMainRewardCell:touchCell()
    -- 触摸自己
    Dprint('clickSelf')
    if self.m_sprLock:isVisible() then
        local view = Drequire("game.activity.BP2021.view.BPPayView"):create(self.m_info.unlockInfo)
        PopupViewController:addPopupView(view)
    end
end

return BPMainRewardCell