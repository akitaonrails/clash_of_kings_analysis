local ArtillerySelectView = class("ArtillerySelectView",
    function()
        return PopupBaseView:create()
    end
)

local ARTILLERY_ATTACK = 25

function ArtillerySelectView:create(param)
    local view = ArtillerySelectView.new()
    Drequire("game.artillery.ArtillerySelectView_ui"):create(view, 1)
    if view:initView(param) then
        return view
    end
end

function ArtillerySelectView:initView(param)
    self.param = param
    self.pointIndex = atoi(param.index)
    self.pointType = atoi(param.pointType)
    self.artilleryManager = require("game.artillery.ArtilleryManager")
    self.artilleries = self.artilleryManager.getArtilleriesByPointType(self.pointType)
    self:setHDPanelFlag(true)
    self.funbuildOpen = FunBuildController:call("isFunBuildOpen", FUN_BUILD_ARTILLERY)

    CCLoadSprite:call("loadDynamicResourceByName", "artillery_face")

    local function touchFun(artilleryId)
        self.artilleryId = artilleryId
        self:onEnterFrame()
    end

    for k, v in ipairs(self.artilleries) do
        v.touchFun = touchFun
        v.touchArea = self.ui.m_listNode
        v.par = self
    end

    dump(self.artilleries, "self.artilleries")

    self.ui:setTableViewDataSource("m_listTableView", self.artilleries)

    self.ui.m_useButton:setEnabled(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton, getLang("9490011"))

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        print("touchHandle", eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    return true
end

function ArtillerySelectView:onEnterFrame()
    if self.artilleryId then
        local artilleryData = self.artilleryManager.getArtilleryData(self.artilleryId)
        local now = GlobalData:call("getTimeStamp")
        local canAttack = now >= atoi(artilleryData.timeStamp)
        local unlock = artilleryData.buildUnlock and artilleryData.techUnlock and artilleryData.sagaUnlock
        unlock = artilleryData.greenUnlock or unlock
        local enough = atoi(artilleryData.num) > 0
        if canAttack then
            self.ui.m_useButton:setEnabled(unlock and self.funbuildOpen)
            if artilleryData.greenUnlock and enough == false then
                self.ui.m_useButton:setEnabled(false)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton, getLang("9490011"))
            elseif self.funbuildOpen and enough == false then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton, getLang("9490096"))
            else
                self.ui.m_useButton:setEnabled(true)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton, getLang("9490011"))
            end
        else
            local rest = atoi(artilleryData.timeStamp) - now
            self.ui.m_useButton:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton, format_time(rest))
        end
    else
        self.ui.m_useButton:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_useButton, getLang("9490011"))
    end
end

function ArtillerySelectView:onEnter()
    self:setTitleName(getLang("9490011"))
    local function callback1() self:call("closeSelf") end
    local function callback2() self:removeWaitInterface() end
    local handler1 = self:registerHandler(callback1)
    local handler2 = self:registerHandler(callback2)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "artillery.attack")
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "artillery.remove")

    self:onEnterFrame()
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function()
        self:onEnterFrame()
    end, 1, false))
end

function ArtillerySelectView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "artillery.attack")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "artillery.remove")
end

function ArtillerySelectView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end

    if not isTouchInside(self.ui.m_listNode, x, y) and not isTouchInside(self.ui.m_useButton, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end

    return false
end

function ArtillerySelectView:onTouchEnded(x, y)
    if ccpDistance(self.m_touchPoint, ccp(x, y)) > 20 then return end

    if not isTouchInside(self.ui.m_touchNode, x, y) then
        self:call("closeSelf")
    end

    if not isTouchInside(self.ui.m_listNode, x, y) and not isTouchInside(self.ui.m_useButton, x, y) then
        Dprint("clear self.artilleryId")
        self.artilleryId = nil
    end
end

function ArtillerySelectView:onUseButtonClick()
    Dprint("ArtillerySelectView:onUseButtonClick")

    local artilleryData = self.artilleryManager.getArtilleryData(self.artilleryId)
    local enough = atoi(artilleryData.num) > 0
    if enough then
        self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_useButton)
        self.artilleryManager.attack(self.pointIndex, ARTILLERY_ATTACK, self.artilleryId, 1) 
    else
        self:gotoProduce()
    end
end

function ArtillerySelectView:gotoProduce( ... )
    PopupViewController:call("removeAllPopupView")

    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_ARTILLERY)

    if buildId ~= 0 then
        local world = WorldMapView:call("instance")
        if world then
            world:call("leaveWorld")
        end

        FunBuildController:call("getInstance"):setProperty("willMoveToBuildId", buildId)
    end
end

function ArtillerySelectView:removeWaitInterface()
    if self.m_waitInterface then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
end

return ArtillerySelectView
