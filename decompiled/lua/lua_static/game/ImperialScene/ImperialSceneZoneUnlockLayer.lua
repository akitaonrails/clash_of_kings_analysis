--[[ 
    城内区域解锁
    @author: Awen
    @date: 2021-02-19
 ]]
local ImperialSceneZoneUnlockLayer = class("ImperialSceneZoneUnlockLayer", function()
	return cc.Layer:create()
end)
local ImperialSceneZoneUnlockManager = require("game.ImperialScene.ImperialSceneZoneUnlockManager").getInstance()
local LAYER_CLOUD = 100
local LAYER_CLOUD_LOCK = 200
local LAYER_HINT = 300

function ImperialSceneZoneUnlockLayer.create()
	local layer = ImperialSceneZoneUnlockLayer.new()
	layer:initLayer()
	return layer
end

function ImperialSceneZoneUnlockLayer:initLayer()
    CCLoadSprite:call("doResourceByCommonIndex", 2, true)
    CCLoadSprite:call("doResourceByCommonIndex", 9, true)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    local function onTouch(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)

    self:addTileLock()
    self:addCloud()
end

function ImperialSceneZoneUnlockLayer:addTileLock()
    local scene = ImperialScene:call("getInstance")
    if scene then
        for _,v in ipairs(ImperialSceneZoneUnlockManager:getBlockList() or {}) do
            if v.status == "0" then
                local pos = atoi(ImperialSceneZoneUnlockManager:getTilePos(v.id))
                if pos > 0 then
                    local node = scene:call("getBuildByPos", pos)
                    if node then
                        self:closeSchedule()
            
                        local bgLock = CCLoadSprite:call("createScale9Sprite", "bg_box.png");
                        bgLock:setContentSize(cc.size(80, 80))
                        bgLock:setPosition(ccp(node:getPositionX() + 130, node:getPositionY() + 70))
                        self:addChild(bgLock)
                        v.node = bgLock

                        local lock = CCLoadSprite:createSprite("UI_UseSkill_lock.png")
                        lock:setPosition(ccp(40, 40))
                        bgLock:addChild(lock)
                    end
                end
            else
            end
        end
    end
end

function ImperialSceneZoneUnlockLayer:addCloud()
    self.nodeCloudList = {}
    local isLock = true
    for i,v in ipairs(ImperialSceneZoneUnlockManager:getZoneList() or {}) do
        self.nodeCloudList[i] = {}
        if v.status == "0" then
            local config = ImperialSceneZoneUnlockManager:getConfig(v.id)
            
            for _,vv in ipairs(config.cloud or {}) do
                local spr = CCLoadSprite:createSprite("Cloud.png")
                spr:setPosition(ccp(vv.x, vv.y))
                if vv.scale then
                    spr:setScale(vv.scale)
                end
                if vv.rotation then
                    spr:setRotation(vv.rotation)
                end
                if vv.touch then
                    spr:setTag(1)
                end
                self:addChild(spr, LAYER_CLOUD)
                table.insert(self.nodeCloudList[i], spr)
            end

            if isLock and config.lock then
                isLock = false
                self:addZoneLock(i, config)
            end
        end
    end
end

function ImperialSceneZoneUnlockLayer:addZoneLock(index, config)
    local bgLock = CCLoadSprite:call("createScale9Sprite", "bg_box.png");
    bgLock:setContentSize(cc.size(80, 80))
    bgLock:setPosition(ccp(config.lock.x, config.lock.y))
    self:addChild(bgLock, LAYER_CLOUD_LOCK)
    table.insert(self.nodeCloudList[index], bgLock)

    local lock = CCLoadSprite:createSprite("UI_UseSkill_lock.png")
    lock:setPosition(ccp(40, 40))
    bgLock:addChild(lock)
end

function ImperialSceneZoneUnlockLayer:showHint(type, index)
    local data = nil
    local pos = nil
    if type == 1 then
        local list = ImperialSceneZoneUnlockManager:getZoneList()
        local firstIndex = nil
        for i,v in ipairs(list or {}) do
            if v.status == "0" and firstIndex == nil then
                firstIndex = i
                break
            end
        end
        data = list[index]
        if firstIndex ~= index then
            LuaController:flyHint("", "", getLang("52121201", data.unlockpara))  --52121201=需要城堡达到{0}级才可以解锁
            return
        end
        pos = ImperialSceneZoneUnlockManager:getConfig(data.id).lock
    else
        data = ImperialSceneZoneUnlockManager:getBlockList(index)
        local position = atoi(ImperialSceneZoneUnlockManager:getTilePos(data.id))
        if position > 0 then
            local scene = ImperialScene:call("getInstance")
            if scene then
                local node = scene:call("getBuildByPos", position)
                if node then
                    pos = ccp(node:getPositionX() + 130, node:getPositionY() + 220)
                else
                    return
                end
            end
        end
    end
    self.curType = type
    self.curIndex = index

    -- local scene = ImperialScene:call("getInstance")
    -- if scene then
    --     scene:call("onMoveToPos", pos.x, pos.y, 2, 1, 1, true)
    -- end
    if self.nodeHint == nil then
        self.nodeHint = cc.Node:create()

        local bg = CCLoadSprite:call("createScale9Sprite", "bg_box.png")
	    bg:setContentSize(cc.size(350, 200))
        self.nodeHint:addChild(bg)

        local lock = CCLoadSprite:createSprite("UI_UseSkill_lock.png")
        lock:setPosition(ccp(-130, 10))
        self.nodeHint:addChild(lock)

        self.labelTitle = cc.Label:createWithSystemFont("", "Helvetica", 32, cc.size(0,0))
        self.labelTitle:setPosition(ccp(0, 60))
        self.labelTitle:setColor(cc.c3b(253, 90, 7))
        self.nodeHint:addChild(self.labelTitle)

        self.labelHint = cc.Label:createWithSystemFont("", "Helvetica", 28, cc.size(0,0))
        self.labelHint:setPosition(ccp(-100, 25))
        self.labelHint:setAnchorPoint(ccp(0, 1))
        self.nodeHint:addChild(self.labelHint)

        self.btnUnlock = cc.ControlButton:create(getLang("102113"), "Helvetica", 26)   --102113=解锁
        self.btnUnlock:setPreferredSize(cc.size(200, 60))
        self.btnUnlock:setAnchorPoint(cc.p(0.5, 0.5))
        self.btnUnlock:setPositionY(-60)
        CCCommonUtilsForLua:call("setButtonSprite", self.btnUnlock, "BTN_huanganniu.png")
        local function onClick( ... )
            if self.curType == 1 then
                local data = ImperialSceneZoneUnlockManager:getZoneList(self.curIndex)
                if FunBuildController:call("getMainCityLv") >= atoi(data.unlockpara) then
                    ImperialSceneZoneUnlockManager:unlock(data.id, data.unlocktype)
                else
                    LuaController:flyHint("", "", getLang("52121201", data.unlockpara))  --52121201=需要城堡达到{0}级才可以解锁
                end
            else
                local data = ImperialSceneZoneUnlockManager:getBlockList(self.curIndex)
                if GlobalData:call("getPlayerInfo"):call("getTotalPower") >= atoi(data.unlockpara) then
                    ImperialSceneZoneUnlockManager:unlock(data.id, data.unlocktype)
                end
            end
        end
        self.btnUnlock:addHandleOfControlEvent(onClick, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        self.nodeHint:addChild(self.btnUnlock)

        self:addChild(self.nodeHint, LAYER_HINT)
    end
    
    local value = 0
    if data.unlocktype == "1" then
        self.labelTitle:setString(getLang("52121202"))                  --52121202=区域解锁
        self.labelHint:setString(getLang("52121203", data.unlockpara))  --52121203=城堡等级：{0}级
        value = FunBuildController:call("getMainCityLv")
    else
        self.labelTitle:setString(getLang("52121204"))                  --52121204=清理地块
        self.labelHint:setString(getLang("52121205", data.unlockpara))  --52121205=战力:{0}
        value = GlobalData:call("getPlayerInfo"):call("getTotalPower")
    end
    if value >= atoi(data.unlockpara) then
        self.labelHint:setColor(cc.c3b(236, 220, 170))
    else
        self.labelHint:setColor(cc.c3b(255, 0, 0))
    end
    self.nodeHint:setVisible(true)
    self.nodeHint:setPosition(ccp(pos.x, pos.y))
end

function ImperialSceneZoneUnlockLayer:hideHint()
    if self.nodeHint then
        self.nodeHint:setVisible(false)
    end
end

function ImperialSceneZoneUnlockLayer:unlockZone(index)
    self:hideHint()
    
    local data = ImperialSceneZoneUnlockManager:getZoneList(index)
    local config = ImperialSceneZoneUnlockManager:getConfig(data.id)
    if table.isNilOrEmpty(config) == false then
        local scene = ImperialScene:call("getInstance")
        if scene then
            scene:call("onMoveToPos", config.lock.x, config.lock.y, 2, 1, 1, true)
        end
            
        for i,v in ipairs(self.nodeCloudList[index] or {}) do
            v:runAction(cc.Sequence:create(
                cc.DelayTime:create(1.2),
                cc.Spawn:create(
                    cc.ScaleBy:create(1, 0.5),
                    cc.FadeOut:create(1)
                ),
                cc.RemoveSelf:create()
            ))
        end
        self.nodeCloudList[index] = {}
        local size = ImperialSceneZoneUnlockManager:getZoneSize()
        if index < size then
            index = index + 1
            data = ImperialSceneZoneUnlockManager:getZoneList(index)
            config = ImperialSceneZoneUnlockManager:getConfig(data.id)
            self:addZoneLock(index, config)
        end
    end
end

function ImperialSceneZoneUnlockLayer:unlockTile(index)
    self:hideHint()
    CCSafeNotificationCenter:postNotification("FunBuild::resetColor")
    if ImperialSceneZoneUnlockManager:getBlockList(index).node then
        ImperialSceneZoneUnlockManager:getBlockList(index).node:runAction(cc.Sequence:create(
            cc.Spawn:create(
                cc.ScaleBy:create(0.5, 0.5),
                cc.FadeOut:create(0.5)
            ),
            cc.RemoveSelf:create()
        ))
        ImperialSceneZoneUnlockManager:getBlockList(index).node = nil
    end
end

function ImperialSceneZoneUnlockLayer:onEnter()
    registerScriptObserver(self, self.unlock, "ImperialSceneZoneUnlockLayer:unlock")
    self:closeSchedule()
    self.schedule = self:getScheduler():scheduleScriptFunc(function(dt) self:addTileLock() end, 1, false)
end

function ImperialSceneZoneUnlockLayer:onExit()
    unregisterScriptObserver(self, "ImperialSceneZoneUnlockLayer:unlock")
    self:closeSchedule()
end

function ImperialSceneZoneUnlockLayer:closeSchedule()
    if self.schedule then
        self:getScheduler():unscheduleScriptEntry(self.schedule)
        self.schedule = nil
    end
end

function ImperialSceneZoneUnlockLayer:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self:hideHint()
    for i,v in ipairs(self.nodeCloudList or {}) do
        for _,vv in ipairs(v or {}) do
            if vv:getTag() > 0 and isTouchInsideVis(vv, x, y) then
                self:showHint(1, i)
                return false
            end
        end
    end

    for i,v in ipairs(ImperialSceneZoneUnlockManager:getBlockList()) do
        if v.node and isTouchInsideVis(v.node, x, y) then
            self:showHint(2, i)
            return false
        end
    end
    return true
end

function ImperialSceneZoneUnlockLayer:onTouchMoved(x, y)
    if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 10 then
        self:hideHint()
    end
end

function ImperialSceneZoneUnlockLayer:onTouchEnded(x, y)
end

return ImperialSceneZoneUnlockLayer