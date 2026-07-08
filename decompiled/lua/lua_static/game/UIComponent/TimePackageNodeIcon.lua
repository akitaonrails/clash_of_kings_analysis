local TimePackageNodeIcon = class("TimePackageNodeIcon", function()
	return cc.Node:create()
end)

local DailyActivityManager = require("game.dailyActivity.DailyActivityManager")

function TimePackageNodeIcon.create(iconSize, contentSize)
	local view = TimePackageNodeIcon.new()
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function TimePackageNodeIcon:initView(iconSize, contentSize)
	self:setContentSize(iconSize)
	self:updateUI()
	return true
end

function TimePackageNodeIcon:onEnter()
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, GOLDEXCHANGE_LIST_CHANGE)
end

function TimePackageNodeIcon:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, GOLDEXCHANGE_LIST_CHANGE)
end

function TimePackageNodeIcon:updateUI()
	self:removeAllChildren()
	self:setVisible(false)
	self.isActive = false

	if CCCommonUtilsForLua:isFunOpenByKey("new_soldier") then
		return
	end

	local box = ActivityBox:call("create", 100)
	if box then
		self.isActive = true
		local iconSize = self:getContentSize()

		box:setScale(0.8)
		box:setPosition(cc.p(iconSize.width*0.5, iconSize.height*0.5))
		self:addChild(box)

		if CCCommonUtilsForLua:isFunOpenByKey("event_conform_open") then
			self.tip = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
			self.tip:setTag(666)
			self.tip:setScale(0.7)
			self.tip:setVisible(false)
			self.tip:setPosition(iconSize.width * 0.75, iconSize.height * 0.815)
			self:addChild(self.tip)
		end
	end

	local sceneId = SceneController:call("getCurrentSceneId")
	self:onSceneChanged(sceneId)
end

function TimePackageNodeIcon:touchEvent()
	if CCCommonUtilsForLua:isFunOpenByKey("event_conform_open") then
		local view = Drequire("game.dailyActivity.DailyActivityView"):create()
		PopupViewController:addPopupInView(view)
	else
		local view = Drequire("game.LiBao.TimeRewardView"):create()
		PopupViewController:addPopupView(view)
	end
end

function TimePackageNodeIcon:onSceneChanged(sceneId)
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(false)
	else
		self:setVisible(self.isActive)
	end
end

function TimePackageNodeIcon:updateEvent()
	if self.tip then
		if DailyActivityManager.showTip() then
			self.tip:setVisible(true)
		else
			self.tip:setVisible(false)
		end
	end
end

return TimePackageNodeIcon