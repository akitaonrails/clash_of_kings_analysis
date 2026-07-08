-- 集结快速出征
local RallyQuickMarchView = class("RallyQuickMarchView",
	function()
		return PopupBaseView:create()
	end
)

function RallyQuickMarchView:create(params, march_dict, extParams)
	local view = RallyQuickMarchView.new()
	Drequire("game.watchTower.RallyQuickMarchView_ui"):create(view, 1)
	if view:initView(params, march_dict, extParams) then
		return view
	end
end

function RallyQuickMarchView:initView(params, march_dict, extParams)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	self.callBack = nil
	self.extParams = extParams
	self.march_dict = march_dict
	if self.march_dict then
		self.march_dict:retain()
	end
	self.hasEnoughItem = true
	self:setView(params)
	
	return true
end

function RallyQuickMarchView:setView(params)
	self.m_params = params
	self.marchTime = atoi(self.m_params.marchTime) -- 行军时间
	self.rallyEndTime = atoi(self.m_params.rallyEndTime) -- 集结结束时间
	self.highMarchToolNum = 0
	self.normalMarchToolNum = 0
	self.ui.m_tips6:setString(CC_SECTOA(self.marchTime))
	self.ui.m_tips7:setString(CC_SECTOA(self.marchTime) .. "/")

	local tinfo1 = ToolController:call("getToolInfoForLua", 200220)
    if tinfo1 then
        self.normalMarchToolNum = tinfo1:call("getCNT")
	end
	
	local tinfo2 = ToolController:call("getToolInfoForLua", 200221)
    if tinfo2 then
        self.highMarchToolNum = tinfo2:call("getCNT")
	end
	self.ui.m_tips4:setString(string.format("%d/%d", 0, self.highMarchToolNum))
	self.ui.m_tips5:setString(string.format("%d/%d", 0, self.normalMarchToolNum))
	self:addToolNode(self.ui.m_nodeItem1, 200221)
	self:addToolNode(self.ui.m_nodeItem2, 200220)

	self:updateTime(1)
end

function RallyQuickMarchView:updateTime(t)
	local now = getWorldTime()
	local leftTime = math.max(0, self.rallyEndTime - now)
	self.ui.m_tips1:setString(getLang("52013830", CC_SECTOA(leftTime)))
	self.ui.m_btnCancel1:setEnabled(leftTime > 0)
	self.ui.m_btnNext1:setEnabled(leftTime > 0)
	self:updateToolNumAndMarchTime(leftTime)
end

function RallyQuickMarchView:updateToolNumAndMarchTime(leftTime)
	if leftTime <= 0 then
		return
	end
	local finalMarchTime = 0
	local useHighCount = 0
	local useNormalCount = 0
	local highCount = math.ceil(math.log( self.marchTime / leftTime ) / math.log(2))
	if highCount > self.highMarchToolNum then -- 高级加速不足时
		local tempMarchTime = self.marchTime * math.pow(0.5, self.highMarchToolNum)
		local normalCount = math.ceil(math.log( tempMarchTime / leftTime ) / math.log(4/3))
		finalMarchTime = tempMarchTime * math.pow(3/4, normalCount)
		self.hasEnoughItem = normalCount <= self.normalMarchToolNum
		useHighCount = highCount
		useNormalCount = normalCount
	else
		local tempMarchTime = self.marchTime * math.pow(0.5, highCount - 1)
		local normalCount = math.ceil(math.log( tempMarchTime / leftTime ) / math.log(4/3))
		if normalCount > 2 then -- 普通加速大于2个
			finalMarchTime = self.marchTime * math.pow(0.5, highCount)
			useHighCount = highCount
			useNormalCount = 0
		else
			if self.normalMarchToolNum < normalCount then
				finalMarchTime = tempMarchTime * math.pow(3/4, self.normalMarchToolNum)
				useHighCount = highCount - 1
				useNormalCount = self.normalMarchToolNum
			else
				finalMarchTime = tempMarchTime * math.pow(3/4, normalCount)
				useHighCount = highCount - 1
				useNormalCount = normalCount
			end
		end
	end
	useHighCount = math.max(0, useHighCount)
	useNormalCount = math.max(0, useNormalCount)
	self.ui.m_tips4:setString(string.format("%d/%d", useHighCount, self.highMarchToolNum))
	self.ui.m_tips5:setString(string.format("%d/%d", useNormalCount, self.normalMarchToolNum))
	self.ui.m_tips8:setString(CC_SECTOA(finalMarchTime))
end

function RallyQuickMarchView:addToolNode(node, id)
	node:removeAllChildren()
	local colorStr = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(CCCommonUtilsForLua:call("getPropById", tostring(id), "color")) or 0)
	local colorSpr = CCLoadSprite:call("createSprite", colorStr)
	local icon = CCCommonUtilsForLua:call("getIcon", tostring(id))
	local spr = CCLoadSprite:call("createSprite", icon)
	spr:setAnchorPoint(cc.p(0.5, 0.5))
	CCCommonUtilsForLua:call("setSpriteMaxSize", colorSpr, 38, true)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 38, true)
	node:addChild(colorSpr)
	node:addChild(spr)
end

function RallyQuickMarchView:onEnter( )
	if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))  
end

function RallyQuickMarchView:onExit( )
	if self.march_dict then
		self.march_dict:release()
	end
	if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function RallyQuickMarchView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function RallyQuickMarchView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function RallyQuickMarchView:setBack(call)
	self.callBack = call
end

function RallyQuickMarchView:onClickCancel1()
	if self.extParams == nil then
		if self.march_dict then
			WorldController:call("getInstance"):call("sendWorldMarchCommand", self.march_dict)
			postNotification(MessageType.MSG_WORLD_MARCH_CALLBACK_CLOSE)
		end
	else
		if self.march_dict then
			WorldMapView:call("instance"):call("afterMarchDeploy", self.march_dict, self.extParams.bType, self.extParams.other, self.extParams.targetType, 
			self.extParams.duelMarch, self.extParams.heroId, self.extParams.dragonUuid, self.extParams.aormationId, 
			self.extParams.vacantFightId, self.extParams.plunder,self.extParams.battleBookUuid)
		end
	end
	
	if self.callBack ~= nil then
		self.callBack()
	end
	
	self:call("closeSelf")
end

function RallyQuickMarchView:onClickNext1()
	if self.hasEnoughItem == false then
		LuaController:flyHint("","",getLang("9711429"))
		return 
	end
	if self.extParams == nil then
		if self.march_dict then
			self.march_dict:setObject(CCString:create(1), "useSpeedUp")
			WorldController:call("getInstance"):call("sendWorldMarchCommand", self.march_dict)
			postNotification(MessageType.MSG_WORLD_MARCH_CALLBACK_CLOSE)
		end
	else
		if self.march_dict then
			self.march_dict:setObject(CCString:create(1), "useSpeedUp")
			WorldMapView:call("instance"):call("afterMarchDeploy", self.march_dict, self.extParams.bType, self.extParams.other, self.extParams.targetType, 
			self.extParams.duelMarch, self.extParams.heroId, self.extParams.dragonUuid, self.extParams.aormationId, self.extParams.vacantFightId, self.extParams.plunder,self.extParams.battleBookUuid)
		end
	end
	
	if self.callBack ~= nil then
		self.callBack()
	end
	self:call("closeSelf")
end

return RallyQuickMarchView