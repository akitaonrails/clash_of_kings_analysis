-- @Author:fenghaibin 
-- @Date: 2019-11-29
-- @Description: 黄金探宝-黄金探宝奖励展示node

local GoldDigTreasureLotteryNode = class("GoldDigTreasureLotteryNode",function()
    return cc.Layer:create()
end)

local iconCellWidth = 55
local MAXLEVEL = 5
function GoldDigTreasureLotteryNode:ctor( )
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
end

function GoldDigTreasureLotteryNode:create(params)
    local cell = GoldDigTreasureLotteryNode.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"GoldDigTreasureLotteryNode.ccbi",0,nil,true)
    if cell:initView(params) then
    	return cell
    end
end

function GoldDigTreasureLotteryNode:initView(params)
    if table.isNilOrEmpty(params) then
        return
    end
    self.selectCb = params.selectCb
    self.levelData = params.levelData
    self.idx = params.idx
    self.ctl = params.ctl
    self.selectEvent = params.selectEvent
    self.nowHoeLevel = params.nowHoeLevel > MAXLEVEL and MAXLEVEL or params.nowHoeLevel

    self.ui.m_selectBg:setVisible(false)
    self.itemNodeOriSize = self.ui.m_iconNode:getContentSize()
    self.selectEvent:add(self.onSelect,self)
    self:initNode()
    return true
end

function GoldDigTreasureLotteryNode:initNode()
    -- create icon
    local rewardData = self.ctl:getRewards(self.levelData.lotteryReward)
    local rewardNum = rewardData and rewardData.data and #rewardData.data
    local cellOffset = 10
    local viewSize = self.ui.m_iconNode:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    local c_w = rewardNum * (iconCellWidth + cellOffset)
    viewSize.width = math.min(self.itemNodeOriSize.width,c_w)
    scrollView:setViewSize(viewSize)
    scrollView:setContentSize(cc.size(c_w,viewSize.height))
    self.itemNodeTbl = {}
    for i, reward in pairs(rewardData.data) do
        local itemNode = self:createItemNode(reward)
        local x = cellOffset + iconCellWidth * 0.5 + (i-1) * (iconCellWidth + cellOffset)
        local y = self.itemNodeOriSize.height * 0.5
        itemNode:setPosition(cc.p(x, y))
        scrollView:addChild(itemNode)
        table.insert(self.itemNodeTbl, itemNode)
    end
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:setContentSize( viewSize )
    self.ui.m_iconNode:addChild(scrollView)
end

function GoldDigTreasureLotteryNode:refreshNode(nowHoeLevel)
    if not nowHoeLevel then
        return
    end
    self.nowHoeLevel = nowHoeLevel > MAXLEVEL and MAXLEVEL or nowHoeLevel
    self.ui.m_iconNode:setVisible(self.idx == self.nowHoeLevel)
    self.ui.m_bg:setVisible(self.idx == self.nowHoeLevel)
    self.ui.m_selectBg:setVisible(false)
    self:resetNodeOpacity()
end

function GoldDigTreasureLotteryNode:createItemNode(reward)
    local baseNode = cc.Node:create()

    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)

    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setCascadeOpacityEnabled(true)
    baseNode:addChild(iconNode)

    local numBg = CCLoadSprite:createSprite("W_tongyongjianbian01.png")
    numBg:setColor(cc.c3b(0, 0, 0))
    numBg:setScale(0.8, 0.8)
    numBg:setFlipX(true)
    numBg:setPositionY(14-iconCellWidth*0.5)
    baseNode:addChild(numBg)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 12, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 3, 14 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)

    baseNode:setCascadeOpacityEnabled(true)
    baseNode:setOpacity(255)
    LibaoCommonFunc.createRewardItemTouchNode({
        reward = reward,
        iconNode = iconNode,
        iconSize = iconCellWidth - 10,
        numLabel = numLabel,
        })

    return baseNode
end

function GoldDigTreasureLotteryNode:onCleanup( )
    self.selectEvent:remove(self.onSelect,self)
end

function GoldDigTreasureLotteryNode:onSelect( )
    if self.idx ~= self.nowHoeLevel then
        self:resetNodeOpacity()
        if self.selectCb(self.idx) then
            self.ui.m_iconNode:setVisible(true)
            self.ui.m_selectBg:setVisible(true)
        else
            self.ui.m_iconNode:setVisible(false)
            self.ui.m_selectBg:setVisible(false)
        end
    end
end

function GoldDigTreasureLotteryNode:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_bg, x, y) and self.idx ~= self.nowHoeLevel then
        self.touchPoint = ccp(x, y)
        local tbl = { ["index"] = self.idx, }
        self.selectEvent:emit(tbl)
        return true
    end
    return false
end

function GoldDigTreasureLotteryNode:onTouchMoved(x, y)
end

function GoldDigTreasureLotteryNode:onTouchEnded( x,y )
    self:runAnimation()
end

function GoldDigTreasureLotteryNode:runAnimation( )
    local function callback()
        self.ui.m_selectBg:setVisible(false)
    end 
    for _,node in ipairs(self.itemNodeTbl) do
        local delT = cc.DelayTime:create(2)
        local blink = cc.Blink:create(0.8, 3)
        local fadeOut = cc.FadeOut:create(1)
        local func = cc.CallFunc:create(callback)
        node:runAction(cc.Sequence:create(delT, blink, fadeOut, func))
    end
end

function GoldDigTreasureLotteryNode:resetNodeOpacity( )
    -- local op = self.idx == self.nowHoeLevel and 255 or 175
    for _,node in ipairs(self.itemNodeTbl) do
        node:stopAllActions()
        node:setOpacity(255)
        node:setVisible(true)
    end
end

return GoldDigTreasureLotteryNode