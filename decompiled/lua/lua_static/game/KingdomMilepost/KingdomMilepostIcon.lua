

local KingdomMilepostIcon = class("KingdomMilepostIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))


function KingdomMilepostIcon.create(nodeSize, contentSize)
	local view = KingdomMilepostIcon.new(nodeSize) --get Node
	view.m_controlType = 1
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end

	return false
end

function KingdomMilepostIcon:initView(nodeSize, contentSize)  --view初始化函数
	iconSize = cc.size(90, 90)
	cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/KingdomMile_face.plist')
    self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	-- CCLoadSprite:call("loadDynamicResourceByName", "serverdaytask_face")
	-- local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")	
	-- self:addChild(bgSpr)
	-- bgSpr:setPosition(pos)

	--此处初始化icon视图
    local icon = CCLoadSprite:createSprite("KingdomMileIcon.png")
    CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize.width, true)
	icon:setScale(0.8)
	icon:setPosition(pos)
	self:addChild(icon)
	

	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(iconSize.width * 0.5, iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end

	local timeBg = getSafeSprite("technology_11.png")
    timeBg:setPosition(ccp(iconSize.width * 0.5, 1))
	timeBg:setScaleX(0.8)
	timeBg:setScaleY(1)
    self:addChild(timeBg)

    -- 683922 = 里程碑
	self.labelName = cc.Marquee:createEasy(getLang("683922"), {x=0, y=0, width=iconSize.width, height=25}, 16, 8)
    self.labelName:setPosition(ccp(iconSize.width * 0.5,  -10))
    self.labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(self.labelName, 2)
   -- utils.attachBgToLabel(self.labelName)

	self.endTime = KingdomMilepostController.getInstance().iconEndLeftTime
	if self.entry then
		unscheduleLuaScriptFunc(self.entry)
		self.entry = nil
	end
	self.entry = scheduleLuaScriptFunc(self, self.updateTime)

	-- 这块是用来刷新倒计时和走马灯的，如果需要动画效果，开启这块逻辑
	-- self.leftTime = SevenDayTaskController.getInstance():getLeftTimes()
	-- local function callBack()
	-- 	self:updateKingdomMilepostIconState()
	-- end
	-- DataController.TimeEventController:addTimeListener({
	-- 	key = "updateKingdomMilepostIconState",
	-- 	offTime = 1,
	-- 	beRepeat = 1,
	-- 	_callBack = callBack
	-- })
	return true
end

function KingdomMilepostIcon:updateTime()
	self.endTime = self.endTime - 1
--	dump( self.endTime   )
	if self.endTime <= 0 then 
		if self.entry then
			unscheduleLuaScriptFunc(self.entry)
			self.entry = nil
		end
		KingdomMilepostController.getInstance():tryDestroyIcon()
	end
end

-- 这块是用来刷新倒计时和走马灯的，如果需要动画效果，开启这块逻辑
-- function KingdomMilepostIcon:updateKingdomMilepostIconState()
-- 	--此处更新倒计时
-- 	self.leftTime = self.leftTime - 1
-- 	self.labelName:setString(CC_SECTOA(self.leftTime))

-- 	if self.leftTime <= 0 then
-- 		KingdomMilepostController.getInstance():tryDestroyIcon()
-- 	end
-- end

function KingdomMilepostIcon:touchEvent()
	KingdomMilepostController.getInstance():showView()
end

-- function KingdomMilepostIcon:onCleanup()
-- 	DataController.TimeEventController:removeTimeListener("updateKingdomMilepostIconState")
-- end

-- function KingdomMilepostIcon:onExit()
-- 	DataController.TimeEventController:removeTimeListener("updateKingdomMilepostIconState")
-- end

return KingdomMilepostIcon