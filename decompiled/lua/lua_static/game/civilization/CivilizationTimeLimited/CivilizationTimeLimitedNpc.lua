local CivilizationTimeLimitedNpc = class("CivilizationTimeLimitedNpc",
	function()
		return cc.Layer:create()
	end
)
CivilizationTimeLimitedNpc.__index = CivilizationTimeLimitedNpc

local CivilizationTimeLimitedController = require("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedController").getInstance()

function CivilizationTimeLimitedNpc.create()
	local view = CivilizationTimeLimitedNpc.new()
	if view:initView()then
		return view
	end
	return nil
end

function CivilizationTimeLimitedNpc:initView()
	self.touchnodeAngel = cc.Node:create()
    self.touchnodeAngel:setAnchorPoint(0.5, 0.5)
    self.touchnodeAngel:setContentSize(160, 160)
	self:addChild(self.touchnodeAngel)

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

function CivilizationTimeLimitedNpc:onEnter()
	registerScriptObserver(self, self.updateUI, 'msg.activity.init')
end

function CivilizationTimeLimitedNpc:onExit()
	unregisterScriptObserver(self, "msg.activity.init")
end

function CivilizationTimeLimitedNpc:updateUI()
	Dprint("CivilizationTimeLimitedNpc:updateUI")
	if CivilizationTimeLimitedController:isOpen() then
		self:setVisible(true)
		self.m_nodeRoot:removeAllChildren()
		
		local _npcData = CivilizationTimeLimitedController:getNpcData()
		CCLoadSprite:call("loadDynamicResourceByName", _npcData.dynamicRes)
		Dprint("CivilizationTimeLimitedNpc:updateUI ", _npcData.x, _npcData.y, _npcData.scale, _npcData.dynamicRes)
		--骨骼动画
		local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local _spineJson = _rootPath .. "trainingTroop.json"
		local _spineAtlas = _rootPath .. "sk_TrainingTroopSpine_face.atlas"
		if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
			local _animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
			if _animationObj then
				_animationObj:setAnimation(0, "animation", true)
				_animationObj:setPosition(cc.p(0, -100))
				_animationObj:setScale(_npcData.scale)
				self.m_nodeRoot:addChild(_animationObj)
			end
			-- 头顶气泡
			self.m_bubbleBg = CCLoadSprite:createSprite("but_03.png")
			if self.m_bubbleBg then
				self.m_bubbleBg:setPosition(cc.p(0, (_npcData.scale - 1) * 60))
				self.m_nodeRoot:addChild(self.m_bubbleBg)

				local _bubbleIcon = CCLoadSprite:createSprite("icon_trainingTroops.png")
				_bubbleIcon:setPosition(cc.p(64, 66))
				_bubbleIcon:setScale(0.8)
				self.m_bubbleBg:addChild(_bubbleIcon)
				self.m_bubbleBg:setAnchorPoint(cc.p(0.5, 0))
				self.m_bubbleBg:stopAllActions()
				local _rt0 = cc.RotateTo:create(0.01, 0)
				local _rt1 = cc.RotateBy:create(0.1, 15)
				local _rt2 = cc.RotateBy:create(0.1, -30)
				local _rt3 = cc.RotateBy:create(0.1, 22)
				local _rt4 = cc.RotateBy:create(0.1, -14)
				local _rt5 = cc.RotateBy:create(0.1, 7)
				local _dt = cc.DelayTime:create(3)
				local _seq = cc.Sequence:create(_rt0, _rt1, _rt2, _rt3, _rt4, _rt5, _dt)
				self.m_bubbleBg:runAction(cc.RepeatForever:create(_seq))
			end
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

function CivilizationTimeLimitedNpc:onTouchBegan(x, y)
	if SceneController:call("isHFViewPortModel") then
		return false
	end

	self.startTouchPt = cc.p(x, y)
	if   self:isVisible() and self.touchnodeAngel then
		if isTouchInside(self.touchnodeAngel, x ,y) then
			return true
		end
		if isTouchInside(self.m_bubbleBg, x ,y) then
			self.m_bubbleBg:stopAllActions()
			self.m_bubbleBg:setVisible(false)
			return true
		end
	end

	return false
end

function CivilizationTimeLimitedNpc:onTouchEnded(x, y)
	-- 判断点击或者拖动，如果是拖动，则不打开界面
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) <= 10 then
		if CivilizationTimeLimitedController:isOpen() then
			CivilizationTimeLimitedController:fireEventRef("openUI")
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))	--146313=功能暂未开放，敬请期待！
		end
	end
end

return CivilizationTimeLimitedNpc





