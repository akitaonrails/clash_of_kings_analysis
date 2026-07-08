CakeActivityNpcBox = class("CakeActivityNpcBox", function()
        return cc.Layer:create() 
    end
)
CakeActivityNpcBox.__index = CakeActivityNpcBox

local refreshTime = 10--60 * 30
------------------------------------------ CakeActivityNpcBox Start --------------------------------------------

function CakeActivityNpcBox:create()
    local view = CakeActivityNpcBox.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function CakeActivityNpcBox:initView()
    MyPrint("a CakeActivityNpcBox:initView")
	self.m_id = "57291"
	self.m_endTime = 0
	local now = LuaController:call("getWorldTime")
	local obj = ActivityController:call("getInstance"):call("getActObj", self.m_id)
	if obj and obj:getProperty("endTime") then
		self.m_endTime = tonumber(obj:getProperty("endTime"))
	end
	if self.m_endTime == 0 then
		ActivityController:call("getInstance"):call("getActivityDetailInfo")
	end

    --蛋糕点击区域
    self.touchnodeAngel = cc.Node:create()
    self.touchnodeAngel:setAnchorPoint(0.5, 0.5)
    self.touchnodeAngel:setContentSize(160, 160)
    self:addChild(self.touchnodeAngel)

    self.m_nodeBtn = cc.Node:create()
    -- self.m_nodeBtn:setVisible(false)
    self:addChild(self.m_nodeBtn)

    local iconName = "BG_4year_cake_small.png"
    local iconSpr = CCLoadSprite:call("getSF", iconName)
    if not iconSpr then 
		CCLoadSprite:call("loadDynamicResourceByName", "FourthAnniversary_face")
    	iconSpr = CCLoadSprite:call("getSF", iconName)
	end
    if iconSpr then 
        iconSpr = CCLoadSprite:call("createScale9Sprite", iconName)
        iconSpr:setPositionX(-30)
        iconSpr:setPositionY(0)
    	iconSpr:setAnchorPoint(0.5,0.5)
    	self.m_nodeBtn:addChild(iconSpr)

		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
		local plistPath = rootPath.."skinparticle/"
		local tblParticle = {
			{"4zhounian_Candle_1.plist",-12,82},
			{"4zhounian_Candle_2.plist",-36,89},
			{"4zhounian_Candle_3.plist",5,106},
			{"4zhounian_Candle_4.plist",15,86},
			{"4zhounian_city_star_1.plist",0,0},
			{"4zhounian_city_star_2.plist",-22,-30},
			{"4zhounian_city_star_3.plist",0,-50},
			{"4zhounian_city_star_4.plist",-10,40},
			{"4zhounian_city_star_5.plist",50,-50}
		}
		for k,v in pairs( tblParticle) do
			local _particle = ParticleController:call("createParticleForLua", plistPath..v[1])
            if _particle then
                _particle:setPosition(v[2],v[3])
                self.m_nodeBtn:addChild(_particle)
            end
		end
    else
        iconSpr = CCNode:create()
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
	-- self:setScale(0.7)
	-- self.m_nextTime = 0 -- 宝箱显示 刷新时间：半小时 local refreshTime = 60 * 30
    return true
end

function CakeActivityNpcBox:onEnter(  )
	self:onEnterFrame()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
		self:onEnterFrame()
	end, 0.1, false))
end

function CakeActivityNpcBox:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function CakeActivityNpcBox:onTouchBegan( x, y )
	if SceneController:call("isHFViewPortModel") then
		return false
	end

	self.startTouchPt = cc.p(x, y)
	if self.m_nodeBtn and self.m_nodeBtn:isVisible() and self.touchnodeAngel and isTouchInside(self.touchnodeAngel, x ,y) then
		return true
	end

	return false
end

function CakeActivityNpcBox:onTouchEnded( x, y )
	MyPrint("a isTouchInside =========================================")
	-- self.m_nodeBtn:setVisible(false)
    -- self.m_nextTime = LuaController:call("getWorldTime") + refreshTime

	-- 判断点击或者拖动，如果是拖动，则不打开界面
	if (cc.pGetDistance(self.startTouchPt, cc.p(x, y)) <= 10) then
		-- 数据统计

		if self:checkCanOpenActivity() then
			if isCrossServerNow() then
				LuaController:flyHint("", "", getLang("164891"))   --跨服状态,不能开启
				return
			end
			local tblParams = {mainViewId="FourthAnniversaryView", subViewId="-1"}
			Drequire("game.JumpPageController"):jump2CommonPage( tblParams )
		else
			LuaController:flyHint("","",getLang("105801"))
		end
	end
end

function CakeActivityNpcBox:checkCanOpenActivity(  )
    local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
    local openActIndex = FourthAnniversaryData:getOpenActIndex()
    return openActIndex > 0
end

function CakeActivityNpcBox:onEnterFrame(  )
	-- if self.m_nextTime <= LuaController:call("getWorldTime") and not self.m_nodeBtn:isVisible() and self:checkCanOpenActivity() then --1分钟时间
	--     self.m_nodeBtn:setVisible(true)
	-- end
	if not self:checkCanOpenActivity() then
		self.m_nodeBtn:setVisible(false)
	end
end

return CakeActivityNpcBox





