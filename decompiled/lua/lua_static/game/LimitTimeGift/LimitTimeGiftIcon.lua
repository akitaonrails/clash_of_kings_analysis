-- 限时礼包活动 入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local LimitTimeGiftIcon = class("LimitTimeGiftIcon", superClass)
local LimitTimeGiftController = require("game.LimitTimeGift.LimitTimeGiftController").getInstance()

function LimitTimeGiftIcon.create(iconSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "LimitTimeGift_face")
    local view = LimitTimeGiftIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function LimitTimeGiftIcon:initView(iconSize, contentSize)
    self.m_iconSize = iconSize
    self.m_sceneId = SCENE_ID_MAIN
    self:setContentSize(iconSize)
    self:setVisible(false)
    self:refreshUI()
    self:updateEntranceVisible()
    registerNodeEventHandler(self)
    return true
end

function LimitTimeGiftIcon:refreshUI()
    local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
    if bg then
        self:addChild(bg)
        bg:setPosition(cc.p(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    end

    local icon = getSafeSprite("zhujiemian_icon_xianshituisong.png", "ativity_icon_beiyong.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, self.m_iconSize.width, true)
    icon:setScale(0.8)
    self:addChild(icon)

    self:setAnchorPoint(ccp(0.5, 0.5))

    local timeBg = getSafeSprite("technology_11.png")
    timeBg:setPosition(ccp(self.m_iconSize.width * 0.5, 1))
	timeBg:setScaleX(0.8)
	timeBg:setScaleY(1)
    self:addChild(timeBg)
	
	self.m_label = cc.Marquee:createEasy("", {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)
    
	self.m_label:setPosition(ccp(self.m_iconSize.width * 0.5,  -10))
    
	self.m_label:setAnchorPoint(ccp(0.5, 0))
    self:addChild(self.m_label, 2)
end

function LimitTimeGiftIcon:updateEntranceVisible()
    local showByScene = self.m_sceneId ~= SCENE_ID_WORLD
    local bShow = LimitTimeGiftController:check()
    self:setVisible(showByScene and bShow)
    if showByScene and bShow then
        self:startCountDown()
    else
        self:stopCountDown()
    end
end

-- 启动/刷新倒计时：选择剩余时间最短的礼包
function LimitTimeGiftIcon:startCountDown()
    self.m_curGift, self.m_curEndTime = LimitTimeGiftController:getNearestEndGift()
    if not self.m_curGift or not self.m_curEndTime then
        self:stopCountDown()
        self:setVisible(false)
        return
    end
    self:refreshTimeLabel()
    if not self.m_timeScheduler then
        self.m_timeScheduler = self:getScheduler():scheduleScriptFunc(function(dt) self:refreshTimeLabel() end, 1, false)
    end
end

function LimitTimeGiftIcon:stopCountDown()
    if self.m_timeScheduler then
        self:getScheduler():unscheduleScriptEntry(self.m_timeScheduler)
        self.m_timeScheduler = nil
    end
    if self.m_label then
        self.m_label:setString("")
    end
    self.m_curGift = nil
    self.m_curEndTime = nil
end

function LimitTimeGiftIcon:refreshTimeLabel()
    local nowTime = getTimeStamp()
    if not self.m_curEndTime or self.m_curEndTime <= nowTime then
        -- 当前礼包结束，找下一个
        self.m_curGift, self.m_curEndTime = LimitTimeGiftController:getNearestEndGift()
        if not self.m_curGift or not self.m_curEndTime then
            self:stopCountDown()
            self:setVisible(false)
            return
        end
    end
    local leftTime = self.m_curEndTime - nowTime
    if leftTime < 0 then leftTime = 0 end
    if self.m_label then
        self.m_label:setString(format_time(leftTime))
    end
end

function LimitTimeGiftIcon:onSceneChanged(sceneId)
    self.m_sceneId = sceneId
    self:updateEntranceVisible()
end

function LimitTimeGiftIcon:touchEvent()
    LimitTimeGiftController:showPopView()
end

function LimitTimeGiftIcon:refreshRed()
    if not self.redSpr then
        self.redSpr = getSafeSprite("mail_unread_Icon.png")
        self:addChild(self.redSpr)
        self.redSpr:setPosition(ccp(self.m_iconSize.width - 15, self.m_iconSize.height - 20))
        self.redSpr:setScale(0.5)
        self.redSpr:setZOrder(99)
    end
    --self.redSpr:setVisible(LimitTimeGiftController:checkShowIconRed())
end

function LimitTimeGiftIcon:onDataRefresh()
    self:updateEntranceVisible()
end

function LimitTimeGiftIcon:onEnter()
    self:onDataRefresh()
    registerScriptObserver(self, self.onDataRefresh, "GOLDEXCHANGE_REFRESH_COMMAND")
end

function LimitTimeGiftIcon:onExit()
    self:stopCountDown()
    unregisterScriptObserver(self, "GOLDEXCHANGE_REFRESH_COMMAND")
end

return LimitTimeGiftIcon
