---全民活动icon
local superClass = require("game.CommonPopup.UiCompoentIcon")
local AllPeopleActIcon = class("AllPeopleActIcon",superClass)

function AllPeopleActIcon.create(iconSize, contentSize)
    local view = AllPeopleActIcon.new()
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function AllPeopleActIcon:ctor()

end

function AllPeopleActIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
	self.controller = require("game.activity.AllPeopleActivity.AllPeopleActCtr").getInstance()
	local actObj = ActivityController:call("getActObj", self.controller.actId) 
    if actObj then
       self.endTime = actObj:getProperty("endTime")
	end
    return true
end

function AllPeopleActIcon:onEnterFrame(dt)
    if self.endTime and getWorldTime() >= self.endTime then
	   self:getScheduler():unscheduleScriptEntry(self.entry)
	   self.controller:tryDestroyIcon()
	end
end

function AllPeopleActIcon:onEnter()
	self:onEnterFrame(0)
	local function update(dt) self:onEnterFrame(dt) end
	self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function AllPeopleActIcon:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
end


function AllPeopleActIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "AllPeopleAct_face")
    local icon = CCLoadSprite:createSprite("allPeopleIcon.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	self:addChild(icon)
	--标题
	local label = cc.Label:createWithSystemFont(getLang("671361"), "Helvetica", 16, cc.size(0,0))
	self:addChild(label)
	label:setPosition(ccp(self.m_iconSize.width * 0.5,self.m_iconSize.height * 0.1))
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end

	self:setVisible(true)
end

function AllPeopleActIcon:touchEvent()
	self.controller:showPopView()
end

function AllPeopleActIcon:onSceneChanged(sceneId)
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(false)
	else
		self:setVisible(true)
	end
end

function AllPeopleActIcon:onCleanup(  )

end

return AllPeopleActIcon