-- 巨龙战役对战信息lua

local AgainstInfoLuaView = class("AgainstInfoLuaView",
	function()
		return PopupBaseView:create()
	end
)

function AgainstInfoLuaView:create()
	local view = AgainstInfoLuaView.new()
	Drequire("game.dragonBattle.S8.AgainstInfoLuaView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function AgainstInfoLuaView:initView()
	CCLoadSprite:doResourceByCommonIndex(7, true)
	CCLoadSprite:doResourceByCommonIndex(205, true)
		
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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

	self:setView()

	return true
end

function AgainstInfoLuaView:setView( )
	local icon = "Allance_flay.png"
	local rank = 1
	local dragonEnemyDict = ActivityController:call("getInstance"):getProperty("dragonEnemy")
	local dragonEnemy = dictToLuaTable(dragonEnemyDict)
	if table.isNilOrEmpty(dragonEnemy) then
		return
	end

	local abbr = dragonEnemy.abbr or ""
	local name = dragonEnemy.name or ""
	local leader = dragonEnemy.leader or ""
	local kingName = dragonEnemy.kingName or ""
	icon = dragonEnemy.icon or ""
	local power = dragonEnemy.fightPower or 0
	local rank = dragonEnemy.rankNum or 0
	local serverId = dragonEnemy.kingId or 0
	local wins = tonumber(dragonEnemy.wins) or 0
	local goodsNum = dragonEnemy.teamProperty or "0"

	local curmember = dragonEnemy.curmember or 0
	local maxmember = dragonEnemy.maxmember or 0
	-- local allianceName = ""
	-- if abbr ~="" then
	-- 	allianceName = string.format( "(%s)", abbr)
	-- end
	-- allianceName = allianceName .. name
	local allianceName = string.format("#%s %s", serverId, abbr)
	self.ui.m_allianceNameTxt:setString(allianceName)
	local leaderStr = getLang("115015",leader)
	self.ui.m_leaderTxt:setString(leaderStr)
	self.ui.m_powerTxt:setString(getLang("140030",CC_ITOA_K(atoi(power))))
	if kingName=="" then 
		kingName = kingName .. "#" .. serverId
	end
	self.ui.m_kingdomTxt:setString(getLang("140031",kingName))
	self.ui.m_memberTxt:setString(getLang("140032",curmember,maxmember))
	self.ui.m_rankTxt:setString(getLang("140023",CC_CMDITOA(rank)))
	local winStr = math.floor(wins*100) .. "%"
	self.ui.m_winTxt:setString(getLang("140033",winStr))
	self.ui.m_nodeGoods:setVisible(atoi(goodsNum) > 0)
	self.ui.m_goodsTxt:setString(CC_CMDITOA(goodsNum))

	self.ui.m_infoTxt:setString(getLang("140021"))
	
	if icon == "" then
		icon = "Allance_flay"
	end
	icon = icon .. ".png"
	self.ui.m_flagNode:removeAllChildren(true);
	local flag = AllianceFlagPar:call("create", icon)
	flag:setScale(0.6)
	self.ui.m_flagNode:addChild(flag)
	
	local rankType = 6
	rankType = ActivityController:call("getInstance"):call("getRankTypeByRank", rank)
	self.ui.m_titleNode:removeAllChildren(true)
	local spr = CCLoadSprite:call("createSprite", string.format("duanwei_%d.png", rankType))
	spr:setScale(0.8)
	self.ui.m_titleNode:addChild(spr)
	
	self:updateTime(0)
end

function AgainstInfoLuaView:updateTime(t)
	local now = getWorldTime()
	local left = ActivityController:call("getInstance"):getProperty("fightBeginTime") - now
	if left > 0 then
		self.ui.m_timeTxt:setString(getLang("140022",CC_SECTOA(left)))
	end
end

function AgainstInfoLuaView:onEnter()
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))   
end

function AgainstInfoLuaView:onExit()
    if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function AgainstInfoLuaView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_clickArea, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function AgainstInfoLuaView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	PopupViewController:call("removePopupView", self)
end

function AgainstInfoLuaView:onCloseButtonClick()
    self:call("closeSelf")
end

return AgainstInfoLuaView