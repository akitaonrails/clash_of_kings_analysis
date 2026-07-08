local superClass = require("game.CommonPopup.UiCompoentIcon")
local integrateUpDirectIcon = class("integrateUpDirectIcon",superClass)

function integrateUpDirectIcon.create(iconSize, contentSize)
    local view = integrateUpDirectIcon.new()
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function integrateUpDirectIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self.controller = require("game.WelfareIntegrate.upgradeDirect.integrateUpDirectMgr").getInstance()
	local actObj = ActivityController:call("getActObj", self.controller.actId) 
    if actObj then
       self.endTime = actObj:getProperty("endTime")
	end

	self:setContentSize(iconSize)
	self:refreshUI()
	registerNodeEventHandler(self)
	
    return true
end

function integrateUpDirectIcon:onEnterFrame(dt)
	local nowTime = getWorldTime()
    if self.endTime and nowTime >= self.endTime then
	   self:getScheduler():unscheduleScriptEntry(self.entry)
	   self.controller:tryDestroyIcon()
	else
		self.timelabel:setString(format_time(self.endTime - nowTime))
	end
end

function integrateUpDirectIcon:onEnter()
	self:onEnterFrame(0)
	local function update(dt) self:onEnterFrame(dt) end
	self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function integrateUpDirectIcon:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function integrateUpDirectIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

	local configData = self.controller:getConfigData()
    local iconPath = "icon_updirect_build.png"
	if configData and configData.icon then
		iconPath = string.format("%s.png", configData.icon)
	end

    local icon = CCLoadSprite:createSprite(iconPath)
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	self:addChild(icon)
	CCCommonUtilsForLua:setSpriteMaxSize(icon, 87)
	
	local labelbg = CCLoadSprite:createSprite("frame_02png.png")
    labelbg:setAnchorPoint(cc.p(0.5, 0.5))
    labelbg:setScale(0.5)
    labelbg:setPosition(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.1)
    self:addChild(labelbg)

    --标题
	self.timelabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0, 0))
	self:addChild(self.timelabel)
	self.timelabel:setPosition(ccp(self.m_iconSize.width * 0.5,self.m_iconSize.height * 0.1))
	
    for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end
	if self.controller:canShowIcon() then
		self:setVisible(true)
	else
		self:setVisible(false)
	end
end

function integrateUpDirectIcon:touchEvent()
	self.controller:showPopView()
end

function integrateUpDirectIcon:onSceneChanged(sceneId)
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(false)
	else
		if self.controller:canShowIcon() then
			self:setVisible(true)
		else
			self:setVisible(false)
		end
	end
end

return integrateUpDirectIcon