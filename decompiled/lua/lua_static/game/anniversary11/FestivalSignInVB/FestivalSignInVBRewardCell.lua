local FestivalSignInVBRewardCell = class("FestivalSignIn", function()
    return cc.Layer:create()
end)

FestivalSignInVBRewardCell.__index = FestivalSignInVBRewardCell

function FestivalSignInVBRewardCell:create()
	local view = FestivalSignInVBRewardCell.new()
    Drequire("game.anniversary11.FestivalSignInVB.FestivalSignInVBRewardCell_ui"):create(view)
    view:initView()
	return view
end

function FestivalSignInVBRewardCell:ctor()
    self.unlock = true
    self.group = 1
    self.liangAni = nil
    self.parentNode = nil
    self.receives = FestivalSignInRewardStatus.REWARD_STATUS_NO
end

function FestivalSignInVBRewardCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

--奖励item
function FestivalSignInVBRewardCell:createItem(data, parentNode)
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

function FestivalSignInVBRewardCell:refreshCell(info)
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
        local bgPic = "bpzhaiyue11.png"
        local lockPic = "bphuodong01.png"
        if info.group == 1 then
            bgPic = "icon_kuang.png"
            sc = 0.8
        elseif info.group == 2 then
            bgPic = "bpzhaiyue08.png"
            lockPic = "bphuodong01.png"
            sc = 1.2
        else
            bgPic = "bpzhaiyue11.png"
            lockPic = "bphuodong02.png"
            sc = 1.2
        end

        local lk = CCLoadSprite:call("getSF", lockPic)
        if lk then
            self.ui.m_sprLock:initWithSpriteFrame(lk)
        end

        local sf = CCLoadSprite:call("getSF", bgPic)
        if sf then
            self.ui.m_sprItemBg:initWithSpriteFrame(sf)
        end
        self.ui.m_sprItemBg:setScale(sc)

        local isLiang = false
        if info.unlock == true then --已解锁
            self.ui.m_sprLock:setVisible(false)
            if info.receives == FestivalSignInRewardStatus.REWARD_STATUS_YES then --可以领
                self.ui.m_nodeAni:setVisible(true)
                self.ui.m_nodeFinished:setVisible(false)
                isLiang = true
            elseif info.receives == FestivalSignInRewardStatus.REWARD_STATUS_FINISHED then -- 已领取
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

function FestivalSignInVBRewardCell:setAni(isLiang)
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

function FestivalSignInVBRewardCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if self.parentNode and isTouchInsideVis(self.parentNode, x, y) then
        if (self.ui.m_sprLock:isVisible() and isTouchInsideVis(self.ui.m_sprLock, x, y)) --点击锁
        or (isTouchInsideVis(self.ui.m_nodeItem, x, y) and self.receives == FestivalSignInRewardStatus.REWARD_STATUS_YES) then --可以领取时点击道具
            return true
        end
    end
    return false
end

function FestivalSignInVBRewardCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function FestivalSignInVBRewardCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end

    local curView = PopupViewController:call("getCurrentPopupView")
    if curView then
        curView:removeChildByName('pop_descNode')
    end
    
    if self.parentNode and isTouchInsideVis(self.parentNode, x, y) then
         SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        if self.ui.m_sprLock:isVisible() and isTouchInsideVis(self.ui.m_sprLock, x, y) then
            CCSafeNotificationCenter:postNotification("MsgFestivalSignInOpenPayView")
        elseif isTouchInsideVis(self.ui.m_nodeItem, x, y) and self.receives == FestivalSignInRewardStatus.REWARD_STATUS_YES then
            CCSafeNotificationCenter:postNotification("MsgFestivalSignInGetLevelReward")
        end
    end
end

return FestivalSignInVBRewardCell