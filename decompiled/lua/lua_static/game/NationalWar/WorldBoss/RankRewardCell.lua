local RankRewardCell = class("RankRewardCell", cc.TableViewCell)

local itemWidth = 58

function RankRewardCell:create(idx)
    local cell = RankRewardCell.new()
    Drequire("game.NationalWar.WorldBoss.RankRewardCell_ui"):create(cell, 0)
    return cell
end

function RankRewardCell:ctor()
    self.ctrl = require("game.NationalWar.NationalWarController").getInstance()
end

function RankRewardCell:refreshCell(info, idx)
    self.info = info

    self.ui.m_rewardBtn:setSwallowsTouches(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("623012"))

    --联盟奖励
    if info.rank then
        self.ui.m_rewardBtn:setVisible(false)
        self.ui.m_introTxt:setString(getLang("623011", CC_CMDITOA(info.limit)))

        if atoi(info.limit) > atoi(info.point) then
            self.ui.m_introTxt:setColor(cc.c3b(255, 35, 35))
        else
            self.ui.m_introTxt:setColor(cc.c3b(132, 233, 170))
        end
 
        local rSolts = splitString(info.rank, "-")
        if #rSolts == 1 then
            self.ui.m_text1:setString(rSolts[1])
        elseif #rSolts == 2 then
            if rSolts[1] == rSolts[2] then
                self.ui.m_text1:setString(rSolts[1])
            else
                self.ui.m_text1:setString(rSolts[1] .. "-" .. rSolts[2])
            end
        end
    else
        self.ui.m_rewardBtn:setVisible(true)
        self.ui.m_text1:setString(CC_CMDITOA(info.point))
        self.ui.m_introTxt:setString("")

        if info.hasGot == "1" then
            self.ui.m_rewardBtn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("168524"))
        else
            self.ui.m_rewardBtn:setEnabled(info.canGet)
        end
    end
        
    self:refreshReward()
end

function RankRewardCell:refreshReward()
    local rwdData = GlobalData:call("getCachedRewardData", tostring(self.info.rewardId))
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
    
    self.ui.m_itemNode:removeAllChildren()
    

    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_itemNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(0)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_itemNode:addChild(scrollView)

    local isPad = CCCommonUtilsForLua:isIosAndroidPad()
    local contentNode = cc.Node:create()
    local width = 0
    for index, reward in ipairs(rewardItems) do
        local itemNode = cc.Node:create()
        local numBg = CCLoadSprite:createSprite("W_tongyongjianbian01.png")
        numBg:setColor(cc.c3b(0, 0, 0))
        numBg:setScale(0.6, 0.6)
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
                touchParentNode = self.ui.m_itemNode,
            }
        )
        itemNode:setPosition((index - 0.5) * itemWidth, itemWidth / 2)
        itemNode:addChild(numBg)
        itemNode:addChild(numLabel)
        contentNode:addChild(itemNode)
        width = width + itemWidth
    end

    scrollView:addChild(contentNode)
    scrollView:setContentSize(CCSize(width, viewSize.height))
    if width <= viewSize.width then
        scrollView:setTouchEnabled(false)
    else
        scrollView:setTouchEnabled(true)
    end
end

function RankRewardCell:onEnter()
    registerScriptObserver(self, self.refreshReward, MSG_GET_REWARD_DETAIL_BACK)
end

function RankRewardCell:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function RankRewardCell:onClickReward()
    self.ctrl:reqBossReward(self.info.rewardIndex)
    self.ui.m_rewardBtn:setEnabled(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("168524"))
    self.info.hasGot = "1"
end

return RankRewardCell