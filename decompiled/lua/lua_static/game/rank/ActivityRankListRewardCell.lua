-------------------------------------------- ActivityRankListRewardCell Start --------------------------------------------
local ActivityRankListRewardCell = class("ActivityRankListRewardCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function ActivityRankListRewardCell:create(idx)
    local ret = ActivityRankListRewardCell.new()
    Drequire("game.rank.ActivityRankListRewardCell_ui"):create(ret)
    registerTouchHandler(ret)
    ret:setTouchEnabled(true)
    ret:setSwallowsTouches(false)
    return ret
end

function ActivityRankListRewardCell:refreshCell(info , idx)
    self.m_info = info
    if info.type == 0 then
        self.ui.m_subTitleNode:setVisible(true)
        self.ui.m_itemNode:setVisible(false)
        self.ui.m_subTitleLabel:setString(getLang("165225", info.title))
    else
        self.ui.m_subTitleNode:setVisible(false)
        self.ui.m_itemNode:setVisible(true)
        LibaoCommonFunc.createRewardItemInfo(info.reward, self.ui.m_iconNode, 50, self.ui.m_nameLabel, self.ui.m_numLabel)
    end
end

function ActivityRankListRewardCell:onEnter()
end

function ActivityRankListRewardCell:onExit()
end

function ActivityRankListRewardCell:onTouchBegan(x, y)
    -- dump(" ActivityRankListRewardCell:onTouchBegan ~~~~~ ")
    self.touchMoved = true
    if self.m_info.touchFunc
        and self.m_info.type ~= 0
        and self.m_info.parent:isVisible()
        and tonumber(self.m_info.reward.type) == RewardTypeConfig.R_GOODS 
        and touchInside(self.m_info.parent, x, y) 
        and touchInside(self.ui.m_touchNode, x, y) 
        then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        self.touchItem = self.m_info.reward
        local newPos = self:convertToNodeSpace(cc.p(x, y))
        self.m_info.touchFunc(true, self.touchItem, x, y)
        return true
    end

    return false
end

function ActivityRankListRewardCell:onTouchMoved(x, y)
    -- dump(" ActivityRankListRewardCell:onTouchMoved ~~~~~ ")
    if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
        self.touchMoved = true
        self.m_info.touchFunc(false)
        self.touchItem = false
    end
end

function ActivityRankListRewardCell:onTouchEnded(x, y)
    -- dump(" ActivityRankListRewardCell:onTouchEnded ~~~~~ ")
    if self.touchMoved == false then
        if self.touchItem then
            self.m_info.touchFunc(false)
            self.touchItem = false
        end
    end
end



-------------------------------------------- ActivityRankListRewardCell End --------------------------------------------

return ActivityRankListRewardCell