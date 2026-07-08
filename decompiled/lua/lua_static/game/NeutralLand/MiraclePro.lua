MiraclePro = class("MiraclePro", function() return cc.Node:create() end)

function MiraclePro:ctor(  )
	MyPrint("onsterPro:ctor")
	CCLoadSprite:call("doResourceByCommonIndex", 305, true)
	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "MonsterPro"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	self:setContentSize(cc.size(800, 50))
    	self:setPositionY(-350)
		self.m_mainNode:setScale(2)
    else
    	self:setContentSize(cc.size(280, 25))
    	self:setPositionY(-196)
		self.m_mainNode:setScale(0.7)
    end

    local winsize = cc.Director:getInstance():getIFWinSize()
    node:setPosition(cc.p(self:getContentSize().width * 0.5, self:getContentSize().height * 0.5))
    self:setAnchorPoint(cc.p(0.5, 0.5))
    self:setPositionX(winsize.width * 0.5)


    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	local size = self.m_node:getContentSize()
	self.clipNode = CCClipNode:call("create1", self.m_node:getContentSize())
	tolua.cast(self.clipNode, "cc.Node")
    self.clipNode:setAnchorPoint(cc.p(0, 0))
    self.m_node:addChild(self.clipNode)
	self.clipNode:setPosition(cc.p(0, 0))
    self.m_spr:removeFromParent()
    self.m_spr:setAnchorPoint(cc.p(0, 0))
    self.clipNode:addChild(self.m_spr)
    self.m_spr:setPosition(cc.p(0, 0))
    self.m_sprGreen:removeFromParent()
    self.m_sprGreen:setAnchorPoint(cc.p(0, 0))
    self.clipNode:addChild(self.m_sprGreen)
    self.m_sprGreen:setPosition(cc.p(0, 0))
    self.m_sprBlue:removeFromParent()
    self.m_sprBlue:setAnchorPoint(cc.p(0, 0))
    self.clipNode:addChild(self.m_sprBlue)
    self.m_sprBlue:setPosition(cc.p(0, 0))

    self:refreshSelf()
end

function MiraclePro:onEnter(  )
	MyPrint("MonsterPro:onEnter")
	local function onGetSceneChange( ref )
		MyPrint("onGetSceneChange")
		self:refreshSelf()
	end
	local handler2 = self:registerHandler(onGetSceneChange)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler2, "scene_changed")

	local function onGetMarchChange( ref )
		MyPrint("onGetMarchChange")
		self:refreshSelf()
	end
	local handler4 = self:registerHandler(onGetMarchChange)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler4, "msg_queue_remove")

	if self.entry == nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        self.entry = scheduler:scheduleScriptFunc(function() self:refreshSelf() end, 1.0, false)
    end
end

function MiraclePro:onExit(  )
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "scene_changed")
	CCSafeNotificationCenter:call("unregisterScriptObserver", self, "msg_queue_remove")
	local scheduler = cc.Director:getInstance():getScheduler()
    if self.entry ~= nil then
        scheduler:unscheduleScriptEntry(self.entry)
    end
end

function MiraclePro:refreshSelf(  )
	MyPrint("MiraclePro:refreshSelf")

	self:setVisible(false)
	local maxDef = NeutralLandManager.m_miracleMaxDef
	local curDef = NeutralLandManager.m_miracleDef
	local state = NeutralLandManager.m_miracleState
	local speed = NeutralLandManager.m_miracleSpeed
	local startTime = NeutralLandManager.m_miracleStartTime
	local updateTime = NeutralLandManager.m_miracleUpdateTime
	if maxDef == 0 then
    	return
    end

	local now = LuaController:call("getTimeStamp")
	local past = now - startTime
    past = math.max(past, 0)
    local total = updateTime - startTime
    total = math.max(total, 0)
    local percent = 0
    if total ~= 0 then
        percent = past / total
    end

	if state == KingdomMiracleState.Creating or state == KingdomMiracleState.Defending or state == KingdomMiracleState.Protecting then
    	self.m_sprBlue:setVisible(true)
    	self.m_sprGreen:setVisible(false)
    	self.m_spr:setVisible(false)
    elseif state == KingdomMiracleState.Fixing then
        curDef = curDef + (maxDef - curDef) * percent
        curDef = math.max(curDef, 0)
        curDef = math.min(curDef, maxDef)
        self.m_sprBlue:setVisible(false)
    	self.m_sprGreen:setVisible(true)
    	self.m_spr:setVisible(false)
    elseif state == KingdomMiracleState.Destroying then
        curDef  = curDef * (1 - percent)
        curDef = math.max(curDef, 0)
        curDef = math.min(curDef, maxDef)
        self.m_sprBlue:setVisible(false)
    	self.m_sprGreen:setVisible(false)
    	self.m_spr:setVisible(true)
    end
    self.m_label:setString(getLang("165040")..string.format("%d",curDef).."/"..string.format("%d",maxDef))

    local pro = curDef / maxDef
	pro = math.min(1, pro)
	pro = math.max(0, pro)
	self.clipNode:setContentSize(cc.size(self.m_node:getContentSize().width * pro, self.m_node:getContentSize().height))

	local sceneid = SceneController:call("getCurrentSceneId")
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	MyPrint("UIComponent:initInLua serverType is "..tostring(serverType))
	local isInNeutralWorld = false
	if serverType == ServerType.SERVER_NEUTRAL_LAND or serverType == ServerType.SERVER_NEUTRAL_LAND_TEST then
		isInNeutralWorld = true
	end
	-- 世界 
	if sceneid == 11 and isInNeutralWorld and NeutralLandManager.m_state == NeutralLandState.NeutralLandFight then
		self:setVisible(true)

		local winsize = cc.Director:getInstance():getIFWinSize()
		local cnt = WorldController:call("getCurrentMarchCount")
		if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
			if cnt > 0 then
				self:setPositionX(winsize.width * 0.6)
			else
				self:setPositionX(winsize.width * 0.5)
			end
		else
			if cnt > 1 then
				self:setPositionX(winsize.width * 0.62)
			else
				self:setPositionX(winsize.width * 0.5)
			end
		end
	end
end

function MiraclePro:onTouched(  )
	MyPrint("MonsterPro:onTouched")
	if self:isVisible() == false then
		return
	end

	local viewcnt = PopupViewController:call("getCurrViewCount")
	if viewcnt > 0 then
		return
	end

	if self.m_miracleIndex == nil then
		local tempData = CCCommonUtilsForLua:getGroupByKey("item_neutralServer_building")
	    for k,v in pairs(tempData) do
	    	if tonumber(v.type) == 1 then
	    		local x = tonumber(v.x)
	    		local y = tonumber(v.y)
	    		self.m_miracleIndex = WorldController:call("getIndexByPoint", cc.p(x, y))
	    	end
	    end
	end

	local sceneid = SceneController:call("getCurrentSceneId")
	local scene = WorldMapView:call("instance")
	if sceneid == 11 and scene ~= nil then
		local point = WorldController:call("getPointByIndex", tonumber(self.m_miracleIndex))
 		scene:call("gotoTilePoint", point)
 	end
end