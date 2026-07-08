
local SevenDayTaskIcon = class("SevenDayTaskIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function SevenDayTaskIcon.create(nodeSize, contentSize)
	local view = SevenDayTaskIcon.new(nodeSize) --get Node
	view.m_controlType = 1
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end

	return false
end

function SevenDayTaskIcon:initView(nodeSize, contentSize)  --view初始化函数
	iconSize = cc.size(100, 100)

    self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	-- CCLoadSprite:call("loadDynamicResourceByName", "serverdaytask_face")
	cc.SpriteFrameCache:getInstance():addSpriteFrames("Dungeon_face/serverdaytask_face.plist")
	local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")	
	self:addChild(bgSpr)
	bgSpr:setPosition(pos)

	--此处初始化icon视图
    local icon = CCLoadSprite:createSprite("icon.png")
    CCCommonUtilsForLua:setSpriteMaxSize(icon, iconSize.width, true)
	icon:setPosition(pos)
	self:addChild(icon)

	local k6str = CCCommonUtilsForLua:getPropByIdGroup("data_config","sevenDayTask","k6")
	-- x;y;scale
	if not string.isNilOrEmpty(k6str) then
		local k6data =  string.split(k6str,";")
		icon:setPositionX(tonumber(k6data[1]))
		icon:setPositionY(tonumber(k6data[2]))
		icon:setScale(tonumber(k6data[3]))
	end
	
	--文本
	self.leftTime = SevenDayTaskController.getInstance():getLeftTimes()
	self.labelName = cc.Marquee:createEasy(CC_SECTOA(self.leftTime), {x=0, y=0, width=iconSize.width, height=25}, 16, 8)
    self.labelName:setPosition(ccp(iconSize.width * 0.5,  -10))
    self.labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(self.labelName, 2)
    utils.attachBgToLabel(self.labelName)

	-- local function callBack()
	-- 	self:updateSevenDayTaskIconState()
	-- end
	-- DataController.TimeEventController:addTimeListener({
	-- 	key = "updateSevenDayTaskIconState",
	-- 	offTime = 1,
	-- 	beRepeat = 1,
	-- 	_callBack = callBack
	-- })

	self.entry = scheduleLuaScriptFunc(self, self.updateSevenDayTaskIconState)

	-- 检查红点
	if not self.m_sprPoint then
		CCLoadSprite:call("doResourceByCommonIndex", 2, true)
		self.m_sprPoint = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
		self.m_sprPoint:setPosition(cc.p(72, 72))
		self:addChild(self.m_sprPoint)
	end
	self.m_sprPoint:setVisible(false)

	return true
end

function SevenDayTaskIcon:updateSevenDayTaskIconState()
	--此处更新倒计时
	self.leftTime = self.leftTime - 1
	self.labelName:setString(CC_SECTOA(self.leftTime))

	if self.leftTime <= 0 then
		SevenDayTaskController.getInstance():tryDestroyIcon()
	end

	local has = SevenDayTaskController.getInstance():hasReward()
	self.m_sprPoint:setVisible(has)
end

function SevenDayTaskIcon:touchEvent()
	SevenDayTaskController.getInstance():showView()
end

function SevenDayTaskIcon:onCleanup()
	-- DataController.TimeEventController:removeTimeListener("updateSevenDayTaskIconState")
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function SevenDayTaskIcon:onExit()
	-- DataController.TimeEventController:removeTimeListener("updateSevenDayTaskIconState")
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

return SevenDayTaskIcon