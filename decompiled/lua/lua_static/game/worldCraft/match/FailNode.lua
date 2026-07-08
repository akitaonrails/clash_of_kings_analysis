--淘汰节点
local FailNode = class("FailNode", cc.Layer)

function FailNode:create(size, jumpCb)
    local node = FailNode.new(jumpCb)
    Drequire("game.worldCraft.match.FailNode_ui"):create(node, 0, size)
    if node:initNode() then return node end
end

function FailNode:ctor(jumpCb)
    self.jumpCb = jumpCb
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
end

function FailNode:initNode()
    self.ui.m_noTeamNode:setVisible(false)
    self.ui.m_failNode:setVisible(true)

    local fail = self.ctrl:getDataByKey("fail")
    if fail then
        if atoi(fail.outStage) == 1 then
            self.ui.m_noTeamNode:setVisible(true)
            self.ui.m_failNode:setVisible(false)
        elseif atoi(fail.outStage) == 2 then
            self.ui.m_rankText:setString(getLang("45000279", ""))
        else
            self.ui.m_rankText:setString(getLang("45000280", ""))
        end

        self.ui.m_rankNum:setString(fail.rank)

        if fail.reward then
            self.ui.m_rewardTip:setString(getLang("152215"))
            self:showReward(fail.reward)
        end
    else
        self.ui.m_noTeamNode:setVisible(true)
        self.ui.m_failNode:setVisible(false)
    end

    return true
end

function FailNode:showReward(rwdData)
    local rwdCnt = #rwdData
    if rwdCnt == 0 then return end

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

    local size = self.ui.m_rewardNode:getContentSize()
    local itemWidth = size.width / 5

    local isPad = CCCommonUtilsForLua:isIosAndroidPad()
    local width = 0
    for index, reward in ipairs(rewardItems) do
        local itemNode = cc.Node:create()
        local numBg = CCLoadSprite:createSprite("W_tongyongjianbian01.png")
        numBg:setColor(cc.c3b(0, 0, 0))
        numBg:setScale(0.6, 0.6)
        numBg:setFlipX(true)
        numBg:ignoreAnchorPointForPosition(true)
        numBg:setAnchorPoint(ccp(0, 0))
        numBg:setPosition(-itemWidth / 2, -itemWidth / 2)
        
        local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 12, cc.size(0.0,0))
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
        numLabel:setPosition(itemWidth / 2, -itemWidth / 2)
        numLabel:ignoreAnchorPointForPosition(false)

        LibaoCommonFunc.createDataItemTouchNode(
            {
                itemData = {
                                type = reward.type,
                                itemId = atoi(reward.id),
                                num = atoi(reward.num),
                                desScale = isPad and 1.8 or 1,
                            },
                iconNode = itemNode,
                iconSize = itemWidth - 4,
                numLabel = numLabel,
                beTouch = true,
            }
        )

        local row = index % 5 - 1
        row = row > 0 and row or 0
        local cow = math.ceil(index / 5) - 1

        local x = itemWidth / 2 + row * itemWidth
        local y = size.height - itemWidth / 2 - cow * itemWidth

        itemNode:setPosition(x, y)
        itemNode:addChild(numBg)
        itemNode:addChild(numLabel)
        self.ui.m_rewardNode:addChild(itemNode)
        width = width + itemWidth + 8
    end
end

function FailNode:onEnter()

end

function FailNode:onExit()

end

function FailNode:onClickGuess()
    self.jumpCb()
end

return FailNode