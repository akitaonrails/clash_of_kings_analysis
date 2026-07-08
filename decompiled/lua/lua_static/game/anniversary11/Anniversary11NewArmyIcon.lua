-- 十一周年新兵种入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local Anniversary11NewArmyIcon = class("Anniversary11NewArmyIcon",superClass)
local Anniversary11NewArmyCtl = require("game.anniversary11.Anniversary11NewArmyCtl").getInstance()

function Anniversary11NewArmyIcon.create(iconSize, contentSize)
    local view = Anniversary11NewArmyIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function Anniversary11NewArmyIcon:initView(iconSize, contentSize)
	self.m_iconSize = CCSize(85,85)
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)

	self:onSceneChanged(SCENE_ID_MAIN)
	return true
end


function Anniversary11NewArmyIcon:refreshUI()
	
    -- local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	-- bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    -- self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
	local icon = getSafeSprite("anni11NA_icon_57725.png", "ativity_icon_beiyong.png")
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

    local nameStr = Anniversary11NewArmyCtl:getActName()
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -12))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
   -- utils.attachBgToLabel(labelName)
	
	local sceneId = SceneController:call("getCurrentSceneId")
	self:setVisible(sceneId == SCENE_ID_MAIN)

	self:updateRedTip()
end

function Anniversary11NewArmyIcon:onSceneChanged(sceneId)
	local bNeed = true
	local needLv = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", Anniversary11NewArmyCtl:getActId(), "needLv")
    if not string.isNilOrEmpty(needLv) then
        local mainCityLv = FunBuildController:call("getMainCityLv")
        if tonumber(needLv) > mainCityLv then
            bNeed = false
        end
    end
	self:setVisible(sceneId == SCENE_ID_MAIN and bNeed)

	--龙火启礼活动更新红带你
	if self:isVisible() then
		local dragonFireCtrl = require("game.anniversary11.DragonFire.DragonFireController").getInstance()
		if dragonFireCtrl:checkOpen() then
			dragonFireCtrl:requestAllData(true)
		end
	end
end

function Anniversary11NewArmyIcon:touchEvent()
	Anniversary11NewArmyCtl:showPopView()
end

function Anniversary11NewArmyIcon:updateRedTip()
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
    self.redSpr:setVisible(Anniversary11NewArmyCtl:getIconRedVisible())
end

function Anniversary11NewArmyIcon:onEnter()
	local function updateRedTipCnt(ref)
		self:updateRedTip()
	end
	local handler = self:registerHandler(updateRedTipCnt)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
end

function Anniversary11NewArmyIcon:onExit()
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
end

return Anniversary11NewArmyIcon
