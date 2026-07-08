local LuckyDayNodeIcon = class("LuckyDayNodeIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function LuckyDayNodeIcon.create(nodeSize, contentSize)
	local view = LuckyDayNodeIcon.new(nodeSize) --get Node
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end

	return false
end

function LuckyDayNodeIcon:initView(nodeSize, contentSize)  --view初始化函数
	self:setContentSize(nodeSize)  
	self:setVisible(false)  --设置刷新页面为false

	local box = ActivityBox:call("create", 200)
	if box then
		self:addChild(box)
		box:setPosition(cc.p(nodeSize.width*0.5, nodeSize.height*0.5))
		box:setTag(999)
		box:setScale(0.9)
	end
	self.m_sceneId = SceneController:call("getCurrentSceneId")
	--addTestLayerColor(self)
	self:updateLuckyDayState()
	local leftTimes = CLuckdayController:call("getInstance"):call("getRemainTimes")
	local function callBack()
		self:updateLuckyDayState()
	end
	DataController.TimeEventController:addTimeListener({
		key = "updateLuckyDayState",
		offTime = leftTimes,
		_callBack = callBack
	})
	return true
end

function LuckyDayNodeIcon:resetLuckyDayNode()
end

-- function LuckyDayNodeIcon:updateEvent()
-- 	-- self:updateLuckyDayState()
-- end

function LuckyDayNodeIcon:touchEvent()
	CActivityPopupUIManager:call("getInstance"):call("luckDayTipCallBack")
	LogController:sendUserBehaviorEvent("cityLeft", 1, "luckyDay")
end

function LuckyDayNodeIcon:updateLuckyDayState(dt)
	self:setVisible(false)
	if self.m_sceneId ~= SCENE_ID_WORLD then
		local leftTimes = CLuckdayController:call("getInstance"):call("getRemainTimes")
		if leftTimes > 0 then
			self:setVisible(true)
		end
	end
end

function LuckyDayNodeIcon:onSceneChanged(sceneId)
	self.m_sceneId = sceneId
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(false)
	else
		local leftTimes = CLuckdayController:call("getInstance"):call("getRemainTimes")
		self:setVisible(leftTimes > 0)
	end
end

function LuckyDayNodeIcon:onEnter()
end

function LuckyDayNodeIcon:onExit()
	DataController.TimeEventController:removeTimeListener("updateLuckyDayState")
end

return LuckyDayNodeIcon