DropDownNotificationController = class("DropDownNotificationController")

DropDownNotificationController.instance = nil

function DropDownNotificationController.getInstance()
    if not DropDownNotificationController.instance then
        DropDownNotificationController.instance = DropDownNotificationController.new()
    end
    return DropDownNotificationController.instance
end

function DropDownNotificationController:ctor()
    self.blockedNotifications = {}
    self.notificationQueue = {}
    self.blockAll = false
    self.waitForNotificationFinished = false
    self.offlineNotificationQueried = false

    self:readNotificationCfg()

    self:registerEvents()
end

function DropDownNotificationController:queryOfflineNotification()
    if not self.offlineNotificationQueried then
        self.offlineNotificationQueried = true
        local scene = cc.Director:sharedDirector():getRunningScene()
        self:realQueryNotification()
    end
end

function DropDownNotificationController:realQueryNotification()
    utils.requestServer("featureStateChange.data", {}, nil, function(tbl)
        dump(tbl, "featureStateChange.data")
        if not tbl.feature then return end
        for k,v in pairs(tbl.feature) do
            v.endTime = tonumber(v.endTime)
            self:handleNotification(v)
        end
    end ,nil)
end

function DropDownNotificationController:registerEvents()
    gNotifierCenter:listen("push_notification_test", self.test, self)
    gNotifierCenter:listen("DropDownNotification_flyAway", self.lastNotificationFinished, self)
end

function DropDownNotificationController:readNotificationCfg()
    self.notificationConfig = luaXmlController:getGroupByKey("luaxml_push_notification")
end

function DropDownNotificationController:blockNotification(key)
    self.blockedNotifications[key] = true
end

function DropDownNotificationController:blockAllNotification()
    self.blockAll = true
end

function DropDownNotificationController:unblockNotification(key)
    self.blockedNotifications[key] = nil
end

function DropDownNotificationController:unblockAllNotification()
    self.blockAll = false
end

function DropDownNotificationController:clearAllNotification()
    self.waitForNotificationFinished = false
    self.notificationQueue = {}
    gNotifierCenter:trigger("remove_dropdown_notification")
end

function DropDownNotificationController:lastNotificationFinished()
    self.waitForNotificationFinished = false

    if #self.notificationQueue > 0 then
        local notification = self.notificationQueue[1]
        table.remove(self.notificationQueue, 1)
        self:triggerNotification(notification)
    end
end

function DropDownNotificationController:handleNotification(notification)
    dump(notification, "handleNotification", 6)

    if isCrossServerNow() then return end                                   -- 当前是否是跨服
    if self.blockAll then return end                                        -- 当前是否屏蔽所有推送
    if self.blockedNotifications[notification.stateType] then return end    -- 这种类型的推送是否屏蔽
    if self:isNotificationExists(notification) then return end              -- 推送列表中是否已有此推送
    if not self:getNotificationCfg(notification) then return end            -- 此推送是否有相对应的配置

    notification.endTime = notification.endTime / 1000
    if self.waitForNotificationFinished then
        table.insert(self.notificationQueue, notification)
    else
        self:triggerNotification(notification)
    end
end

function DropDownNotificationController:triggerNotification(notification)
    self.waitForNotificationFinished = true
    local config = self:getNotificationCfg(notification)

    local size = cc.Director:getInstance():getIFWinSize()
    local scene = cc.Director:sharedDirector():getRunningScene()
    local notifyView = Drequire("game.DropDownNotificationCenter.DropDownNotification").new(config.icon..".png", config.des, tonumber(config.type), tonumber(notification.endTime), config.staff_get,tonumber(config.show_time))
    notifyView:setPosition(0, size.height-95)
    scene:addChild(notifyView)
end

function DropDownNotificationController:isNotificationExists(notification)
    for k,v in pairs(self.notificationQueue) do
        if v.name == notification.name and v.event == event then
            return true
        end
    end
    return false
end

function DropDownNotificationController:getNotificationCfg(notification)
    for k,v in pairs(self.notificationConfig) do
        if v.name == notification.stateType and v.event == notification.event then
            return v
        end
    end
end

function DropDownNotificationController:test()
    self:handleNotification({stateType="MAIN_SANCTUARY", event="match", endTime=(GlobalData:call("getTimeStamp") + 6) * 1000})
end

DropDownNotificationController.getInstance()

return DropDownNotificationController