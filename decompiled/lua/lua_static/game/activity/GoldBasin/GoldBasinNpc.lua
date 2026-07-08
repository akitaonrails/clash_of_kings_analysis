local GoldBasinNpc = class("GoldBasinNpc", cc.Layer)
local refreshTime = 60 * 30

function GoldBasinNpc:ctor()
	-- cclog("GoldBasinNpc:ctor()")
	self.ctl = require("game.activity.GoldBasin.GoldBasinController").getInstance()
	self:initView()
end

function GoldBasinNpc:initView()
	CCLoadSprite:doResourceByCommonIndex(7, true)
	self.touchnodeAngel = cc.Node:create()
	local ts = cc.size(65, 120)
    self.touchnodeAngel:setAnchorPoint(0.5, 0.5)
    self.touchnodeAngel:setContentSize(ts)
    self.touchnodeAngel:setPosition(cc.p(0,ts.height/2))
    self.m_retry_cnt = 3
    self.m_nextTime = 0 -- 宝箱显示 刷新时间：半小时 local refreshTime = 60 * 30
    self.m_id = self.ctl:getActId()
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
			-- self:onTouchMoved(x,y)
		else
			self:onTouchEnded(x, y)
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
	self:showBox(true)

	self:setLocalZOrder(2000)
	self:updateUI()
	self:setAnchorPoint(0, 0)
	self:setContentSize(cc.size(0, 0))
	return true
end

function GoldBasinNpc:onEnter()
	self:onEnterFrame()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
		if not tolua.isnull(self) then
			self:onEnterFrame()
		end
	end, 1, false))
end

function GoldBasinNpc:onExit()
	if self.entry  then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
end

function GoldBasinNpc:updateUI()
	CCLoadSprite:call("loadDynamicResourceByName", "GoldBasinNpc_face")
	local _icon = self:createFlagSpine()

	if not _icon and self.m_retry_cnt > 0 then
		self.m_retry_cnt = self.m_retry_cnt - 1
		self:runAction(utils.getDelayAction(5,function (  )
			self:updateUI()
		end))
		return
	end

	if not _icon then
		self:setVisible(false)
		return
	end

	self:setVisible(true)
	self.m_nodeRoot:removeAllChildren()
	local _npcData = self.ctl:getNpcData()
	
	--骨骼动画
	_icon:setPosition(cc.p(0, 0))
	self.m_nodeRoot:addChild(_icon)
	self.m_iconNode = _icon

	self:setPosition(cc.p( _npcData.x, _npcData.y))
end

function GoldBasinNpc:showBox( isShow )
	local dySize = isShow and cc.size(65, 200) or cc.size(65, 120)
	self.touchnodeAngel:setContentSize(dySize)
	self.touchnodeAngel:setPosition(cc.p(0,dySize.height/2))
	self.touchnodeAngel:removeAllChildren()

	local boxBg = self.m_boxImage
	if isShow then
		if not boxBg then
			boxBg = self:getBox()
			self.m_boxImage = boxBg
			self:addChild(boxBg)
		end
		boxBg:setVisible(true)
	else
		if boxBg then
			boxBg:setVisible(false)
		end
	end
end

function GoldBasinNpc:onTouchBegan(x, y)
	self.startTouchPt = cc.p(x, y)
	if  self:isVisible() and self.touchnodeAngel then
		if isTouchInside(self.touchnodeAngel, x ,y) then
			self.m_touchType = 1
			return true
		end
	end

	return false
end

function GoldBasinNpc:onTouchEnded(x, y)
	self:showBox(false)
    self.m_nextTime = LuaController:call("getWorldTime") + refreshTime
	-- 判断点击或者拖动，如果是拖动，则不打开界面
	if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) <= 10 then
		if isCrossServerNow() then
			LuaController:flyHint("", "", getLang("164891"))   --跨服状态,不能开启
		else
			-- self.ctl:requestBowlInfo()
			ActivityController.getInstance():shouActUIById(self.m_id)
		end
		
	end
end

function GoldBasinNpc:onTouchMoved( x,y )
	if self.m_touchType == 1 then
		local dc = cc.pSub(cc.p(x,y),self.startTouchPt)
		if math.abs(dc.x) > math.abs(dc.y) then
			self:setPositionX(self:getPositionX() + dc.x)
		else
			self:setPositionY(self:getPositionY() + dc.y)
		end
		local nowx,nowy = self:getPosition()
		-- cclog("GoldBasinNpc nowx,nowy %s,%s",nowx,nowy)
	end
end

function GoldBasinNpc:createFlagSpine( )
	local skinname,actname = "GoldBasinNpc_face","dj"
	-- flag_cfg.iconId,flag_cfg.skinname,flag_cfg.actname
	if not skinname or not actname then
		-- cclog("createFlagSpine,return")
		return
	end

	local fileUtils = cc.FileUtils:getInstance()
	local wpath = fileUtils:getWritablePath()
	local dpath = wpath .. "dresource/"

	local json = string.format("%sskinparticle/%s.json",dpath,skinname)
	local atlas = string.format("%ssk_%s.atlas",dpath,skinname)
	-- cclog("flag spine file %s",json)
	if fileUtils:isFileExist(json) and fileUtils:isFileExist(atlas) then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, actname, true) --初始状态都是待机
			return animationObj
		end
	else
		-- cclog("no flag spine file %s",skinname)
	end
end

function GoldBasinNpc:checkCanOpenActivity(  )
	local endTime = self.m_endTime
	if not endTime then
		local obj = ActivityController:call("getInstance"):call("getActObj", self.m_id)
		endTime = obj and obj:getProperty("endTime")
		self.m_endTime = endTime
	end
	return endTime and LuaController:call("getWorldTime") < endTime
end


function GoldBasinNpc:onEnterFrame(  )
	if self.m_nextTime <= LuaController:call("getWorldTime") and not self.m_boxImage:isVisible() and self:checkCanOpenActivity() then --1分钟时间
	    self.m_boxImage:setVisible(true)
	else
		
	end

	self:setVisible(self:checkCanOpenActivity())
end

function GoldBasinNpc:getBox(  )
	local boxBg = CCLoadSprite:call("createSprite", "but_03.png")
    boxBg:setAnchorPoint(cc.p(0.5, 0))
    boxBg:setPositionY(125)
    boxBg:setScale(1)

    local iconName = "daily_shortmen.png"
    local iconSpr = CCLoadSprite:createSprite(iconName)
    if iconSpr then
    	iconSpr:setPosition(cc.p( boxBg:getContentSize().width/2 , boxBg:getContentSize().height/2))
    	boxBg:addChild(iconSpr,10)
    	iconSpr:setScale(0.5)
    end

    return boxBg
end

return GoldBasinNpc