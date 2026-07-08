--[[
	desp:新服buff入口
]]
local NewServerBuffIcon = class("NewServerBuffIcon", function()
	return cc.Node:create()
end)

local ClipWidth = 100
local ClipHeight = 80
local Gap = 40 		--循环时间label的首尾间隔
local RollSpeed = 10   --循环速度

function NewServerBuffIcon.create(iconSize, contentSize)
	local view = NewServerBuffIcon.new()
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function NewServerBuffIcon:initView(iconSize, contentSize)

	self:setContentSize(iconSize)
	self:setVisible(false)
	self._isRolling = false       --活动时间是否在滚动

	local animationObj = IFSkeletonAnimation:call("create", "Spine/Imperial/luckyday.json", "Imperial/Imperial_31.atlas");
	if animationObj then
		self:addChild(animationObj)
		animationObj:setAnchorPoint(cc.p(0.5, 0.5))
		animationObj:setScale(0.9)
		local curLanguage = LocalController:call("getLanguageFileName")
     	if curLanguage == "ja" then
	        animationObj:setAnimation(0, "luckyday_japan", true)
	    else
	    	animationObj:setAnimation(0, "luckyday_english", true)
	    end
        animationObj:setPosition(cc.p(iconSize.width*0.5, iconSize.height*0.5))
	end

    -- local clipNode = CCClipNode:call("create", ClipWidth, ClipHeight)
    -- clipNode:setAnchorPoint(cc.p(0.5, 0.5))
    -- clipNode = tolua.cast(clipNode, "cc.Node")
    -- clipNode:setPosition(cc.p(iconSize.width*0.5, 0))
    -- self:addChild(clipNode)
    -- self._timeNode = clipNode
    local node = cc.Node:create()
    node:setContentSize(ClipWidth, ClipHeight)
    node:setAnchorPoint(cc.p(0.5, 0.5))
    node:setPosition(cc.p(iconSize.width*0.5, 0))
    self:addChild(node)
    self._timeNode = node

	local label = cc.Label:createWithSystemFont("aldsfalkdjl", "Helvetica", 16, cc.size(0,0))
	label:setPosition(ClipWidth / 2, ClipHeight / 2)
	node:addChild(label)
	self._timeLabel = label

	--滚动时需要两个label
	self._timeLabel2 = cc.Label:createWithSystemFont("aldsfalkdjl", "Helvetica", 16, cc.size(0,0))
	self._timeLabel2:setPosition(ClipWidth / 2, ClipHeight / 2)
	self._timeLabel2:setVisible(false)
	node:addChild(self._timeLabel2)

	self._controller = require("game.activity.NewServerBuff.NewServerBuffController").getInstance()
	if self._controller:isInit() then
		self:refreshData()
	else
		self._controller:reqData()
		local event = self._controller:getDataBackEvent()
		event:add(self.refreshData, self)
	end
	
	return true
end

function NewServerBuffIcon:refreshData()
	self._finishTime = self._controller._finishTime
	local startTime = self._controller._startTime
	local worldTime = getTimeStamp()
	if self._finishTime and (self._finishTime / 1000 - worldTime > 0) then  		--生效中
		-- if startTime and (startTime / 1000 < worldTime) then
			if self._timeScheduler then
				self:getScheduler():unscheduleScriptEntry(self._timeScheduler)
			end
			self._timeScheduler = self:getScheduler():scheduleScriptFunc(
				function(dt) 
					if self.updateTime then
						self:updateTime(dt) 
					end
				end, 
				1, false)

			--滚动时间
			self._timeLabel:setString(CC_SECTOA(self._finishTime / 1000 - worldTime))
			local labelWidth = self._timeLabel:getContentSize().width
			if labelWidth > ClipWidth then
				self:rollTimeStart()
			end
			self:setVisible(true)
		-- end
	elseif -1 == self._finishTime then    	--  -1表示永久有效
		self:setVisible(true)
		self._timeNode:setVisible(false)
	else 									--已失效
		self:setVisible(false)
	end
end

function NewServerBuffIcon:updateTime(dt)
	local worldTime = GlobalData:call("getTimeStamp")
	local leftTime = self._finishTime / 1000 - worldTime
	if leftTime <= 0 then
		if self._timeScheduler then
			self:getScheduler():unscheduleScriptEntry(self._timeScheduler)
			self._timeScheduler = nil
			self:setVisible(false)
		end
	else
		self._timeLabel:setString(CC_SECTOA(leftTime))
		self._timeLabel2:setString(CC_SECTOA(leftTime))
		if self._isRolling then
			if self._timeLabel:getContentSize().width <= ClipWidth then
				self:rollTimeStop()
			end
		end

		if leftTime < 24 * 60 * 60 then 		--最后24小时倒计时变红
			self._timeLabel:setColor(cc.c3b(255, 0, 0))
			self._timeLabel2:setColor(cc.c3b(255, 0, 0))
		end
	end
end

function NewServerBuffIcon:rollTimeStart()
	self._isRolling = true
	self._timeLabel2:setVisible(true)
	self._timeLabel:stopAllActions()
	self._timeLabel2:stopAllActions()

	labelWidth = self._timeLabel:getContentSize().width
	self._timeLabel:setAnchorPoint(cc.p(0, 0.5))
	self._timeLabel2:setAnchorPoint(cc.p(0, 0.5))
	self._timeLabel:setPosition(0, ClipHeight / 2)
	self._timeLabel2:setPosition(labelWidth + Gap, ClipHeight / 2)

	local move1 = cc.MoveTo:create(labelWidth / RollSpeed, cc.p(-labelWidth, ClipHeight / 2))
	local callFunc1 = cc.CallFunc:create(function()
		self._timeLabel:setPosition(cc.p(2 * Gap + labelWidth, ClipHeight / 2))
	end)
	local move2 = cc.MoveTo:create((2 * Gap + labelWidth) / RollSpeed, cc.p(0, ClipHeight / 2))
	local sequence = cc.Sequence:create(move1, callFunc1, move2)
	self._timeLabel:runAction(cc.RepeatForever:create(sequence))

	local move1 = cc.MoveTo:create((2 * labelWidth + Gap) / RollSpeed, cc.p(-labelWidth, ClipHeight / 2))
	local callFunc1 = cc.CallFunc:create(function()
		self._timeLabel2:setPosition(cc.p(2 * Gap + labelWidth, ClipHeight / 2))
	end)
	local move2 = cc.MoveTo:create(Gap / RollSpeed, cc.p(labelWidth + Gap, ClipHeight / 2))
	local sequence = cc.Sequence:create(move1, callFunc1, move2)
	self._timeLabel2:runAction(cc.RepeatForever:create(sequence))
end

function NewServerBuffIcon:rollTimeStop()
	self._isRolling = false
	self._timeLabel2:setVisible(false)
	self._timeLabel:stopAllActions()
	self._timeLabel2:stopAllActions()
end

function NewServerBuffIcon:onSceneChanged(sceneId)
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(false)
	else
		self:refreshData()
	end
end

function NewServerBuffIcon:touchEvent()
	local view = Drequire("game.activity.NewServerBuff.NewServerBuffView"):create()
	PopupViewController:addPopupInView(view)
end

function NewServerBuffIcon:onExit()
	if self._timeScheduler then
		self:getScheduler():unscheduleScriptEntry(self._timeScheduler)
		self._timeScheduler = nil
	end

	local event = self._controller:getDataBackEvent()
	event:remove(self.refreshData, self)
end

return NewServerBuffIcon
