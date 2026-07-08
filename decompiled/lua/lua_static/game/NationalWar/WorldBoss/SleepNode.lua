local SleepNode = class("SleepNode", cc.Layer)

local itemWidth = 68

function SleepNode:create()
    local node = SleepNode.new()
    Drequire("game.NationalWar.WorldBoss.SleepNode_ui.lua"):create(node, 0)
    if node:initNode() then return node end
end

function SleepNode:initNode()
    self.ui.m_rankTxt:setString(getLang("623003"))
    self.ui.m_num1Desc:setString(getLang("623004"))
    self.ui.m_introTxt:setString(getLang("138082"))
    self.ui.m_descTxt:setString(getLang("623005"))

    local size = self.ui.m_descTxt:getContentSize()
    local externH = size.height - 26

    local originSize = self:getContentSize()
    local adaptSize = cc.size(originSize.width, originSize.height + externH)
    self.ui.m_baseNode:setPosition(0, externH)
    self:setContentSize(adaptSize)
    return true
end

function SleepNode:setReward(rewardId)
    self.rewardId = rewardId
    self:refreshReward()
end

function SleepNode:refreshReward()
    if self.rewardId == nil then return end

    local rwdData = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    rwdData = arrayToLuaTable(rwdData)

    local rewardItems = {}
    for _, rwd in ipairs(rwdData) do
        if rwd.type == "7" then
            rwd.value.type = 0
            table.insert(rewardItems, rwd.value)
        elseif rwd.type == "14" then
            rwd.value.type = 1
            table.insert(rewardItems, rwd.value)
        end
    end
    
    self.ui.m_rewardNode:removeAllChildren()

    local count = #rewardItems
    local middle = 3
    if count % 2 == 1 then
        middle = math.ceil(count / 2)
    else
        middle = math.ceil(count / 2) + 0.5
    end

    for index, reward in ipairs(rewardItems) do
        local itemNode = cc.Node:create()
        local numBg = CCLoadSprite:createSprite("W_tongyongjianbian01.png")
        numBg:setColor(cc.c3b(0, 0, 0))
        numBg:setScale(0.6, 0.6)
        numBg:ignoreAnchorPointForPosition(true)
        numBg:setAnchorPoint(ccp(0, 0))
        numBg:setPosition(-itemWidth / 2, -itemWidth / 2)
        
        local numLabel = cc.Label:createWithSystemFont("666", "Helvetica", 14, cc.size(0.0,0))
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
        numLabel:setPosition(itemWidth / 2, -itemWidth / 2)

        LibaoCommonFunc.createDataItemTouchNode(
            {
                itemData = {
                                type = reward.type,
                                itemId = atoi(reward.id),
                                num = atoi(reward.num),
                            },
                iconNode = itemNode,
                iconSize = itemWidth,
                numLabel = numLabel,
                beTouch = true,
                touchParentNode = self:getParent():getParent(), --touchParentNode是ScrollView会漏电 因此再取一次parent
            }
        )
        itemNode:setPositionX((index - middle) * itemWidth)
        itemNode:addChild(numBg)
        itemNode:addChild(numLabel)
        self.ui.m_rewardNode:addChild(itemNode)
    end
end

function SleepNode:onEnter()
    registerScriptObserver(self, self.refreshReward, MSG_GET_REWARD_DETAIL_BACK)
end

function SleepNode:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

return SleepNode