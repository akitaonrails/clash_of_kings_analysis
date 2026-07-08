-- 巨龙战役对战信息lua --1对阵信息/2联盟信息
local DragonBattleS11AgainstInfoView = class("DragonBattleS11AgainstInfoView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleS11AgainstInfoView:create(params)
	local view = DragonBattleS11AgainstInfoView.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11AgainstInfoView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function DragonBattleS11AgainstInfoView:initView(params)
	CCLoadSprite:doResourceByCommonIndex(7, true)
	CCLoadSprite:doResourceByCommonIndex(205, true)
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_face")
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_face2")
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_julongyure_face")
	self.params = params
	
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

	self.infoType = params.infoType or 1 -- 1对阵信息/2联盟信息
	self.championType = params.champion or 1 
	local titleStr = self.infoType == 1 and getLang("140021") or getLang("52525565")
	self.ui.m_infoTxt:setString(titleStr)
	local allianceData = params.allianceInfo 
	local allianceId = allianceData.allianceId or allianceData.uid
	local serverId = allianceData.serverId and allianceData.serverId or allianceData.kingId 
	if self.infoType == 1 then
		local dragonEnemyDict = ActivityController:call("getInstance"):getProperty("dragonEnemy")
		allianceData = dictToLuaTable(dragonEnemyDict)
		self:setView(self.infoType, self.championType, allianceData)
	else
		self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
		if string.isNilOrEmpty(allianceId)==false and string.isNilOrEmpty(serverId)==false then
			self.dbs11Ctrl:reqAllianceInfo(allianceId, atoi(serverId))
		end
	end
	local posY = self.params.showBtn and 0 or -30
	self.ui.m_infoNode:setPositionY(posY)
	return true
end

function DragonBattleS11AgainstInfoView:setView(infoType, championType, allianceData)
	if table.isNilOrEmpty(allianceData) then
		return
	end
	local abbr = allianceData.abbr or ""
	local power = infoType == 1 and allianceData.fightPower or allianceData.basePower -- fightpower
	power = power or 0
	local serverId = infoType == 1 and allianceData.kingId or allianceData.serverId
	self.serverId = atoi(serverId)
	if string.isNilOrEmpty(serverId) then
		return 
	end

	local curmember = infoType == 1 and allianceData.curmember or allianceData.curMember
	local maxmember = infoType == 1 and allianceData.maxmember or allianceData.maxMember
	local allianceName = string.format("#%s %s", serverId, abbr)
	self.ui.m_allianceNameTxt:setString(allianceName)
	self.ui.m_powerTxt:setString(CC_ITOA_K(atoi(power)))
	self.ui.m_memberTxt:setString(string.format("%s/%s",curmember,maxmember))--getLang("140032",curmember,maxmember)
	
	local icon = allianceData.icon or "Allance_flay"
	icon = icon .. ".png"
	self.ui.m_flagNode:removeAllChildren(true);
	local flag = AllianceFlagPar:call("create", icon)
	flag:setScale(0.6)
	self.ui.m_flagNode:addChild(flag)

	if self.championType == 1 then
		local goodsNum = allianceData.teamProperty or "0"
		self.ui.m_goodsTxt:setString(CC_CMDITOA(goodsNum))
		local wins = infoType == 1 and allianceData.wins or (allianceData.groupWinTimes or allianceData.winTimes)
		self.ui.m_winNumTxt:setString(wins)
	end
	self.ui.m_nodeGoods:setVisible(championType==1)
	self.ui.m_nodeWins:setVisible(championType==1)

	if self.params.showBtn then
		self.ui.m_btnLeader:setVisible(true)
		self.ui.m_btnMember:setVisible(true)
		local uid = PlayerInfoController:getUid()
		local myServerId = PlayerInfoController:getSelfServerId()
		if uid == allianceData.learderUid then
			self.ui.m_btnLeader:setEnabled(false)
		end
		if not GlobalData:call("getPlayerInfo"):call("isInSelfServer") or (self.serverId~=-1 and self.serverId~=myServerId) then
			self.ui.m_btnMember:setEnabled(false)
		end
	end
end

function DragonBattleS11AgainstInfoView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_clickArea, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS11AgainstInfoView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	PopupViewController:call("removePopupView", self)
end

function DragonBattleS11AgainstInfoView:onCloseButtonClick()
    self:call("closeSelf")
end

function DragonBattleS11AgainstInfoView:onEnter()
	registerScriptObserver(self, self.getAllianceInfoBack, "MsgDragonBattleAllianceInfoBack")
end

function DragonBattleS11AgainstInfoView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleAllianceInfoBack")
end

function DragonBattleS11AgainstInfoView:getAllianceInfoBack(dict)
	local tbl = dictToLuaTable(dict)
	if table.isNilOrEmpty(tbl) then 
		return
	end
	self.m_info = tbl
	self:setView(self.infoType, self.championType, tbl)
end

function DragonBattleS11AgainstInfoView:onLeaderClick()
	--战场
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if (serverType >= ServerType.SERVER_BATTLE_FIELD) then
		YesNoDialogExp(nil, getLang("138064"), nil, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
		return false
	end
	--跨服
	if (CCCommonUtilsForLua:call("isKuaFuWangZhan")) then
		YesNoDialogExp(nil, getLang("170048"), nil, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
		return false
	end	

	if self.m_info and self.m_info.learderName and self.m_info.learderUid then
		MailController:call("getInstance"):call("openMailDialogViewFirst", self.m_info.learderName, self.m_info.learderUid)
		-- PopupViewController:call("getInstance"):call("removePopupView", self)
	end
end

function DragonBattleS11AgainstInfoView:onMemberClick()
	if not self.m_info then return end
	local playerInfo = GlobalData:call("getPlayerInfo")
	local selfAllianceId = playerInfo:call("getAllianceId")
	local myServerId = PlayerInfoController:getSelfServerId()
	local isApply = selfAllianceId ~= self.m_info.uid
	if myServerId == self.serverId then
		self:call("closeSelf")
		local dict = CCDictionary:create()
	    dict:setObject(CCString:create("AllianceInfoMembersView"), "name")
	    dict:setObject(CCString:create(self.m_info.uid), "allianceId")
	    dict:setObject(CCString:create(tostring(isApply)), "isApply")
	    LuaController:call("openPopViewInLua", dict)
	else
		return
	end	
end

return DragonBattleS11AgainstInfoView