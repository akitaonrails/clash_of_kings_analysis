-- 先祖祝福奖励Cell
local AncestorsBlessingRewardCell = class("AncestorsBlessingRewardCell", function()
    return cc.Layer:create()
end)

AncestorsBlessingRewardCell.__index = AncestorsBlessingRewardCell

function AncestorsBlessingRewardCell:create(info)
	local view = AncestorsBlessingRewardCell.new()
    Drequire("game.civilization.Blessing.AncestorsBlessingRewardCell_ui"):create(view)
    view:initView()
	return view
end

function AncestorsBlessingRewardCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function AncestorsBlessingRewardCell:refreshCell(info, idx)
	self.ui.m_nodeItem:removeAllChildren()
    self.view = info.view
    local node = cc.Node:create()
    self.ui.m_nodeItem:addChild(node)
    local itemData = {}
    if atoi(info.type) == RewardTypeConfig.R_EQUIP then
        itemData.type = 1 --装备
    elseif atoi(info.type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
        itemData.type = 2 --龙技能
    else
        itemData.type = 0 --道具
    end
    itemData.itemId = info.value.id
    itemData.num = info.value.num
    itemData.txtBg = true
    local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.ui.m_nodeItem:addChild(itemNumLabel)
    itemNumLabel:setAnchorPoint(1, 0.5)
    itemNumLabel:setPosition(cc.p(40,-30))
    LibaoCommonFunc.createItemInfoShow(itemData, node, 75, nil, itemNumLabel, nil, true)

    local sf = CCLoadSprite:call("getSF", string.format("ab_reward_bg_%d.png", info.rdType))
    if sf then
        self.ui.m_sprItemBg:initWithSpriteFrame(sf)
    end
    
    self.ui.m_sprLock:setVisible(false)
    self.ui.m_nodeGetReward:setVisible(false)
    if info.rdType ~= 1 then
        if info.rdStatus == "0" then -- 未解锁
            self.ui.m_sprLock:setVisible(true)
        elseif info.rdStatus == "2" then -- 解锁了已领取
            self.ui.m_nodeGetReward:setVisible(true)
        end 
    else
        self.ui.m_nodeGetReward:setVisible(info.rdStatus == "2")
    end
end

function AncestorsBlessingRewardCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInsideVis(self.ui.m_sprItemBg, x, y) and isTouchInsideVis(self.view, x, y) then
        return true
    end
    return false
end

function AncestorsBlessingRewardCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function AncestorsBlessingRewardCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if isTouchInsideVis(self.ui.m_sprItemBg, x, y) and isTouchInsideVis(self.view, x, y) then
        local view = Drequire("game.civilization.Blessing.AncestorsBlessingPayView").create()
        PopupViewController:addPopupView(view)
    end
end

return AncestorsBlessingRewardCell