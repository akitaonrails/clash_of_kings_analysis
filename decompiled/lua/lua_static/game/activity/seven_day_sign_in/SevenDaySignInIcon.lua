--七日签到活动 入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local SevenDaySignInIcon = class("SevenDaySignInIcon", superClass)
local SevenDaySignInCtl = require("game.activity.seven_day_sign_in.SevenDaySignInCtl").getInstance()

function SevenDaySignInIcon.create(iconSize, contentSize)
    local view = SevenDaySignInIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function SevenDaySignInIcon:initView(iconSize, contentSize)
    self.m_iconSize = CCSize(94, 94)
    self.m_sceneId = SCENE_ID_MAIN
    self:setContentSize(iconSize)
    self:setVisible(false)
    self:refreshUI()
    self:updateEntranceVisible()
    registerNodeEventHandler(self)
    return true
end

function SevenDaySignInIcon:refreshUI()
    local icon = getSafeSprite("SevenDay_icon_zhujiemian.png", "ativity_icon_beiyong.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, self.m_iconSize.width, true)
    icon:setScale(0.8)
    self:addChild(icon)

    local timeBg = getSafeSprite("technology_11.png")
    timeBg:setPosition(ccp(self.m_iconSize.width * 0.5, 2))
    timeBg:setScaleX(0.7)
    timeBg:setScaleY(0.9)
    self:addChild(timeBg)

    local nameStr = SevenDaySignInCtl:getActName()
    local labelName = cc.Marquee:createEasy(nameStr, { x = 0, y = 0, width = self.m_iconSize.width, height = 25 }, 16, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5, -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
end

function SevenDaySignInIcon:updateEntranceVisible()
    local showByActivity = SevenDaySignInCtl:shouldShowEntranceIcon()
    local showByScene = self.m_sceneId ~= SCENE_ID_WORLD
    self:setVisible(showByActivity and showByScene)
end

function SevenDaySignInIcon:onSceneChanged(sceneId)
    self.m_sceneId = sceneId
    self:updateEntranceVisible()
end

function SevenDaySignInIcon:touchEvent()
    SevenDaySignInCtl:showPopView()
end

function SevenDaySignInIcon:refreshRed()
    if not self.redSpr then
        self.redSpr = getSafeSprite("mail_unread_Icon.png")
        self:addChild(self.redSpr)
        self.redSpr:setPosition(ccp(self.m_iconSize.width - 15, self.m_iconSize.height - 20))
        self.redSpr:setScale(0.5)
        self.redSpr:setZOrder(99)
    end
    self.redSpr:setVisible(SevenDaySignInCtl:getIconRedVisible())
end

function SevenDaySignInIcon:onDataRefresh()
    self:refreshRed()
    self:updateEntranceVisible()
end

function SevenDaySignInIcon:onEnter()
    SevenDaySignInCtl:reqUIData()
    self:onDataRefresh()
    gNotifierCenter:listen("msg_SevenDaySignIn_refresh", self.onDataRefresh, self)
end

function SevenDaySignInIcon:onExit()
    gNotifierCenter:ignore("msg_SevenDaySignIn_refresh", self.onDataRefresh, self)
end

return SevenDaySignInIcon
