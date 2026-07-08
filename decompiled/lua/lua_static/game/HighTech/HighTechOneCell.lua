local HighTechOneCell = class("HighTechOneCell", function (  )
	return cc.Layer:create()
end)


function HighTechOneCell.create( scienceId )
	local ret = HighTechOneCell.new(scienceId)
	if ret:initSelf() == false then
		ret = nil
	end
	return ret
end

function HighTechOneCell:setTouchBoundNode( node )
	self.touchBoundNode = node
end

function HighTechOneCell:ctor( scienceId )
	self.scienceId = scienceId
	self.touchBoundNode = nil
end

function HighTechOneCell:initSelf(  )
	-- Dprint("HighTechView HighTechOneCell:initSelf", self.scienceId)
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if nil == data then
		return false
	end

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HighTechOneCell"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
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

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.m_nameLabel:setString(getLang(data:getName()))

	local bar = cc.ProgressTimer:create(CCLoadSprite:createSprite("hightech_jindutiao_quan.png"))
	bar:setMidpoint(cc.p(0.5, 0.5))
    bar:setPercentage(56)
    -- bar:setPercentage(0)
    bar:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_barNode:setRotation(-100)
    self.m_barNode:addChild(bar)
    self.m_bar = bar
	
	--【Awen】加new标志
	self.m_touchNode:removeAllChildren()
	local _scienceData = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if _scienceData and _scienceData:isShowNew() then
		local _newFlag = CCLoadSprite:call("createSprite", "new_func_Icon.png")
		if _newFlag then
			_newFlag:setPosition(cc.p(120, 120))
			self.m_touchNode:addChild(_newFlag)
		end
	end
end

function HighTechOneCell:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if nil == self.touchBoundNode then
		return false
	end
	if isTouchInside(self.m_touchNode, x, y) == false then
		return false
	end
	if isTouchInside(self.touchBoundNode, x, y) == false then
		return false
	end
	return true
end

function HighTechOneCell:onTouchEnded( x, y )
	if isTouchInside(self.m_touchNode, x, y) == false then
		return
	end
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end

	local HighTechUpView = Drequire("game.HighTech.HighTechUpView")
	local view = HighTechUpView.create(self.scienceId)
	PopupViewController:call("addPopupView", view)
end

function HighTechOneCell:onEnter(  )
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
	--self.entry = tonumber(cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false))
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    self.entry = scheduleLuaScriptFunc(self, self.onEnterFrame)

	local function onGetMsgCancelSearch( ref )
		if nil == ref then
			return
		end
		local scienceId = ref:getCString()
		if scienceId ~= self.scienceId then
			return
		end
		self:refreshView()
	end 
	local handler1 = self:registerHandler(onGetMsgCancelSearch)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_hightech_cancelSearch")

	local function onGetMsgHighTechResearchBegan( ref )
		if nil == ref then
			return
		end
		local scienceId = ref:getCString()
		if scienceId ~= self.scienceId then
			return
		end
		self:refreshView()
	end
	local handler2 = self:registerHandler(onGetMsgHighTechResearchBegan)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg_hightech_researchBegan")
	
	self:refreshView()
end

function HighTechOneCell:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_hightech_cancelSearch")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_hightech_researchBegan")
	--cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
	unscheduleLuaScriptFunc(self.entry)
    self.entry = nil
	self:setTouchEnabled(false)
end

function HighTechOneCell:onEnterFrame()
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if nil == data then
		return
	end

	if data:isStudying() == false then
		return
	end
	local now = getWorldTime()
	local left = data.finishTime - now
	left = math.max(left, 0)
	self.m_timeLabel:setString(format_time(left))
end

function HighTechOneCell:refreshView(  )
	local data = HighTechController.getInstance():getScienceDataById(self.scienceId)
	if nil == data then
		return
	end

	self.m_iconNode:removeAllChildren()
	local spr = CCLoadSprite:call("createSprite", data:getIconName(), CCLoadSpriteType.CCLoadSpriteType_SCIENCE)
	spr:setAnchorPoint(cc.p(0.5, 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 110, true)
	self.m_iconNode:addChild(spr)

	local pro = data:getCurLevel() / data:getMaxLv()
	self.m_percentLabel:setString(tostring(math.floor(pro * 100 + 0.5)) .. "%")

	self.m_bar:setPercentage(pro * 56)
	-- self.m_bar:setPercentage(0)

	self.m_parNode:removeAllChildren()
	if data:isStudying() == false then
		if data:isLocked() then
			-- 这把锁看不见
			self.m_lockSpr:setVisible(false)
			CCCommonUtilsForLua:call("setSpriteGray", spr, true)
			CCCommonUtilsForLua:call("setSpriteGray", self.m_quan, true)
		else
			self.m_lockSpr:setVisible(false)
			CCCommonUtilsForLua:call("setSpriteGray", spr, false)
			CCCommonUtilsForLua:call("setSpriteGray", self.m_quan, false)
		end
		self.m_timeBg:setVisible(false)
		self.m_timeLabel:setVisible(false)
	else
		self.m_lockSpr:setVisible(false)
		CCCommonUtilsForLua:call("setSpriteGray", spr, false)
		CCCommonUtilsForLua:call("setSpriteGray", self.m_quan, false)
		self.m_timeBg:setVisible(true)
		self.m_timeLabel:setVisible(true)
		self:onEnterFrame()

		self.m_parNode:addChild(ParticleController:call("createParticle", "NewbeePackage_0"))
		self.m_parNode:addChild(ParticleController:call("createParticle", "NewbeePackage_1"))
		self.m_parNode:addChild(ParticleController:call("createParticle", "NewPageGuid_0"))
		self.m_parNode:addChild(ParticleController:call("createParticle", "NewPageGuid_1"))
		self.m_parNode:addChild(ParticleController:call("createParticle", "NewPageGuid_2"))
	end
	
end

return HighTechOneCell