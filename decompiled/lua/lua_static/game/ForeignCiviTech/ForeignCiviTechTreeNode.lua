-- @Author:fenghaibin 
-- @Date: 2022-05-13
-- @Description: 外来文明科技 科技树页面node
local ForeignCiviTechTreeNode = class("ForeignCiviTechTreeNode", function (  )
	return cc.Layer:create()
end)

function ForeignCiviTechTreeNode.create( scienceId, civiType )
	local ret = ForeignCiviTechTreeNode.new(scienceId, civiType)
	if ret:initSelf() == false then
		ret = nil
	end
	return ret
end

function ForeignCiviTechTreeNode:setTouchBoundNode( node )
	self.touchBoundNode = node
end

function ForeignCiviTechTreeNode:ctor( scienceId, civiType )
	self.scienceId = scienceId
	self.m_civiType = civiType
	self.touchBoundNode = nil
end

function ForeignCiviTechTreeNode:initSelf(  )
	local data = ForeignCiviTechController:getScienceDataById(self.scienceId)
	if nil == data then
		return false
	end

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ForeignCiviTechTreeNode"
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

	local bar = cc.ProgressTimer:create(CCLoadSprite:createSprite("ForeignCiviTech_circleBg2.png"))
	bar:setMidpoint(cc.p(0.5, 0.5))
    bar:setPercentage(100)
    bar:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_barNode:setRotation(-180)
    self.m_barNode:addChild(bar)
    self.m_bar = bar

	local nodeBgTbl = {
		[0] = {"ForeignCiviTechHolyLand_aidajinengkuang.png"},
		[1] = {"ForeignCiviTech_yongyejinengkuang.png"},
		[2] = {"xinwenming_ytldsjinengkuang.png"},
		[3] = {"xinwenming_aidajinengkuang.png"},
		[4] = {"ForeignCiviTechHolyLand_aidajinengkuang.png"},
    }
	local nameBgTbl = {
		[0] = "ForeignCiviTechHolyLand_aidakejijingyan3",
		[1] = "ForeignCiviTech_kejijingyan3",
		[2] = "ForeignCiviTech_kejijingyan3",
		[3] = "xinwenming_aidakejijingyan3",
		[4] = "ForeignCiviTechHolyLand_aidakejijingyan3",
	}
    utils.resetSpriteFrame(self.m_quan, nodeBgTbl[atoi(self.m_civiType)][1], nodeBgTbl[1][1] )
	self.m_nameBg:setSpriteFrame(CCLoadSprite:call("getSF", nameBgTbl[atoi(self.m_civiType)] .. '.png'))
	self.m_nodeBgSpr:setVisible(self.m_civiType == '1')
end

function ForeignCiviTechTreeNode:onTouchBegan( x, y )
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

function ForeignCiviTechTreeNode:onTouchEnded( x, y )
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
    local view = Drequire("game.ForeignCiviTech.ForeignCiviTechUpView"):create(self.scienceId, self.m_civiType)
    PopupViewController:addPopupView(view)
end

function ForeignCiviTechTreeNode:onEnter(  )
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
	--self.entry = tonumber(cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false))	
	if self.entry then
		unscheduleLuaScriptFunc(self.onEnterFrame)
		self.entry = nil
	  end
	  self.entry = scheduleLuaScriptFunc(self, self.onEnterFrame)
	self:refreshView()
end

function ForeignCiviTechTreeNode:onExit(  )
	--cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
	if self.entry then
		unscheduleLuaScriptFunc(self.onEnterFrame)
		self.entry = nil
	  end
	self:setTouchEnabled(false)
end

function ForeignCiviTechTreeNode:onEnterFrame()
	local data = ForeignCiviTechController:getScienceDataById(self.scienceId)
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

function ForeignCiviTechTreeNode:refreshView(  )
	local data = ForeignCiviTechController:getScienceDataById(self.scienceId)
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

	self.m_bar:setPercentage(pro * 100)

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

        local parTbl = {"NewbeePackage_0","NewbeePackage_1","NewPageGuid_0","NewPageGuid_1","NewPageGuid_2"}
        for i=1,#parTbl do
            local par = ParticleController:call("createParticle", parTbl[i])
            if par then
                self.m_parNode:addChild(par)
            end
        end
	end
end

return ForeignCiviTechTreeNode