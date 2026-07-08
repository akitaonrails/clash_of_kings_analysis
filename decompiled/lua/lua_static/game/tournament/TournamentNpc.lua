local TournamentNpc = class("TournamentNpc", cc.Layer)

function TournamentNpc:ctor()
	self.ctl = require("game.tournament.TournamentController").getInstance()
	self:initView()
	-- COSDataController.getInstance()
end

function TournamentNpc:initView()
	self.touchnodeAngel = cc.Node:create()
    self.touchnodeAngel:setAnchorPoint(0.5, 0.5)
    self.touchnodeAngel:setContentSize(160, 160)
	self:addChild(self.touchnodeAngel)

	self.m_nodeRoot = cc.Node:create()
	self:addChild(self.m_nodeRoot)
	self.m_raceNode = cc.Node:create()
	self:addChild(self.m_raceNode)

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
			-- self:onTouchMoved(x,y)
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

function TournamentNpc:onEnter()
	registerScriptObserver(self, self.updateUI, 'TournamentNpc:updateUI')
	-- registerScriptObserver(self,self.updateUI,'msg.TournamentNpc.refresh')
end

function TournamentNpc:onExit()
	unregisterScriptObserver(self, "TournamentNpc:updateUI")
	-- unregisterScriptObserver(self, "msg.TournamentNpc.refresh")	
end

function TournamentNpc:updateUI()
	-- Dprint("TournamentNpc:updateUI" .. debug.traceback())
	if FunOpenController:isShow("b_arena") then
		self:setVisible(true)
		self.m_nodeRoot:removeAllChildren()
		
		local _npcData = self.ctl:getNpcData()
		-- CCLoadSprite:call("loadDynamicResourceByName", _npcData.dynamicRes)
		CCLoadSprite:call("loadDynamicResourceByName", "Tournament_face")
		-- Dprint("TournamentNpc:updateUI ", _npcData.x, _npcData.y, _npcData.scale, _npcData.dynamicRes)
		--骨骼动画

		local _icon = self.m_iconNode
		if not _icon then
			local default
			_icon,default = utils.getSafeSprite("pictournament.png","icon_equip.png")
			_icon:setPosition(cc.p(0, 0))
			self.m_nodeRoot:addChild(_icon)
			self.m_iconNode = _icon
		else
			local picFrame = CCLoadSprite:call("getSF", "pictournament.png")
			_icon:setSpriteFrame(picFrame)
		end

		self:setPosition(cc.p( _npcData.x, _npcData.y))
	else
		self:setVisible(false)
	end
end

function TournamentNpc:onTouchBegan(x, y)
	-- if SceneController:call("isHFViewPortModel") then
	-- 	return false
	-- end

	self.startTouchPt = cc.p(x, y)
	if self.m_nodeRoot and self.m_nodeRoot:isVisible() and self.touchnodeAngel then
		if isTouchInside(self.touchnodeAngel, x ,y) then
			self.m_touchType = 1
			return true
		end
		-- if isTouchInside(self.m_bubbleBg, x ,y) then
		-- 	self.m_bubbleBg:stopAllActions()
		-- 	self.m_bubbleBg:setVisible(false)
		-- 	return true
		-- end
	end

	return false
end

function TournamentNpc:onTouchEnded(x, y)
	-- 判断点击或者拖动，如果是拖动，则不打开界面
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) <= 10 then
		-- self.ctl:openLadder()
		local raceNode = Drequire('game.tournament.pinnacle.RaceNodeIcons'):create()
		self.m_raceNode:removeAllChildren()
		self.m_raceNode:addChild(raceNode)
	end
end

function TournamentNpc:onTouchMoved( x,y )
	if self.m_touchType == 1 then
		local dc = cc.pSub(cc.p(x,y),self.startTouchPt)
		if math.abs(dc.x) > math.abs(dc.y) then
			self:setPositionX(self:getPositionX() + dc.x)
		else
			self:setPositionY(self:getPositionY() + dc.y)
		end
		local nowx,nowy = self:getPosition()
	end
end

return TournamentNpc