-- 首充礼包新57759
local superClass = require("game.CommonPopup.UiCompoentIcon")
local FirstRechargeIcon = class("FirstRechargeIcon",superClass)

function FirstRechargeIcon.create(iconSize, contentSize)
    local view = FirstRechargeIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function FirstRechargeIcon:initView(iconSize, contentSize)
	self.ctrl = require("game.WelfareIntegrate.firstRecharge.FirstRechargeCtl").getInstance()

	self.m_iconSize = CCSize(85,85)
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)

	return true
end

function FirstRechargeIcon:refreshUI()
    CCLoadSprite:call("loadDynamicResourceByName", "FirstRecharge_face")

	-- local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	-- bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    -- self:addChild(bg)
	local icon = getSafeSprite("icon_firstRecharge2.png", "ativity_icon_beiyong.png")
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
	
    local nameStr = self.ctrl:getObjName()
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=100, height=25}, 16, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
	self.labelName = labelName
    self:addChild(labelName, 2)
    --utils.attachBgToLabel(labelName)
    local sceneId = SceneController:call("getCurrentSceneId")
	self:onSceneChanged(sceneId)
	self:updateRedTip()
end

function FirstRechargeIcon:onSceneChanged(sceneId)
	local state = self.ctrl:checkOpen()
	local now = LuaController:call("getWorldTime")
    local m_showEndTime = self.ctrl.m_showEndTime/1000 or 0
    local showEndTime = GlobalData:call("changeTime", m_showEndTime)
	if now >= showEndTime then
		state = false
	end
	local state = sceneId == SCENE_ID_MAIN and state
	self:setVisible(state)
end

function FirstRechargeIcon:touchEvent()
	self.ctrl:showPopView()
end

function FirstRechargeIcon:updateRedTip()
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
    self.redSpr:setVisible(self.ctrl:getIconRedVisible())
end

function FirstRechargeIcon:updateTime()
	if not self.ctrl.m_showEndTime then return end
	local m_showEndTime = self.ctrl.m_showEndTime/1000 or 0
    local showEndTime = GlobalData:call("changeTime", m_showEndTime)
	local now = LuaController:call("getWorldTime")
	if now < showEndTime then
		local leftTime = showEndTime - now
		-- self.labelName:setString(format_time(leftTime))
	else
        self:closeSchedule()
	    self.ctrl:tryDestroyIcon()
	end
end

function FirstRechargeIcon:refreshView()
    self:updateTime()
end

function FirstRechargeIcon:closeSchedule()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function FirstRechargeIcon:closeIcon()
	self.ctrl:tryDestroyIcon()
end

function FirstRechargeIcon:onEnter()
	self.ctrl:reqData()
	self:updateTime()
	self.entry = scheduleLuaScriptFunc(self, self.updateTime)
	local function updateRedTipCnt(ref)
		local sceneId = SceneController:call("getCurrentSceneId")
		self:onSceneChanged(sceneId)
		self:updateRedTip()
	end
	local handler = self:registerHandler(updateRedTipCnt)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FIRSTRECHARGE_REDPT")
	registerScriptObserver(self, self.refreshView, 'MSG_FIRSTRECHARGE_DATA')
	registerScriptObserver(self, self.closeIcon, "FirstRechargeIcon:closeIcon")
end

function FirstRechargeIcon:onExit()
	self:closeSchedule()
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "MSG_FIRSTRECHARGE_REDPT")
	unregisterScriptObserver(self, "MSG_FIRSTRECHARGE_DATA")
	unregisterScriptObserver(self, "FirstRechargeIcon:closeIcon")
end

return FirstRechargeIcon