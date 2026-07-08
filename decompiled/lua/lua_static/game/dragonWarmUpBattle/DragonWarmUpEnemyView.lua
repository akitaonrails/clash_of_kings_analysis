--对阵信息
local DragonWarmUpEnemyView = class("DragonWarmUpEnemyView",function ( )
    return PopupBaseView:create()
end)


DragonWarmUpEnemyView.__index = DragonWarmUpEnemyView

function DragonWarmUpEnemyView:create()
	local view = DragonWarmUpEnemyView.new()
	Drequire("game.dragonWarmUpBattle.DragonWarmUpEnemyView_ui"):create(view)
	if view:initView() then
		return view
	end
end

function DragonWarmUpEnemyView:initView()
	if self:init(true, 0) then

		self:setHDPanelFlag(true)

		if CCCommonUtilsForLua:isIosAndroidPad() then
			self.ui.nodeccb:setScale(2)
		end

		CCLoadSprite:call("doResourceByCommonIndex", 205, true)
		CCLoadSprite:call("doResourceByCommonIndex", 208, true)

		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local selfAllianceId = playerInfo:call("getAllianceId")
		-- local getMatchInfoCmd = require("game.command.DragonWorldCupMatchInfoCmd").create(selfAllianceId)
		-- getMatchInfoCmd:send()
		-- MyPrint("DragonWarmUpEnemyView scale", self:getScale())

		self.ui.m_infoTxt:setString(getLang("140021"))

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

		return true
	end

	return false
end

function DragonWarmUpEnemyView:onTouchBegan(x, y)
	self.startPoint = ccp(x, y)
	return true
end

function DragonWarmUpEnemyView:onTouchEnded(x, y)
	if ccpDistance(self.startPoint, ccp(x, y)) > 30 then return end

	if not isTouchInside(self.ui.m_clickArea, x, y) then
		PopupViewController:call("removePopupView", self)
	end
end

function DragonWarmUpEnemyView:onEnterFrame()
	if self.matchInfo == nil then return end
	if self.matchInfo.battleBeginTime == nil then return end

	local now = LuaController:call("getTimeStamp")
	local remain = self.matchInfo.battleBeginTime - now
	remain = remain <= 0 and 0 or remain
	if remain == 0 then
		self.ui.m_timeTxt:setString("")
	else
		self.ui.m_timeTxt:setString(getLang("140022", format_time(remain)))
	end
end

function DragonWarmUpEnemyView:scheduleUpdate()
    local function updatefunc(dt) self:onEnterFrame(dt) end 
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function DragonWarmUpEnemyView:unscheduleUpdate()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function DragonWarmUpEnemyView:refreshView()
	self.matchInfo = DragonWarmUpManager:getMatchData()

	local abbr = self.matchInfo.abbr
	local name = self.matchInfo.name
	local leader = self.matchInfo.leader
    local kingName = self.matchInfo.kingName
    local serverId = self.matchInfo.kingId
	local icon = (self.matchInfo.icon == "") and "Allance_flay" or self.matchInfo.icon
	local rank = self.matchInfo.rankNum
	local power = self.matchInfo.fightPower
    local winRate = self.matchInfo.winRate*100
    local curmember = self.matchInfo.curmember
    local maxmember = self.matchInfo.maxmember


    local allianceStr = name .. "(" .. abbr .. ")" 
    if kingName == "" then
        kingName = "#"..serverId
    end
	local kingdomStr = kingName
	local winStr = string.format( "%.f%%",winRate)

    self.ui.m_memberTxt:setString(curmember.."/"..maxmember)
	self.ui.m_allianceNameTxt:setString(name)
	self.ui.m_kingdomTxt:setString(getLang("140031", kingdomStr))

	-- self.ui.m_rankTxt:setString(getLang("140023", CC_CMDITOA(rank)))
	
	self.ui.m_winTxt:setString(getLang("140033", winStr))
	self.ui.m_leaderTxt:setString(getLang("115015", leader))
	self.ui.m_allianceNameTxt:setString(getLang("108596", allianceStr))
	self.ui.m_powerTxt:setString(getLang("105026")..":"..CC_CMDITOA(tonumber(power)))
	local label_width = self.ui.m_powerTxt:getContentSize()
	--爆框换行处理
	if label_width.width >= 240 then
		self.ui.m_powerTxt:setString(getLang("105026")..":")
		local label = cc.Label:create()
		label:setSystemFontSize(20)
		label:setString(CC_CMDITOA(tonumber(power)))
		label:setTag(25)
		label:setAnchorPoint(ccp(0,0.5))
		self.ui.m_powerTxt:getParent():removeChildByTag(25)
		self.ui.m_powerTxt:getParent():addChild(label)
		label:setPosition(ccp(373.4,541.0))
		label:setColor(cc.c3b(236,220,170))		
	end	

	self.ui.m_flagNode:removeAllChildren()

	local flag = AllianceFlagPar:call("create", icon .. ".png")
	flag = tolua.cast(flag, "cc.Node")
	--flag:setScale(0.6)
    self.ui.m_flagNode:addChild(flag)
    local rankPicName = DragonWarmUpManager:getRankFlagPicName(rank)
    if rankPicName ~= "" then
        self.ui.m_titleNode:removeAllChildren()
        local spr = CCLoadSprite:createSprite(rankPicName)
        spr:setScale(0.8)
        self.ui.m_titleNode:addChild(spr)
    end
end

function DragonWarmUpEnemyView:onEnter()
    self:refreshView()
end

function DragonWarmUpEnemyView:onExit()

end

return DragonWarmUpEnemyView