MidAutumnDayActNpcBox = class("MidAutumnDayActNpcBox", function()
        return cc.Layer:create() 
    end
)
MidAutumnDayActNpcBox.__index = MidAutumnDayActNpcBox


------------------------------------------ MidAutumnDayActNpcBox Start --------------------------------------------

function MidAutumnDayActNpcBox:create()
    local view = MidAutumnDayActNpcBox.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function MidAutumnDayActNpcBox:initView()
    MyPrint("a MidAutumnDayActNpcBox:initView")
	-- self.m_id = "57291"
	-- self.m_endTime = 0
	-- local now = LuaController:call("getWorldTime")
	-- local obj = ActivityController:call("getInstance"):call("getActObj", self.m_id)
	-- if obj and obj:getProperty("endTime") then
	-- 	self.m_endTime = tonumber(obj:getProperty("endTime"))
	-- end
	-- if self.m_endTime == 0 then
	-- 	ActivityController:call("getInstance"):call("getActivityDetailInfo")
	-- end

    --点击区域
    self.touchnodeAngel = cc.Node:create()
    self.touchnodeAngel:setAnchorPoint(0.5, 0.5)
    self.touchnodeAngel:setContentSize(160, 160)
    self:addChild(self.touchnodeAngel)

    self.m_nodeBtn = cc.Node:create()
    self:addChild(self.m_nodeBtn)

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "xiaotuzi_small.json"
	local atlas = rootPath .. "sk_xiaotuzi.atlas"
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then
			animationObj:setAnimation(0, "dj", true)
			animationObj:setPosition(cc.p(-16, -80))
			self.m_nodeBtn:addChild(animationObj)
		end
	end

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
	-- dump(self.RACE_TYPE,"RACE_TYPE+++")
	if self.RACE_TYPE == RACE_TYPE_LONG_YI then
		self:setPosition(cc.p(1130,1550))
	elseif self.RACE_TYPE == RACE_TYPE_DA_HE then
		self:setPosition(cc.p(1050,1220))
	elseif self.RACE_TYPE == RACE_TYPE_HUA_XIA then
		self:setPosition(cc.p(1310,1260))
	elseif self.RACE_TYPE == RACE_TYPE_WEI_JING then
		self:setPosition(cc.p(1060,1610))	
	end
	self:setAnchorPoint(0, 0)
	self:setContentSize(cc.size(0, 0))
    return true
end

function MidAutumnDayActNpcBox:onEnter(  )
	self:onEnterFrame()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
		self:onEnterFrame()
	end, 0.1, false))
end

function MidAutumnDayActNpcBox:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function MidAutumnDayActNpcBox:onTouchBegan( x, y )
	if SceneController:call("isHFViewPortModel") then
		return false
	end

	self.startTouchPt = cc.p(x, y)
	if self.m_nodeBtn and self.m_nodeBtn:isVisible() and self.touchnodeAngel and isTouchInside(self.touchnodeAngel, x ,y) then
		return true
	end

	return false
end

function MidAutumnDayActNpcBox:onTouchEnded( x, y )
	MyPrint("a isTouchInside =========================================")
	-- 判断点击或者拖动，如果是拖动，则不打开界面
	if (cc.pGetDistance(self.startTouchPt, cc.p(x, y)) <= 10) then
		dump("inside touch area+++")

		-- 数据统计

		if self:checkCanOpenActivity() then
			dump("inside touch area2+++")
			if isCrossServerNow() then
				LuaController:flyHint("", "", getLang("164891"))   --跨服状态,不能开启
				return
			end
			local MAFMainController = require("game.activity.MidAutumnFestival.MAFMainController")
			if MAFMainController.isActivityOpen() then
				local view = Drequire("game.activity.MidAutumnFestival.MAFMainView"):create()
				PopupViewController:addPopupView(view)
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
			end
		else
			LuaController:flyHint("","",getLang("105801"))
		end
	end
end

function MidAutumnDayActNpcBox:checkCanOpenActivity(  )
    local open = require("game.activity.MidAutumnFestival.MAFMainController").isActivityOpen()
    return open
end

function MidAutumnDayActNpcBox:onEnterFrame(  )
	if not self:checkCanOpenActivity() then
		self.m_nodeBtn:setVisible(false)
	end
end

return MidAutumnDayActNpcBox





