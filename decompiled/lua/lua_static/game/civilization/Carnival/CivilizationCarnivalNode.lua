--文明建筑上文明庆典按钮
local CivilizationCarnivalNode = class("CivilizationCarnivalNode", cc.Node)

function CivilizationCarnivalNode:create(param)
    local node = CivilizationCarnivalNode.new()
    node:initView(param)  
end

function CivilizationCarnivalNode:initView(param)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_parentNode = param:objectForKey("parentNode")
    self.ccCtrl = require("game.civilization.Carnival.CivilizationCarnivalController").getInstance()
    -- self.ccCtrl:requestCelebrationInfoData()
    if self.ccCtrl.ccActStatus ~= self.ccCtrl.ccActStatusEnum.close then
        self.m_parentNode:removeAllChildren()
    end
    self.m_parentNode:addChild(self)
end

function CivilizationCarnivalNode:refreshNode(params)
    local ymd = CCCommonUtilsForLua:call("timeStampToYMD", getWorldTime())
    local clickDayCache = CCUserDefault:sharedUserDefault():getStringForKey("CarnivalClickToday")
    local clickTimeCache = CCUserDefault:sharedUserDefault():getStringForKey("CarnivalClickTodayTime")

    local timeNum = tonumber(clickTimeCache) or 0
    if self.ccCtrl.ccActStatus == self.ccCtrl.ccActStatusEnum.close
    or (clickDayCache == ymd and timeNum >= 10) then
        return 
    end
    self:showInfo()
end

function CivilizationCarnivalNode:showInfo()

    self:removeAllChildren()
    CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
    local spr = CCLoadSprite:call("createSprite", "CC_txt_bg.png")
    spr:setPosition(ccp(0, 0))
    self:addChild(spr)
    spr:setScale(0.8)
    
    local nameLabel = cc.Label:createWithSystemFont(getLang("623052"), "Helvetica", 20, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(184, 172, 132))
    nameLabel:setPosition(ccp(0, -30))
    self:addChild(nameLabel)

    local nodeP = self
    local btn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "blankFrame.png"))
    btn:setPreferredSize(spr:getContentSize())
    btn:addHandleOfControlEvent(function ( pSender )
        pSender:setTouchEnabled(false)
        pSender:runAction(utils.getDelayAction(0.5,function (  )
            pSender:setTouchEnabled(true)
        end))
        CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgCivilizationCelebrationInfo")
        nodeP:setVisible(false)
        local ymd = CCCommonUtilsForLua:call("timeStampToYMD", getWorldTime())
        local clickDayCache = CCUserDefault:sharedUserDefault():getStringForKey("CarnivalClickToday")
        if ymd ~= clickDayCache then -- 当天首次点击
            CCUserDefault:sharedUserDefault():setStringForKey("CarnivalClickTodayTime", "1")
        else
            local clickTimeCache = CCUserDefault:sharedUserDefault():getStringForKey("CarnivalClickTodayTime")
            if clickTimeCache == "" then
                CCUserDefault:sharedUserDefault():setStringForKey("CarnivalClickTodayTime", "1")
            else
                local times = tonumber(clickTimeCache) + 1
                CCUserDefault:sharedUserDefault():setStringForKey("CarnivalClickTodayTime", tostring(times))
            end
        end
        CCUserDefault:sharedUserDefault():setStringForKey("CarnivalClickToday", ymd)
        CCUserDefault:sharedUserDefault():flush()

        local view = Drequire("game.civilization.Carnival.CivilizationCarnivalView"):create()
        PopupViewController:addPopupInView(view)
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    self:addChild(btn)
    self:setPositionY(20)
end

function CivilizationCarnivalNode:onEnter()
    local function callback(params)
		self:refreshNode(params)
	end
	local handler = self:registerHandler(callback)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MsgCivilizationCelebrationInfo")
    
end

function CivilizationCarnivalNode:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgCivilizationCelebrationInfo")
end

return CivilizationCarnivalNode