-- 地块数据结构：
-- name        奇迹名字 默认为空
-- level       奇迹等级
-- maxdef      奇迹最大建筑值
-- curdef      奇迹当前建筑值
-- state       奇迹状态 对应KingdomMiracleManager的KingdomMiracleState
-- skin        奇迹皮肤 默认为空
-- speed       奇迹建筑值增减速度
-- updatetime  奇迹建筑值增减结束时间戳
-- owner       奇迹归属方服务器id
-- maxmarch    奇迹可集结最大上限
-- maxcontains 奇迹可容纳兵力最大上限
-- grid        奇迹地格范围

-------------------------------------------- MiracleDetailViewUnlock Begin --------------------------------------------

local MiracleDetailViewUnlock = class("MiracleDetailViewUnlock",
    function()
        return PopupBaseView:create()
    end
)
MiracleDetailViewUnlock.__index = MiracleDetailViewUnlock

function MiracleDetailViewUnlock:create(cityIndex)
    local view = MiracleDetailViewUnlock.new()
    if view:initView(cityIndex) == false then
        return nil
    end
    return view
end

function MiracleDetailViewUnlock:initView(cityIndex)
    if self:init(true, 1) == false then
        MyPrint("MiracleDetailViewUnlock init error")
        return false
    end
    MyPrint("MiracleDetailViewUnlock init succese")
    if cityIndex then
        self.m_cityIndex = cityIndex
    else
        MyPrint("MiracleDetailViewUnlock cityIndex is nil ")
    end

    self:setHDPanelFlag(true)
    local winSize = cc.Director:getInstance():getIFWinSize()

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/MiracleInfoDetaiViewClosed.ccbi"
    local isIpad = CCCommonUtilsForLua:isIosAndroidPad()
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("MiracleDetailViewUnlock loadccb error")
        return false
    end
    
    self:addChild(nodeccb)
    self.ccbNode = nodeccb
    if isIpad then
        self:setContentSize(winSize)
        nodeccb:setScale(2.4)
    else
        self:setContentSize(nodeccb:getContentSize())
    end
    
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        touchif:registerScriptTouchHandler(onTouch)
    end
    return true
end

function MiracleDetailViewUnlock:onEnter()
    MyPrint("MiracleDetailViewUnlock:onEnter registerScriptObserver")
    self:update(0)
    self.m_updateId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1.0, false)
end

function MiracleDetailViewUnlock:update( dt )
    --cjytest
    -- local updateTime = 1480348800
    -- local now = LuaController:call("getTimeStamp")
    -- local updateTimeFormate = updateTime - now
    -- updateTimeFormate = math.max(updateTimeFormate,0)
    -- self.m_jinduTTF:setString(format_time(updateTimeFormate))   

    MyPrint("MiracleDetailViewUnlock:refreshUpView")
    self.m_cityInfo = WorldController:call("getCityInfoByIndex", self.m_cityIndex)
    if self.m_cityInfo == nil then
        MyPrint("MiracleDetailViewUnlock cityInfo is nil")
        return
    end
    self.dataMap = self.m_cityInfo:call("getLuaMap")
    if self.dataMap == nil then
        MyPrint("MiracleDetailViewUnlock cityInfo is nil")
        return
    else
        if self.dataMap.state ~= nil then
            miracleNowState = tonumber(self.dataMap.state)
            if miracleNowState == KingdomMiracleState.Creating and self.dataMap.updatetime then
                local updateTime = self.dataMap.updatetime / 1000
                local now = LuaController:call("getTimeStamp")
                local updateTimeFormate = updateTime - now
                updateTimeFormate = math.max(updateTimeFormate,0)
                self.m_jinduTTF:setString(getLang("165014",format_time(updateTimeFormate)))   
                self.m_titleTTF:setString(getLang("165009"))
                self.m_descripTTF:setString(getLang("165017"))         
            end                     
        end
    end  
end

function MiracleDetailViewUnlock:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_updateId)
end

function MiracleDetailViewUnlock:onTouchBegan(x, y)
    MyPrint("MiracleDetailViewUnlock onTouchBegan")
    if self.m_touchNode then
        if touchInside(self.m_touchNode,x,y) == false then
            self:call("closeSelf")
        end
    end 
    return false
end

function MiracleDetailViewUnlock:onTouchMoved(x, y)
end

function MiracleDetailViewUnlock:onTouchEnded(x, y)
end

return MiracleDetailViewUnlock

