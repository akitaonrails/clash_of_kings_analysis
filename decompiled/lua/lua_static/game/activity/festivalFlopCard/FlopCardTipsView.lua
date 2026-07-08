local FlopCardTipsView = class("FlopCardTipsView", function()
    return PopupBaseView:create()
end
)
FlopCardTipsView.__index = FlopCardTipsView
local tipsNodePosX = 94.8
local tableNodePosX = 77

local FestivalFlopCardController = require("game.activity.festivalFlopCard.FestivalFlopCardController")

------------------------------------------ FlopCardTipsView Start --------------------------------------------
function FlopCardTipsView:create(tbl, showRate)
    -- dump("FlopCardTipsView:create")
    local view = FlopCardTipsView.new()
    Drequire("game.activity.festivalFlopCard.FlopCardTipsView_ui"):create(view, 0)
    if view:initView(tbl, showRate) == false then
        return nil
    end
    return view
end

function FlopCardTipsView:isOptimizationV1(  )
    return FestivalFlopCardController:isOptimizationV1()
    -- return false
end

function FlopCardTipsView:initView(tbl, showRate)
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.m_info = tbl.lotteryInfo
    self.m_showRate = showRate

    self.ui.txt_title1:setString(getLang("350051"))-- 350051=白宝石牌组
    self.ui.txt_title2:setString(getLang("350053"))-- 350053=蓝宝石牌组
    self.ui.txt_title3:setString(getLang("350054"))-- 350054=橙宝石牌组
    self:refreshData()
    local tomorrowTime = GlobalDataCtr.getTomorrowTime()
    cc.UserDefault:getInstance():setStringForKey("FLOPCARD_TIPS_SHOW_TIME", tomorrowTime)
    cc.UserDefault:getInstance():flush()
    return true
end

function FlopCardTipsView:onEnter()
    -- dump("FlopCardTipsView:onEnter")
end

function FlopCardTipsView:onExit()
    -- dump("FlopCardTipsView:onExit")

end

function FlopCardTipsView:onReward1Click(  )
    self.ui.m_reward1:setEnabled(false)
    self.ui.m_reward2:setEnabled(true)
    self.ui.m_reward3:setEnabled(true)
    self:refreshRewardShow(1)
end
function FlopCardTipsView:onReward2Click(  )
    self.ui.m_reward1:setEnabled(true)
    self.ui.m_reward2:setEnabled(false)
    self.ui.m_reward3:setEnabled(true)
    self:refreshRewardShow(3)
end
function FlopCardTipsView:onReward3Click(  )
    self.ui.m_reward1:setEnabled(true)
    self.ui.m_reward2:setEnabled(true)
    self.ui.m_reward3:setEnabled(false)
    self:refreshRewardShow(5)
end
function FlopCardTipsView:refreshRewardShow( index )
    if not self.m_lotteryInfo then
        self.m_lotteryInfo = {}
        local flop_card = CCCommonUtilsForLua:getGroupByKey("flop_card")
        local tempTbl = {}
        for k,v in pairs(flop_card) do
            if not tempTbl[tonumber(v.cards_group)] then
                tempTbl[tonumber(v.cards_group)] = {}
            end
            local tempInfo = {}
            tempInfo.goodsId = v.goods
            tempInfo.new = v.new
            tempInfo.display = v.display
            tempInfo.is_rate = v.is_rate
            tempTbl[tonumber(v.cards_group)][v.goods] = tempInfo
        end
        for k,v in pairs(tempTbl) do
            if not self.m_lotteryInfo[tonumber(k)] then
                self.m_lotteryInfo[tonumber(k)] = {}
            end
            local i = 1
            for a,b in pairs(v) do
                self.m_lotteryInfo[tonumber(k)][i] = b
                i = i + 1
            end
            table.sort( self.m_lotteryInfo[tonumber(k)], function(a, b)
                return (tonumber(a.display) or 0) < (tonumber(b.display) or 0)
            end)
        end
    end
    self.m_nowIndex = index

    if self:isOptimizationV1() then
        self.ui:setTableViewDataSource("m_infoList", self:_mergeData(self.m_lotteryInfo[self.m_nowIndex]))
    else
        self.ui:setTableViewDataSource("m_infoList", self.m_lotteryInfo[self.m_nowIndex])
    end
end

function FlopCardTipsView:_mergeData( tbl )
    local res = {}
    local rawNum = 4
    for i,v in ipairs(tbl) do
        local ti = math.floor((i - 1) / rawNum) + 1
        res[ti] = res[ti] or {}
        table.insert(res[ti],v)
    end
    return res
end

function FlopCardTipsView:onRewardBtnClick(  )
    self.ui.node_tips:setPositionX(99999)
    self.ui.m_infoList:setPositionX(tableNodePosX)
    self.ui.node_rewardTab:setVisible(true)
    self.ui.m_gaiLvBtn:setEnabled(true)
    self.ui.m_rewardBtn:setEnabled(false)
end

function FlopCardTipsView:onGaiLvBtnClick(  )
    self.ui.node_tips:setPositionX(tipsNodePosX)
    self.ui.m_infoList:setPositionX(99999)
    self.ui.node_rewardTab:setVisible(false)
    self.ui.node_tips:setPositionX(tipsNodePosX)
    self.ui.m_gaiLvBtn:setEnabled(false)
    self.ui.m_rewardBtn:setEnabled(true)
end

function FlopCardTipsView:createTips(  )
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.node_tips:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.node_tips:addChild(scrollView)

    local msgLabel = cc.Label:createWithSystemFont(getLang("9200647", self.m_showRate), "Helvetica", 18, cc.size(viewSize.width,0)) 
    msgLabel:setColor(cc.c3b(255, 255, 255))
    msgLabel:setAnchorPoint(cc.p(0, 0))
    scrollView:addChild(msgLabel)
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight));
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight));
end

function FlopCardTipsView:refreshData(  )
    self:onRewardBtnClick()
    self.ui.m_titleLabel:setString(getLang("9200640"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("9200644"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gaiLvBtn, getLang("9200645"))

    -- self.ui:setTableViewDataSource("m_infoList", self.m_info)-- 优化项，不看后端奖池，以前端表flop_card为准
    self:onReward1Click()

    self:createTips()
end

function FlopCardTipsView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_touchNode, x, y) then
        self:call("closeSelf")
    end
    return true
    
end

function FlopCardTipsView:onTouchMoved(x, y)
end

function FlopCardTipsView:onTouchEnded(x, y)
end

return FlopCardTipsView
