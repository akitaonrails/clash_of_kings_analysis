local GreenServerNewPlayerLoginBp2026RewardCell = class("GreenServerNewPlayerLoginBp2026RewardCell", function()
    return cc.Layer:create()
end)

GreenServerNewPlayerLoginBp2026RewardCell.__index = GreenServerNewPlayerLoginBp2026RewardCell

function GreenServerNewPlayerLoginBp2026RewardCell:create()
	local view = GreenServerNewPlayerLoginBp2026RewardCell.new()
    Drequire("game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026RewardCell_ui"):create(view)
    view:initView()
	return view
end

function GreenServerNewPlayerLoginBp2026RewardCell:ctor()
    self.unlock = true
    self.group = 1
    self.liangAni = nil
    self.parentNode = nil
    self.receives = GreenServerNewPlayerLoginBp2026RewardStatus.REWARD_STATUS_NO
end

function GreenServerNewPlayerLoginBp2026RewardCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

--奖励item
function GreenServerNewPlayerLoginBp2026RewardCell:createItem(data, parentNode)
    local curView = PopupViewController:call("getCurrentPopupView")
    if curView then
        curView:removeChildByName('pop_descNode')
    end
    parentNode:removeAllChildren()      
    if data then
        local node = cc.Node:create()
        parentNode:addChild(node)
    
        local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
        self.ui.m_nodeItem:addChild(itemNumLabel)
        itemNumLabel:setAnchorPoint(1, 0.5)
        itemNumLabel:setPosition(cc.p(82, 17))
        LibaoCommonFunc.createItemInfoShow(data, node, 78, nil, itemNumLabel, nil, true, self.parentNode)
        node:setPosition(cc.p(45, 45))
  end
end

function GreenServerNewPlayerLoginBp2026RewardCell:refreshCell(info)
	self.ui.m_nodeItem:removeAllChildren()
    if next(info) then
        self.unlock = info.unlock
        self.group = info.group
        self.receives = info.receives
        self.parentNode = info.view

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
        self:createItem(itemData, self.ui.m_nodeItem)

        local sc = 1
        local bgPic = "anni11NABP_bpzhaiyue11.png"
        local lockPic = "anni11NABP_bphuodong01.png"
        if info.group == 1 then
            bgPic = "icon_kuang.png"
            sc = 0.8
        elseif info.group == 2 then
            bgPic = "anni11NABP_bpzhaiyue08.png"
            lockPic = "anni11NABP_bphuodong01.png"
            sc = 1.2
        else
            bgPic = "anni11NABP_bpzhaiyue11.png"
            lockPic = "anni11NABP_bphuodong02.png"
            sc = 1.2
        end

        local lk = CCLoadSprite:call("getSF", lockPic)
        if lk then
            self.ui.m_sprLock:initWithSpriteFrame(lk)
        end

        local sf = CCLoadSprite:call("getSF", bgPic)
        if sf then
            self.ui.m_sprItemBg:initWithSpriteFrame(sf)
            self.ui.m_sprItemBg:setScale(sc)
        end

        local isLiang = false
        if info.unlock == true then --已解锁
            self.ui.m_sprLock:setVisible(false)
            if info.receives == GreenServerNewPlayerLoginBp2026RewardStatus.REWARD_STATUS_YES then --可以领
                self.ui.m_nodeAni:setVisible(true)
                self.ui.m_nodeFinished:setVisible(false)
                isLiang = true
            elseif info.receives == GreenServerNewPlayerLoginBp2026RewardStatus.REWARD_STATUS_FINISHED then -- 已领取
                self.ui.m_nodeFinished:setVisible(true)
                self.ui.m_nodeAni:setVisible(false)
            else --不能领取
                self.ui.m_nodeFinished:setVisible(false)
                self.ui.m_nodeAni:setVisible(false)
            end
        else
            self.ui.m_sprLock:setVisible(true)
            self.ui.m_nodeFinished:setVisible(false)
            self.ui.m_nodeAni:setVisible(false)
        end

        self:setAni(isLiang)
    end
end

function GreenServerNewPlayerLoginBp2026RewardCell:setAni(isLiang)
    if not self.liangAni then
        local kuangAni = utils.createSpine("RamadanTheme2024_bp_kuang"..self.group,"animation")
        if kuangAni then
            self.liangAni = kuangAni
            kuangAni:setPosition(cc.p(45, 45))
            kuangAni:setScale(1.2)
            self.ui.m_nodeAni:addChild(self.liangAni)
        end
    end

    self.ui.m_nodeAni:setVisible(isLiang)
end

function GreenServerNewPlayerLoginBp2026RewardCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if self.parentNode and isTouchInsideVis(self.parentNode, x, y) then
        if (self.ui.m_sprLock:isVisible() and isTouchInsideVis(self.ui.m_sprLock, x, y)) --点击锁
        or (isTouchInsideVis(self.ui.m_nodeItem, x, y) and self.receives == GreenServerNewPlayerLoginBp2026RewardStatus.REWARD_STATUS_YES) then --可以领取时点击道具
            return true
        end
    end
    return false
end

function GreenServerNewPlayerLoginBp2026RewardCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function GreenServerNewPlayerLoginBp2026RewardCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end

    local curView = PopupViewController:call("getCurrentPopupView")
    if curView then
        curView:removeChildByName('pop_descNode')
    end
    
    if self.parentNode and isTouchInsideVis(self.parentNode, x, y) then
        if self.ui.m_sprLock:isVisible() and isTouchInsideVis(self.ui.m_sprLock, x, y) then
            SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
            CCSafeNotificationCenter:postNotification("MsgGreenServerNewPlayerLoginBp2026OpenPayView")
        elseif isTouchInsideVis(self.ui.m_nodeItem, x, y) and self.receives == GreenServerNewPlayerLoginBp2026RewardStatus.REWARD_STATUS_YES then
            SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
            CCSafeNotificationCenter:postNotification("MsgGreenServerNewPlayerLoginBp2026GetLevelReward")
        end
    end
end

return GreenServerNewPlayerLoginBp2026RewardCell
