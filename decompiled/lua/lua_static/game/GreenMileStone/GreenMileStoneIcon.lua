--里程碑活动 入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local GreenMileStoneIcon = class("GreenMileStoneIcon", superClass)
local GreenMileStoneController = require("game.GreenMileStone.GreenMileStoneController").getInstance()

function GreenMileStoneIcon.create(iconSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "GreenMileStone_face")
    local view = GreenMileStoneIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function GreenMileStoneIcon:initView(iconSize, contentSize)
    self.m_iconSize = iconSize
    self.m_sceneId = SCENE_ID_MAIN
    self:setContentSize(iconSize)
    self:setVisible(false)
    self:refreshUI()
    self:updateEntranceVisible()
    registerNodeEventHandler(self)
    return true
end

function GreenMileStoneIcon:refreshUI()
    local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
	if bg then 
		self:addChild(bg)
		bg:setPosition(cc.p(self.m_iconSize.width*0.5, self.m_iconSize.height*0.5))
    end

    local icon = getSafeSprite("icon_rukou_lichengbei.png", "ativity_icon_beiyong.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, self.m_iconSize.width, true)
    icon:setScale(0.8)
    self:addChild(icon)

    self:setAnchorPoint(ccp(0.5, 0.5))

    -- local timeBg = getSafeSprite("technology_11.png")
    -- timeBg:setPosition(ccp(self.m_iconSize.width * 0.5, 2))
    -- timeBg:setScaleX(0.7)
    -- timeBg:setScaleY(0.9)
    -- self:addChild(timeBg)

    -- local nameStr = getLang("53152830")
    -- local labelName = cc.Marquee:createEasy(nameStr, { x = 0, y = 0, width = self.m_iconSize.width, height = 25 }, 16, 8)
    -- labelName:setPosition(ccp(self.m_iconSize.width * 0.5, -10))
    -- labelName:setAnchorPoint(ccp(0.5, 0))
    -- self:addChild(labelName, 2)
end

function GreenMileStoneIcon:updateEntranceVisible()
    local showByScene = self.m_sceneId ~= SCENE_ID_WORLD
    local bShow = GreenMileStoneController:check()
    self:setVisible(showByScene and bShow)
end

function GreenMileStoneIcon:onSceneChanged(sceneId)
    self.m_sceneId = sceneId
    self:updateEntranceVisible()
end

function GreenMileStoneIcon:touchEvent()
    GreenMileStoneController:showPopView()
end

function GreenMileStoneIcon:refreshRed()
    if not self.redSpr then
        self.redSpr = getSafeSprite("mail_unread_Icon.png")
        self:addChild(self.redSpr)
        self.redSpr:setPosition(ccp(self.m_iconSize.width - 15, self.m_iconSize.height - 20))
        self.redSpr:setScale(0.5)
        self.redSpr:setZOrder(99)
    end
    self.redSpr:setVisible(GreenMileStoneController:checkShowIconRed())
end

function GreenMileStoneIcon:onDataRefresh()
    self:refreshRed()
    self:updateEntranceVisible()
end

function GreenMileStoneIcon:onEnter()
    GreenMileStoneController:requestData()
    self:onDataRefresh()
    registerScriptObserver(self, self.onDataRefresh, "GreenMileStoneView_refreshView")
end

function GreenMileStoneIcon:onExit()
    unregisterScriptObserver(self, "GreenMileStoneView_refreshView")
end

return GreenMileStoneIcon
