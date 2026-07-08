-- 联盟锦标赛战斗结果
local ConferenceTournamentBattleResultView = class("ConferenceTournamentBattleResultView",
	function()
		return PopupBaseView:create()
	end
)

function ConferenceTournamentBattleResultView:create(params)
	local view = ConferenceTournamentBattleResultView.new()
	Drequire("game.ConferenceTournament.ConferenceTournamentBattleResultView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function ConferenceTournamentBattleResultView:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "CivilizedBusinessGroup_face")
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
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.ctCtrl = require("game.ConferenceTournament.ConferenceTournamentController").getInstance()
	self:setView(params)

	return true
end

function ConferenceTournamentBattleResultView:setView(params)
	if params.type == 1 then
		self.ui.m_titleLabel:setString(getLang("138295"))
		self.ui.m_nodeResult1:setVisible(true)
		self.ui.m_lblResult:setString(string.format("%d-%d", atoi(params.score1), atoi(params.score2)))
		self.dbs8Ctrl:setAllianceFlag(params.icon1, self.ui.m_nodeFlag1, 100)
		self.dbs8Ctrl:setAllianceFlag(params.icon2, self.ui.m_nodeFlag2, 100)
		self.ui.m_camp1:setString(string.format("#%s %s", params.serverId1 or "", params.abbr1 or ""))
		self.ui.m_camp2:setString(string.format("#%s %s", params.serverId2 or "", params.abbr2 or ""))
		if atoi(params.score1) == atoi(params.score2) then
			self.ui.m_lblRdes1:setVisible(params.winIndex == 1)
			self.ui.m_lblRdes2:setVisible(params.winIndex == 2)
		else
			self.ui.m_lblRdes1:setVisible(atoi(params.score1) > atoi(params.score2))
			self.ui.m_lblRdes2:setVisible(atoi(params.score1) < atoi(params.score2))
		end
	else
		self.ui.m_nodeResult2:setVisible(true)
		self.ui.m_titleLabel:setString(getLang("52248390"))
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		local shortName = allianceInfo:getProperty("shortName")
		self.ui.m_lbl2:setString(shortName)
		self.ui.m_lbl1:setString(self.ctCtrl:getBattleRoundDes(params.battleTeamNum))
		if params.isWin then
			self.ui.m_lbl3:setString(getLang("52248391"))
		else
			self.ui.m_lbl3:setString(getLang("52248392"))
		end
		local myAllianceFlag = require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance():getCurrentFlag()
		local flag = AllianceFlagPar:call("create", myAllianceFlag)
		flag = tolua.cast(flag, "cc.Node")
		flag:setScale(120/flag:getContentSize().width)
		self.ui.m_nodeFlag:addChild(flag)
		local sf = utils.getSafeSpriteFrame(string.format("CBG_tiao001.png", "blankFrame.png"))
		if sf then
			self.ui.m_sprHead1:setSpriteFrame(sf)
			self.ui.m_sprHead2:setSpriteFrame(sf)
		end
	end
end

function ConferenceTournamentBattleResultView:onEnter( )
	
end

function ConferenceTournamentBattleResultView:onExit( )
	
end

function ConferenceTournamentBattleResultView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function ConferenceTournamentBattleResultView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function ConferenceTournamentBattleResultView:onClickConfirm()
	self:call("closeSelf")
end

return ConferenceTournamentBattleResultView