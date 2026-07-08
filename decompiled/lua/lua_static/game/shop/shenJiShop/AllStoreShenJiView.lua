
local AllStoreShenJiView = class("AllStoreShenJiView",
    function()
        return cc.Layer:create()
    end
)
AllStoreShenJiView.__index = AllStoreShenJiView

AllStoreShenJiView.labelDelta = 40

local MSG_NEUTRAL_STORE_CHANGE = "msg_neutral_store_change"
local NEUTRAL_SHOP_INFO_REFRESH = "NEUTRAL_SHOP_INFO_REFRESH"


---------------------------信息 Start ---------------------------
NeutralShopInfoCmd = class("NeutralShopInfoCmd", LuaCommandBase)
function NeutralShopInfoCmd.create()
    local ret = NeutralShopInfoCmd.new()
    ret:initWithName("neutral.show.shop")
    return ret
end

function NeutralShopInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("NeutralShopInfoCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification(NEUTRAL_SHOP_INFO_REFRESH,params)
    return true
end
--------------------------- 信息 End ---------------------------



function AllStoreShenJiView:create(viewSize)
 local view = AllStoreShenJiView.new()
    Drequire("game.shop.shenJiShop.AllStoreShenJiView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function AllStoreShenJiView:initView()
    --礼包
    -- local show_type = 54
    -- local itemList = LiBaoController.getInstance():getExchangeListByShowType(show_type)
    -- if #itemList > 0 then
    --     local advNode = require("game.LiBao.LuaGoldExchangeAdView").new(show_type, true)
    --     if (advNode) then
    --         self.ui.m_adBaseNode:addChild(advNode)
    --     end
    -- else -- 无礼包
    --     local deltaHeight = self.ui.m_adBaseNode:getContentSize().height
    --     self.ui.node_top:setPositionY(self.ui.node_top:getPositionY() + deltaHeight )
    --     local bgHeight = self.ui.m_downBgSpr:getPreferredSize().height
    --     local bgScaleY = (bgHeight + deltaHeight) / bgHeight
    --     self.ui.m_downBgSpr:setScaleY(bgScaleY)
    --     self.ui.m_infoList:setViewSize(
    --         cc.size(
    --             self.ui.m_infoList:getViewSize().width, 
    --             self.ui.m_infoList:getViewSize().height + deltaHeight))

    -- end
    self.m_activityEndTime = 0 -- 道具刷新时间，阶段1
    self:updateUI()
    return true
end

function AllStoreShenJiView:updateUI(  )
    -- self.ui.m_titleTxt:setString(getLang("165295"))
    local tbl = ToolController:getSellItemsByScaleType("17")
    self.m_beginTime = 0
    self.m_times_refresh = 0
    if tbl and #tbl > 0 and tbl[1] and tbl[1].m_beginTime and tbl[1].m_times_refresh then
        self.m_beginTime = tonumber(tbl[1].m_beginTime) / 1000
        self.m_times_refresh = tonumber(tbl[1].m_times_refresh)
    end
    self.ui:setTableViewDataSource("m_infoList", tbl)
    -- self.ui.m_nameTxt:setString(getLang("9400879","Lv." .. 1))-- 商店等级
    -- self.ui.m_upDesTxt:setString(getLang("115345", 100))  -- 建筑值
    -- self.ui.m_levelTxt:setString(getLang(""))-- 300%加成道具剩余时间
    -- self.ui.m_levelTxt2:setPositionX(self.ui.m_levelTxt:getContentSize().width + self.ui.m_levelTxt:getPositionX() + AllStoreShenJiView.labelDelta)
    -- self.ui.m_levelTxt2:setString(getLang(""))
    -- self.ui.m_prerogativeSign:setVisible(false)--积分隐藏
    -- self.ui.m_timeTxt:setString(getLang("102164"))--购买刷新时间
    -- self.ui.m_timeTxt2:setPositionX(self.ui.m_timeTxt:getContentSize().width + self.ui.m_timeTxt:getPositionX() + AllStoreShenJiView.labelDelta)
    -- self.ui.m_helpBtn:setVisible(false)
    -- self.ui.m_svipPointTxt:setString(tostring(newNeutralScore))--现在阶段
    local cmd = NeutralShopInfoCmd.create()
    cmd:send()
end

function AllStoreShenJiView:onEnter()
    registerScriptObserver(self, self.updateUI , MSG_NEUTRAL_STORE_CHANGE)
    registerScriptObserver(self, self.onRefresh , NEUTRAL_SHOP_INFO_REFRESH)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0)
end

function AllStoreShenJiView:onExit()
    unregisterScriptObserver(self, MSG_NEUTRAL_STORE_CHANGE)
    unregisterScriptObserver(self, NEUTRAL_SHOP_INFO_REFRESH)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function AllStoreShenJiView:onRefreshScore(  )
    local cmd = NeutralShopInfoCmd.create()
    cmd:send()
end

function AllStoreShenJiView:onRefresh( ref )
    --方案1按照结束时间刷新
    -- self.m_nowState = tonumber(ActivityController:call("getInstance"):getProperty("m_neutralState"))
    -- --结束时间
    -- self.m_nowStateEndTime = tonumber(ActivityController:call("getInstance"):getProperty("m_neutralStateEndTime"))
    -- --阶段时间
    -- self.m_neutral1RestTime = tonumber(GlobalData:call("shared"):getProperty("neutral1RestTime") ) * 3600
    -- self.m_neutral2PreFightTime = tonumber(GlobalData:call("shared"):getProperty("neutral2PreFightTime") ) * 3600
    -- self.m_neutral3FightTime = tonumber(GlobalData:call("shared"):getProperty("neutral3FightTime") ) * 3600
    -- self.m_neutral4PreCollectTime = tonumber(GlobalData:call("shared"):getProperty("neutral4PreCollectTime") ) * 3600
    -- self.m_neutral5CollectTime = tonumber(GlobalData:call("shared"):getProperty("neutral5CollectTime") ) * 3600
    -- --根据状态判断时间
    -- if self.m_nowState == 0 then
    --     self.m_activityEndTime = -self.m_neutral1RestTime
    -- elseif self.m_nowState == 1 then
    --     self.m_activityEndTime = self.m_neutral3FightTime + self.m_neutral4PreCollectTime + self.m_neutral5CollectTime
    -- elseif self.m_nowState == 2 then
    --     self.m_activityEndTime = self.m_neutral4PreCollectTime + self.m_neutral5CollectTime
    -- elseif self.m_nowState == 3 then
    --     self.m_activityEndTime = self.m_neutral5CollectTime
    -- elseif self.m_nowState == 4 then
    -- end
    -- self.m_activityEndTime = self.m_activityEndTime + self.m_nowStateEndTime + self.m_neutral1RestTime    

    --刷新积分    
    local info = dictToLuaTable(ref)
    if info.neutralShopScore then
        local newNeutralScore = info.neutralShopScore
        self.ui.m_svipPointTxt:setString(CC_CMDITOA(newNeutralScore))--现在阶段
    end
end
function AllStoreShenJiView:update(dt)
    --方案1 按照结束时间刷新
    -- local now = LuaController:call("getWorldTime")
    -- local lastTimeActivity = self.m_activityEndTime - now
    -- if lastTimeActivity > 0 then
    --     self.ui.m_timeTxt2:setString(format_time(lastTimeActivity))
    -- end

    --方案2 按照隔天刷新
    -- local curTime = GlobalData:call("getTimeStamp")
    -- local timeZone = GlobalDataCtr.getTimeZone()
    -- local tomorrowTime = GlobalDataCtr.getTomorrowTime()
    -- if not self.tomorrowTime then
    --     self.tomorrowTime = tomorrowTime
    -- else
    --     if self.tomorrowTime < tomorrowTime then
    --         -- 隔天，重新整理数据
    --         self.tomorrowTime = tomorrowTime
    --         ToolController:resetSellTimesByDayChange()
    --         self:updateUI()
    --         return
    --     end
    -- end
    -- local time = format_time(tomorrowTime - curTime)
    -- print("cjy time " , time) 
    -- self.ui.m_timeTxt2:setString(time)

    --方案3 按照配置天数刷新
    if self.m_times_refresh <= 0 then -- 刷新时间负数
        return
    end
    local curTime = GlobalData:call("getTimeStamp")
    if self.m_beginTime > 0 and self.m_times_refresh > 0 then
        local endTimeStamp = self.m_beginTime + self.m_times_refresh * 24 * 3600
        local time = endTimeStamp - curTime
        if time < 0 then -- 刷新机制配表，重复刷新
            local deltaTime = math.ceil((curTime - self.m_beginTime) / (self.m_times_refresh * 24 * 3600)) 
            time = self.m_beginTime + self.m_times_refresh * 24 * 3600 * deltaTime - curTime
            time = math.max(time , 0)
        end
        time = format_time(time)
        self.ui.m_timeTxt2:setString(time)
    else
        self.ui.m_timeTxt2:setString("")
    end
end

-- function AllStoreShenJiView:onHelpBtnClick(  )
--     LuaController:call("showFAQ","45264")
-- end

-- function AllStoreShenJiView:onGetPointBtnClick()
--     Dprint("WorldMineRankView:onClickGetMore")
--     local WorldMineHowView = Drequire("game.city.WorldMineHowView")
--     local view = WorldMineHowView:create()
--     PopupViewController:addPopupView(view)
-- end

return AllStoreShenJiView

