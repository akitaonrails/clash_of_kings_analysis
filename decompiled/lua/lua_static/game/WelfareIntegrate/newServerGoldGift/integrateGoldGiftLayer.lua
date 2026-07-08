--新服金币礼包 fhb 20190926

local integrateGoldGiftLayer = class("integrateGoldGiftLayer", function()
    return CCTableViewCell:new()
end)

local GoldGiftController = require("game.WelfareIntegrate.newServerGoldGift.GoldGiftController").getInstance()

function integrateGoldGiftLayer:create(param)
    Drequire("game.WelfareIntegrate.newServerGoldGift.integrateGoldGiftLayer_ui"):create(self)
    self:refreshUI(param)

    return view
end

function integrateGoldGiftLayer:refreshUI(param)
    utils.dump(param,"integrateGoldGiftLayer:refreshUI")
    if param ==nil then 
        return 
    end

    if param.params then
        self.m_nowData = param.params
        --utils.dump(self.m_nowData,"integrateGoldGiftLayer:refreshUI")
    else
        return
    end

    if param and param.index then
        local picName = string.format("ns_gift_0%d.png", param.index)
        cclog("integrateGoldGiftLayer picName = %s", picName)
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(picName)
        self.ui.m_sprAd:setSpriteFrame(frame)
    end

    --适配
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.m_TopTextNode:setPositionY(-250)
    end

    if param.index == 1 then
        self.ui.m_awardLabel:setString(getLang("350358"))
    elseif param.index == 2 then
        self.ui.m_awardLabel:setString(getLang("350359"))
    elseif param.index == 3 then
        self.ui.m_awardLabel:setString(getLang("350360"))
    end

    self.ui.m_xiangouLabel:setString(string.format('%s/%s',self.m_nowData.buyNum,self.m_nowData.maxNum))
    if self.m_nowData.buyNum >= self.m_nowData.maxNum then 
        self.ui.m_goldIcon:setVisible(false) 
        self.ui.m_gold:setVisible(false)
        self.ui.m_boughtLabel:setVisible(true)
        self.ui.m_btnBuy:setEnabled(false)
    else
        self.ui.m_goldIcon:setVisible(true) 
        self.ui.m_gold:setVisible(true)
        self.ui.m_gold:setString(self.m_nowData.gold)
        self.ui.m_btnBuy:setEnabled(true)
        self.ui.m_boughtLabel:setVisible(false)
    end

    self.rewards = GoldGiftController:getRewards(param.index)
    -- 奖励
    --dump(self.rewards,"integrateGoldGiftLayer self.rewards",10)
    local _rewardList = {}
    for i, _reward in pairs(self.rewards.data or {}) do
        table.insert(_rewardList, {type = 0, itemId = tonumber(_reward.value.id), num = tonumber(_reward.value.num)})
    end

    self.ui.m_btnScroll:setSwallowsTouches(true)
    --dump(_rewardList,"integrateGoldGiftLayer _rewardList",10)
    self.ui:setTableViewDataSource("m_tableView", _rewardList)
end

function integrateGoldGiftLayer:refresh(param)
    self:refreshUI(param)
end

function integrateGoldGiftLayer:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0, false)
end

function integrateGoldGiftLayer:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

-- 点击购买
function integrateGoldGiftLayer:onClickBtnBuy( )
    --self.ui.m_btnBuy:setEnabled(false)
    GoldGiftController:reqBuyGiftData(self.m_nowData.exchangeId)
end

function integrateGoldGiftLayer:update(dt)
    self:setLastTime(self.m_nowData.refreshType)
end

function integrateGoldGiftLayer:setLastTime(type)
    local nowtime = tonumber(GlobalData:call("getWorldTime"))
    local endtime = GoldGiftController:getEndTime() / 1000
    local nextdaytime = self:getNextDay()
    local nextWeekTime = self:getNextMonday()

    local lastTime = 0    
    if not endtime then return end        
    lastTime = format_time(endtime - nowtime)

    if type == "1" then
        self.ui.m_lastTimeLabel:setString(lastTime)    
    elseif type == "2" and nextWeekTime then
        local refreshTime = format_time(nextWeekTime - nowtime)
        if nextWeekTime < endtime then 
            self.ui.m_lastTimeLabel:setString(refreshTime)
        else
            self.ui.m_lastTimeLabel:setString(lastTime)  
        end  
    elseif type == "3" and nextdaytime then
        local refreshTime = format_time(nextdaytime - nowtime)
        if nextdaytime < endtime then 
            self.ui.m_lastTimeLabel:setString(refreshTime)
        else
            self.ui.m_lastTimeLabel:setString(lastTime)   
        end
    end
end

function integrateGoldGiftLayer:getNextDay()
    local nowtime = tonumber(GlobalData:call("getWorldTime"))
    return nowtime - nowtime % 86400 + 86400
end

function integrateGoldGiftLayer:getNextMonday()
    local nowtime = tonumber(GlobalData:call("getWorldTime"))
    local mark = os.date("!%a;%b;%d;%Y;%W", nowtime)
    local slots = splitString(mark, ";")
    local week = {  ["Mon"]=1,
                    ["Tue"]=2,
                    ["Wed"]=3,
                    ["Thu"]=4,
                    ["Fri"]=5,
                    ["Sat"]=6,
                    ["Sun"]=7,
                 }

    local dayOfWeek = slots[1] --星期几
    --local monthOfYear = slots[2] --几月份
    --local dayOfMonth = slots[3] --第几天
    --local yearOfCentury = slots[4] -- 完整年份
    --local whichWeek = atoi(slots[5]) --第几周

    return nowtime - nowtime % 86400 + 86400 * (8 - week[dayOfWeek])
end

return integrateGoldGiftLayer