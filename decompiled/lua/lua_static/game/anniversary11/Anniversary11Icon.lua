-- 十一周年入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local Anniversary11Icon = class("Anniversary11Icon",superClass)
local Anniversary11Ctl = require("game.anniversary11.Anniversary11Ctl").getInstance()

function Anniversary11Icon.create(iconSize, contentSize)
    local view = Anniversary11Icon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function Anniversary11Icon:initView(iconSize, contentSize)
	self.m_iconSize = CCSize(85,85)
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)

	self:onSceneChanged(SCENE_ID_MAIN)
	return true
end


function Anniversary11Icon:refreshUI()
    -- local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	-- bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    -- self:addChild(bg)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11_face")
	local icon = getSafeSprite("anni11_icon_57726.png", "ativity_icon_beiyong.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, self.m_iconSize.width, true)
    self:addChild(icon)
	
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end

	local timeBg = getSafeSprite("technology_11.png")
    timeBg:setPosition(ccp(self.m_iconSize.width * 0.5, 1))
	timeBg:setScaleX(0.8)
	timeBg:setScaleY(1)
    self:addChild(timeBg)
	
    local nameStr = Anniversary11Ctl:getActName()
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    --utils.attachBgToLabel(labelName)
    local sceneId = SceneController:call("getCurrentSceneId")
	self:setVisible(sceneId == SCENE_ID_MAIN)

	self:updateRedTip()
end

function Anniversary11Icon:onSceneChanged(sceneId)
	local bNeed = true
	local needLv = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", Anniversary11Ctl:getActId(), "needLv")
    if not string.isNilOrEmpty(needLv) then
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if tonumber(needLv) > mainCityLv then
            bNeed = false
        end
    end

	self:setVisible(sceneId == SCENE_ID_MAIN and bNeed)
end

function Anniversary11Icon:touchEvent()
	Anniversary11Ctl:showPopView()
end

function Anniversary11Icon:updateRedTip()
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
    self.redSpr:setVisible(Anniversary11Ctl:getIconRedVisible())
end

function Anniversary11Icon:onEnter()
	local function updateRedTipCnt(ref)
		self:updateRedTip()
	end
	local handler = self:registerHandler(updateRedTipCnt)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
end

function Anniversary11Icon:onExit()
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
end

return Anniversary11Icon