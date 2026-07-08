local CivilizedBusinessGroupNpc = class("CivilizedBusinessGroupNpc",
	function()
		return cc.Layer:create()
	end
)
CivilizedBusinessGroupNpc.__index = CivilizedBusinessGroupNpc

local cbgCtl = require("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupController").getInstance()

function CivilizedBusinessGroupNpc.create()
	local view = CivilizedBusinessGroupNpc.new()
	if view:initView()then
		return view
	end
	return nil
end

function CivilizedBusinessGroupNpc:initView()
	self.touchnodeAngel = cc.Node:create()
    self.touchnodeAngel:setAnchorPoint(0.5, 0.5)
    self.touchnodeAngel:setContentSize(100, 100)
	self:addChild(self.touchnodeAngel)
	self.touchnodeAngel:setPositionY(50)
	--addTestLayerColor(self.touchnodeAngel,50)
	self.m_nodeRoot = cc.Node:create()
	self:addChild(self.m_nodeRoot)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self:registerScriptHandler(onNodeEvent)

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)

	self:setLocalZOrder(2000)
	self:updateUI()
	self:setAnchorPoint(0, 0)
	self:setContentSize(cc.size(0, 0))

	return true
end

function CivilizedBusinessGroupNpc:onEnter()
	registerScriptObserver(self, self.updateUI, 'MsgUpdateCivilizedBusinessGroupNpc')
	if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:intervalTimer(0.5, function()
        self:refreshTimeCounter()
    end)
end

function CivilizedBusinessGroupNpc:onExit()
	unregisterScriptObserver(self, "MsgUpdateCivilizedBusinessGroupNpc")
	if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function CivilizedBusinessGroupNpc:setDialogLabelInfo()
	local taskInfo = cbgCtl.npcLabelData
	if table.isNilOrEmpty(taskInfo) then 
		self.m_dialogNode:setVisible(false)
		return 
	end
	self.m_dialogNode:setVisible(true)
	local now = WorldController:call("getInstance"):call("getTime")
	-- dump(taskInfo, "CivilizedBusinessGroupNpc:setDialogLabelInfo", 10)
	
	if taskInfo.dialogType == 2 then -- 普通任务
		local timeLeft = math.max(0, tonumber(taskInfo.taskEnd) - now)
		if timeLeft > 0 then 
			self.dialogLabel:setString(getLang("624210", format_time(timeLeft/1000)))
		else
			self.dialogLabel:setString(getLang("624204"))
		end
	elseif taskInfo.dialogType == 3 then -- 特殊任务
		local timeLeft = math.max(0, tonumber(taskInfo.taskEnd) - now)
		if timeLeft > 0 then 
			self.dialogLabel:setString(getLang("624210", format_time(timeLeft/1000)))
		else
			if taskInfo.taskValue <  taskInfo.configValue then
				self.dialogLabel:setString(getLang("624210", getLang("624209")))
			else
				self.dialogLabel:setString(getLang("624204"))
			end
		end
	else
		self.dialogLabel:setString(getLang("624201"))
	end
end

function CivilizedBusinessGroupNpc:refreshTimeCounter()
    if not cbgCtl:isOpen() then
        self:setVisible(false)
	else
		if self.dialogLabel and self:isVisible() then
			self:setDialogLabelInfo()
		end
    end
end

function CivilizedBusinessGroupNpc:updateUI()
	Dprint("CivilizedBusinessGroupNpc:updateUI")
	if cbgCtl:isOpen() then
		self:setVisible(true)
		self.m_nodeRoot:removeAllChildren()
		
		local _npcData = cbgCtl:getNpcData()
		CCLoadSprite:call("loadDynamicResourceByName", _npcData.dynamicRes)
		Dprint("CivilizedBusinessGroupNpc:updateUI ", _npcData.x, _npcData.y, _npcData.scale, _npcData.dynamicRes)
		--骨骼动画
		local utils = cc.FileUtils:getInstance()
		local wpath = utils:getWritablePath()
		local dpath = wpath .. "dresource/"
		if DynamicResourceController2:call("checkDynamicResource", _npcData.dynamicRes) == true then
			local json = dpath .. "trainingTroop.json"
			local atlas = dpath .. "sk_TrainingTroopSpine_face.atlas"
			if utils:isFileExist(json) and utils:isFileExist(atlas) then
				local animationObj = IFSkeletonAnimation:call("create", json, atlas)
				if nil ~= animationObj then
					animationObj:setToSetupPose()
					animationObj:setAnimation(0, "animation", true)
					animationObj:setPositionY(-20)
					animationObj:setScaleX(-_npcData.scale)
					self.m_nodeRoot:addChild(animationObj)
				end
			end

			-- 头顶文本框
			self:createDialog()
		end

		-- 默认图
		if self.m_nodeRoot:getChildrenCount() == 0 then
			local _icon = CCLoadSprite:createSprite("icon_equip.png")
			if _icon then
				_icon:setPosition(cc.p(0, 0))
				self.m_nodeRoot:addChild(_icon)
			end
		end

		self:setPosition(cc.p( _npcData.x, _npcData.y))
	else
		self:setVisible(false)
	end
end

function CivilizedBusinessGroupNpc:createDialog()
	self.m_dialogNode = cc.Node:create()
	self.dialogBg = CCLoadSprite:call("createScale9Sprite", "feedback_head.png");
	self.dialogBg:setInsetBottom(10)
	self.dialogBg:setInsetLeft(10)
	self.dialogBg:setInsetRight(10)
	self.dialogBg:setInsetTop(19)
	self.dialogBg:setAnchorPoint(ccp(0.5, 0.5))
	self.dialogBg:setPosition(cc.p(0, 0))
	self.dialogBg:setContentSize(cc.size(190, 85))
	self.m_dialogNode:addChild(self.dialogBg)

	local sprArrow = CCLoadSprite:createSprite("feedback_head1.png")
	sprArrow:setPosition(cc.p(5, -45))
	self.m_dialogNode:addChild(sprArrow)

	self.dialogLabel = cc.Label:createWithSystemFont(getLang(""), "Helvetica", 18, cc.size(0.0,0))
    self.dialogLabel:setColor(cc.c3b(91, 43, 2))
    self.dialogLabel:setPosition(cc.p(0, 0))
    self.dialogLabel:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_dialogNode:addChild(self.dialogLabel)
	self.dialogLabel:setDimensions(165, 0)
	
	self.m_dialogNode:setPosition(cc.p(0, 120))
	self.m_nodeRoot:addChild(self.m_dialogNode)
end

function CivilizedBusinessGroupNpc:onTouchBegan(x, y)
	if SceneController:call("isHFViewPortModel") then
		return false
	end

	self.startTouchPt = cc.p(x, y)
	if  self:isVisible() and self.touchnodeAngel then
		if isTouchInside(self.touchnodeAngel, x ,y) then
			return true
		end
		if isTouchInside(self.dialogBg, x ,y) then
			-- self.m_dialogNode:setVisible(false)
			return true
		end
	end

	return false
end

function CivilizedBusinessGroupNpc:onTouchEnded(x, y)
	-- 判断点击或者拖动，如果是拖动，则不打开界面
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) <= 10 then
		if cbgCtl:isOpen() then
			-- self.m_dialogNode:setVisible(false)
			cbgCtl:fireEventRef("openUI")
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))	--146313=功能暂未开放，敬请期待！
		end
	end
end

return CivilizedBusinessGroupNpc





