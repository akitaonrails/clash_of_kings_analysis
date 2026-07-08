-- 臻选心意礼57767
local superClass = require("game.CommonPopup.UiCompoentIcon")
local SelectedGiftIcon = class("SelectedGiftIcon",superClass)

function SelectedGiftIcon.create(iconSize, contentSize)
    local view = SelectedGiftIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function SelectedGiftIcon:initView(iconSize, contentSize)
	self.ctrl = require("game.WelfareIntegrate.SelectedGift.SelectedGiftController").getInstance()
	self.activityId = self.ctrl:getActId()
	self.actObj = ActivityController:call("getActObj", tostring(self.activityId))
	self.m_showEndTime = 0
	if self.actObj then
		self.m_showEndTime = tonumber(self.actObj:getProperty("endTime"))
	end
	self.m_iconSize = CCSize(85,85)
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)

	return true
end

function SelectedGiftIcon:refreshUI()
    CCLoadSprite:call("loadDynamicResourceByName", "SelectedGift_face")
	local icon = getSafeSprite("selectedGift_rukou.png", "ativity_icon_beiyong.png")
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

function SelectedGiftIcon:onSceneChanged(sceneId)
	local state = self.ctrl:checkOpen()
	local now = LuaController:call("getWorldTime")
    local showEndTime = self.m_showEndTime or 0
    -- local showEndTime = GlobalData:call("changeTime", m_showEndTime)
	if now >= showEndTime then
		state = false
	end
	local state = sceneId == SCENE_ID_MAIN and state
	self:setVisible(state)
end

function SelectedGiftIcon:touchEvent()
	self.ctrl:showPopView()
end

function SelectedGiftIcon:updateRedTip()
	if not self.redSpr then
		self.redSpr =  getSafeSprite("mail_unread_Icon.png")
		self:addChild(self.redSpr)
		self.redSpr:setPosition(ccp(self.m_iconSize.width-15,self.m_iconSize.height-20))
		self.redSpr:setScale(0.5)
		self.redSpr:setZOrder(99)
	end
    self.redSpr:setVisible(self.ctrl:getIconRedVisible())
end

function SelectedGiftIcon:updateTime()
	if self.m_showEndTime <= 0 then return end
	local showEndTime = self.m_showEndTime or 0
    -- local showEndTime = GlobalData:call("changeTime", m_showEndTime)
	local now = LuaController:call("getWorldTime")
	if now < showEndTime then
		local leftTime = showEndTime - now
		self.labelName:setString(format_time(leftTime))
	else
        self:closeSchedule()
	    self.ctrl:tryDestroyIcon()
	end
end

function SelectedGiftIcon:refreshView()
    self:updateTime()
end

function SelectedGiftIcon:closeSchedule()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function SelectedGiftIcon:closeIcon()
	self.ctrl:tryDestroyIcon()
end

function SelectedGiftIcon:onEnter()
	self.ctrl:reqData()
	self:updateTime()
	self.entry = scheduleLuaScriptFunc(self, self.updateTime)
	local function updateRedTipCnt(ref)
		local sceneId = SceneController:call("getCurrentSceneId")
		self:onSceneChanged(sceneId)
		self:updateRedTip()
	end
	local handler = self:registerHandler(updateRedTipCnt)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_SELECTGIFT_REDPT")
	-- registerScriptObserver(self, self.refreshView, 'MSG_SELECTGIFT_DATABACK')
	registerScriptObserver(self, self.closeIcon, "SelectedGiftIcon:closeIcon")
end

function SelectedGiftIcon:onExit()
	self:closeSchedule()
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "MSG_SELECTGIFT_REDPT")
	-- unregisterScriptObserver(self, "MSG_SELECTGIFT_DATABACK")
	unregisterScriptObserver(self, "SelectedGiftIcon:closeIcon")
end

return SelectedGiftIcon