ActivityGoldBox = class("ActivityGoldBox", function()
        return cc.Layer:create() 
    end
)
ActivityGoldBox.__index = ActivityGoldBox

local refreshTime = 60 * 30
------------------------------------------ ActivityGoldBox Start --------------------------------------------

function ActivityGoldBox:create()
    local view = ActivityGoldBox.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function ActivityGoldBox:initView()
    MyPrint("cjy ActivityGoldBox:initView")
	self.m_id = "57153"
	self.m_endTime = 0
	local now = LuaController:call("getWorldTime")
	local obj = ActivityController:call("getInstance"):call("getActObj", self.m_id)
	if obj and obj:getProperty("endTime") then
		self.m_endTime = tonumber(obj:getProperty("endTime"))
	end
	if self.m_endTime == 0 then
		ActivityController:call("getInstance"):call("getActivityDetailInfo")
	end

	--结束持续时间
	self.m_rewardSendTime = 0
    local xmlData = CCCommonUtilsForLua:getGroupByKey("golden_roulette")
    for k,v in pairs(xmlData) do
        if v.rewardSendTime and v.rewardSendTime ~= "" then
        	self.m_rewardSendTime = tonumber(v.rewardSendTime)
        	break
        end
    end
	--宝箱结束时间
	self.m_goldBoxEndTime = ActivityController:call("getInstance"):getProperty("goldBoxEndTime")

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)

	--动态路径
	local utils = cc.FileUtils:getInstance()
	local wpath = utils:getWritablePath()
	local dpath = wpath .. "dresource/"
	if DynamicResourceController2:call("checkDynamicResource", "Npc_Angel_face") == true then
		local json = dpath .. "Npc_Angel_face.json"
		local atlas = dpath .. "sk_Npc_Angel_face.atlas"
		local animationName = "dj"
		local aniScale = 1.0

		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local country = playerInfo:call("getRegCountry")
		if false then --country and (country=="JP" or country=="TW")
			local timeStamp = GlobalData:call("getTimeStamp")
			local timeText = CCCommonUtilsForLua:call("timeStampToMD", timeStamp )
			local vvv = string.split(timeText, "-")
			local date = 0
			if vvv[2] then
				date = tonumber(vvv[2])
				date = date - math.floor(date/3)*3
			end

			json = dpath .. "cao_zhi.json"
			if date == 1 then
				json = dpath .. "buzhi_huowu.json"
			elseif date == 2 then
				json = dpath .. "ba_shen.json"
			end
			atlas = dpath .. "sk_Npc_snk_face.atlas"
			animationName = "animation"
			aniScale = 1.3

			if not (utils:isFileExist(json) and utils:isFileExist(atlas)) then
				json = dpath .. "Npc_Angel_face.json"
				atlas = dpath .. "sk_Npc_Angel_face.atlas"
				animationName = "dj"
				aniScale = 1.0
			end
		end

		if utils:isFileExist(json) and utils:isFileExist(atlas) then
			local animationObj = IFSkeletonAnimation:call("create", json, atlas)
			if nil ~= animationObj then
				animationObj:setToSetupPose()
			    animationObj:setAnimation(0, animationName, true)
			    animationObj:setScale(aniScale)
			    animationObj:setScaleX(-1*aniScale)
				self:addChild(animationObj)
			end
		else
			-- dump("ActivityGoldBox:fubin########")
		end
	end

	--宝箱点击区域
    self.touchnode = cc.Node:create()
    self.touchnode:setAnchorPoint(0.5, 0)
    self.touchnode:setContentSize(150, 150)
    self.touchnode:setPositionY(125)
    self:addChild(self.touchnode)

    --天使点击区域
    self.touchnodeAngel = cc.Node:create()
    self.touchnodeAngel:setAnchorPoint(0.5, 0)
    self.touchnodeAngel:setContentSize(180, 180)
    -- self.touchnodeAngel:setPositionY(125)
    self:addChild(self.touchnodeAngel)

    self.m_nodeBtn = cc.Node:create()
    self.m_nodeBtn:setVisible(false)
    self:addChild(self.m_nodeBtn)

    self.btn = CCLoadSprite:call("createSprite", "but_03.png")
    self.btn:setAnchorPoint(cc.p(0.5, 0))
    self.btn:setPositionY(125)
    self.m_nodeBtn:addChild(self.btn)
    self.btn:setScale(1.5)

    local iconName = "daily_shortmen.png"
    local iconSpr = CCLoadSprite:createSprite(iconName)
    if iconSpr then
    	iconSpr:setPositionY(180)
    	iconSpr:setAnchorPoint(0.5,0)
    	self.m_nodeBtn:addChild(iconSpr)
    	iconSpr:setScale(0.8)
    end
    self.btn:setVisible(true)

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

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
	self:setSwallowsTouches(true)

	self:setLocalZOrder(2000)
	self:setPosition(cc.p(813,1337))
	self.RACE_TYPE = CCCommonUtilsForLua:call("RACETYPE")
	if self.RACE_TYPE == 1 then
		self:setPosition(cc.p(960,1220))
	elseif self.RACE_TYPE == 2 then
		self:setPosition(cc.p(560,1736))
	elseif self.RACE_TYPE == 3 then
		self:setPosition(cc.p(620,1500))
	elseif self.RACE_TYPE == 4 then	--阿拉伯文明
		self:setPosition(cc.p(1005,1170))
	end
	self:setAnchorPoint(0, 0)
	self:setContentSize(cc.size(0, 0))
	self:setScale(0.7)
	self.m_nextTime = 0 -- 宝箱显示 刷新时间：半小时 local refreshTime = 60 * 30
    return true
end

function ActivityGoldBox:onEnter(  )
	self:onEnterFrame()
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry =  nil 
    end
    self.entry = scheduleLuaScriptFunc(self, self.onEnterFrame)

	-- self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
	-- 	self:onEnterFrame()
	-- end, 0.1, false))
end

function ActivityGoldBox:onExit(  )
	--self:getScheduler():unscheduleScriptEntry(self.entry)
	unscheduleLuaScriptFunc(self.entry)
	self.entry =  nil
end

function ActivityGoldBox:onTouchBegan( x, y )
	if SceneController:call("isHFViewPortModel") then
		return false
	end

	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.touchnode, x, y) and self.btn:isVisible() == true then
		return true
	end

	if self.touchnodeAngel and isTouchInside(self.touchnodeAngel, x ,y) then
		return true
	end

	return false
end

function ActivityGoldBox:onTouchEnded( x, y )
	self.m_nodeBtn:setVisible(false)
    self.m_nextTime = LuaController:call("getWorldTime") + refreshTime
	MyPrint("cjy isTouchInside =========================================")

	-- 判断点击或者拖动，如果是拖动，则不打开界面
	if (cc.pGetDistance(self.startTouchPt, cc.p(x, y))<= 10) then
		local obj = ActivityController:call("getInstance"):call("getActObj", self.m_id)
		if self:checkCanOpenActivity() then
			if isCrossServerNow() then
				LuaController:flyHint("", "", getLang("164891"))   --跨服状态,不能开启
				return
			end
			local lua_path = "game.CommonPopup.GoldBoxView"
		    package.loaded[lua_path] = nil
		    local view = require(lua_path):create("57153")
		    PopupViewController:addPopupInView(view)
		elseif self:checkIsInEndRankTime() then 
			local lua_path = "game.CommonPopup.GoldBoxEndRankView"
		    package.loaded[lua_path] = nil
		    local view = require(lua_path):create()
		    PopupViewController:addPopupInView(view)
		else
			LuaController:flyHint("","",getLang("105801"))
		end
	end
end
function ActivityGoldBox:checkIsInEndRankTime(  )
	local isInEndRankTime = false
	local now = LuaController:call("getWorldTime")
	if self.m_goldBoxEndTime > 0 and now < (self.m_goldBoxEndTime + self.m_rewardSendTime * 60) then
		isInEndRankTime = true
	end
	return isInEndRankTime
end
function ActivityGoldBox:checkCanOpenActivity(  )
	local canOpen = false
  	if self.m_endTime > 0 then
  		local now = LuaController:call("getWorldTime")
  		if now < self.m_endTime then
			canOpen = true
	  	end
	else
		local now = LuaController:call("getWorldTime")
		local obj = ActivityController:call("getInstance"):call("getActObj", self.m_id)
		if obj and obj:getProperty("endTime") then
			self.m_endTime = tonumber(obj:getProperty("endTime"))
		end
	end
  	-- MyPrint("cjy canOpen " ,  canOpen)
  	return canOpen
end
function ActivityGoldBox:onEnterFrame(  )
	if self.m_nextTime <= LuaController:call("getWorldTime") and not self.m_nodeBtn:isVisible() and self:checkCanOpenActivity() then --1分钟时间
	    self.m_nodeBtn:setVisible(true)
	end
	if not self:checkCanOpenActivity() then
		self.m_nodeBtn:setVisible(false)
	end
end

return ActivityGoldBox





