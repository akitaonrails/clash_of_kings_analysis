
local NationalWarResCollectRewardView = class("NationalWarResCollectRewardView",
    function()
        return PopupBaseView:create()
    end
)
NationalWarResCollectRewardView.__index = NationalWarResCollectRewardView

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarResCollectRewardView:create(info)
    dump("NationalWarResCollectRewardView:create+++")
    local view = NationalWarResCollectRewardView.new()
    Drequire("game.NationalWar.NationalWarResCollectRewardView_ui"):create(view)
    if view:initView(info) then
        return view
    end
    return ret
end

function NationalWarResCollectRewardView:initView(info)
    self.m_info = info
    dump(self.m_info, "NationalWarResCollectRewardView:initView --", 10)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self.ui.m_lblDesCollectTime:setString(getLang("9200844"))
    self.ui.m_lblRuleDes:setString(getLang("108730"))

    if self.m_info.startOccupyTime and tonumber(self.m_info.startOccupyTime) >0 then
        self.ui.m_nodeCollectTime:setVisible(true)
        self.ui.m_lblConfigCollectTime:setVisible(false)
    else
        self.ui.m_nodeCollectTime:setVisible(false)
        self.ui.m_lblConfigCollectTime:setVisible(true)
    end
    
    self:getConfigData()
    self:setText()
    self:setCollectReward()
    self:setCollectTime()
    
    return true
end

function NationalWarResCollectRewardView:getConfigData()
    local useTable = nwCtl:replaceStringBySeaType("ek_resource_base")
    self.id = self.m_info.configId
    self.m_rewardId = CCCommonUtilsForLua:getPropByIdGroup(useTable,self.id, "goods_id")
    self.m_rewardNum = CCCommonUtilsForLua:getPropByIdGroup(useTable,self.id, "num")
    self.m_name = "9200842"
    self.m_collectTime = tonumber(CCCommonUtilsForLua:getPropByIdGroup(useTable,self.id, "collect_time"))
end

function NationalWarResCollectRewardView:setText()
    self.ui.m_titleLabel:setString(getLang(self.m_name))
    self.ui.m_lblConfigCollectTime:setString(getLang("9200844").. CC_SECTOA(self.m_collectTime))
    local info1 = getLang("9200843")
    self:createTitleAndContent(info1, self.ui.m_nodeContent)
end

function NationalWarResCollectRewardView:setCollectReward()
    local itemData = {type = 0, itemId = self.m_rewardId, num = tonumber(self.m_rewardNum)}
    
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 90, nil, self.ui.m_numLabel, nil, true)
end

function NationalWarResCollectRewardView:setCollectTime()
    self.startOccupyTime = tonumber(self.m_info.startOccupyTime)
    self:updateTime(1)
end

function NationalWarResCollectRewardView:createTitleAndContent(info, nodeInfo)
    local scrollView = cc.ScrollView:create()
    local viewSize = nodeInfo:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    nodeInfo:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(info, "Helvetica", 22, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
    
end

function NationalWarResCollectRewardView:onEnter()
    if self.entery ~= nil then
        self.entery = nil
    end    
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
    end, 1, false))
end

function NationalWarResCollectRewardView:onExit()
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
end

function NationalWarResCollectRewardView:updateTime(dt)
    local now = WorldController:call("getInstance"):call("getTime") / 1000
    if self.startOccupyTime <=0 or self.startOccupyTime > now then
        self.ui.m_progress:setScaleX(0)
        self.ui.m_lblCollectTime:setString(CC_SECTOA(0))
    else
        local timeOccupy = now - self.startOccupyTime
        self.ui.m_progress:setScaleX(math.min(1, timeOccupy / self.m_collectTime))
        self.ui.m_lblCollectTime:setString(CC_SECTOA(timeOccupy))
        if timeOccupy > self.m_collectTime then
            self:onCloseButtonClick()
        end
    end
end

function NationalWarResCollectRewardView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function NationalWarResCollectRewardView:onTouchMoved(x, y)
    self.touchedInView = false
end

function NationalWarResCollectRewardView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onCloseButtonClick()
    end
end

function NationalWarResCollectRewardView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return NationalWarResCollectRewardView

