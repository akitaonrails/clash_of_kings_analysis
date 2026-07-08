-- 联盟锦标赛战斗界面
local ConferenceTournamentBattleView = class("ConferenceTournamentBattleView",
	function()
		return PopupBaseView:create()
	end
)
ConferenceTournamentBattleView.__index = ConferenceTournamentBattleView

function ConferenceTournamentBattleView:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "ConferenceTournament_face")
    local view = ConferenceTournamentBattleView.new()
	Drequire("game.ConferenceTournament.ConferenceTournamentBattleView_ui"):create(view, 0)
	if view:initView(data) then
		return view
	else
		return nil
	end
end

function ConferenceTournamentBattleView:initView(data)
	self.ctCtrl = require("game.ConferenceTournament.ConferenceTournamentController").getInstance()
	self:initData(data)

	-- tableview
    local listSize = self.ui.m_nodeTable:getContentSize()
    self.m_tabView = cc.TableView:create(listSize)
    self.m_tabView:setTag(1234)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(function(tview, cell) self:tableCellTouched(tview, cell)           end, cc.TABLECELL_TOUCHED)
    self.m_tabView:registerScriptHandler(function(tview, idx)  return self:cellSizeForTable(tview, idx)     end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(function(tview)       return self:numberOfCellsInTableView(tview)  end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(function(tview, idx)  return self:tableCellAtIndex(tview, idx)     end, cc.TABLECELL_SIZE_AT_INDEX)
	self.ui.m_nodeTable:addChild(self.m_tabView, 1)

	-- blood label
	self.m_lblPlayerHp1 = cc.LabelBMFont:create("", "pve_fnt_boss.fnt")
	self.m_lblPlayerHp1:setScale(0.6)
	self.m_lblPlayerHp1:setPosition(self.ui.m_lblPlayerHp1:getPosition())
	self.ui.m_nodeExt1:addChild(self.m_lblPlayerHp1)

	self.m_lblPlayerHp2 = cc.LabelBMFont:create("", "pve_fnt_boss.fnt")
	self.m_lblPlayerHp2:setScale(0.6)
	self.m_lblPlayerHp2:setPosition(self.ui.m_lblPlayerHp2:getPosition())
	self.ui.m_nodeExt2:addChild(self.m_lblPlayerHp2)

	self:sendCmdGetData()
	return true
end

function ConferenceTournamentBattleView:initData(data)
	self.index = data.index
	self.score1 = atoi(data.score1)
	self.score2 = atoi(data.score2)
	self.winIndex = data.winIndex
	self.winTimes = 0
	self.winSide = 0
	self.speed = 1
	self.nowRound = 1
	self.aniCostTime = self.ctCtrl.battleAniTime
	self.battleData = {}
	self.listData = {}
	self.headPos = {
		ccp(180, 300),
		ccp(460, 300)
	}
	self:setAniData()
end

function ConferenceTournamentBattleView:setAniData()
	self:setParticleAni(self.ui.m_aniParNode1)
	self:setParticleAni(self.ui.m_aniParNode2)
	self:setWinParticleAni(self.ui.m_nodeWinAni1)
	self:setWinParticleAni(self.ui.m_nodeWinAni2)
	self.aniSmoke1 = self:setSpineAni(self.ui.m_aniNode1, 1)
	self.aniSmoke2 = self:setSpineAni(self.ui.m_aniNode2, 1)
	self.aniBrust = self:setSpineAni(self.ui.m_aniNode3, 2)
	self.aniBlast1 = self:setSpineAni(self.ui.m_aniNode1, 3)
	self.aniBlast2 = self:setSpineAni(self.ui.m_aniNode2, 3)
end

function ConferenceTournamentBattleView:setWinParticleAni(parent)
	for i = 0, 2 do
		local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
		parent:addChild(particle)
	end
end

function ConferenceTournamentBattleView:setParticleAni(parent)
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
	local parFile = {"ct_shine_01.plist", "Effect_0126.plist", "Effect_0001.plist"}
	for k=1, #parFile do
		local par = ParticleController:call("createParticleForLua", plistPath..parFile[k])
		if par then 
			parent:addChild(par)
		end
	end
end

function ConferenceTournamentBattleView:setSpineAni(parent, type)
	local json = ""
	local atlas = ""
	local animationObj = nil
	if type == 1 then -- 烟雾 
		json = "ct_tx1_smoke.json"
		atlas = "sk_ct_tx1_smoke.atlas"
	elseif type == 2 then -- 爆点
		json = "ct_tx2_ctburstpoint.json"
		atlas = "sk_ct_tx2_ctburstpoint.atlas"
	elseif type == 3 then -- 爆炸
		json = "ct_tx3_cblast.json"
		atlas = "sk_ct_tx3_cblast.atlas"
	end

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = rootPath .. json
	local atlasFile = rootPath .. atlas
	if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
		animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
		if animationObj then
			animationObj:setToSetupPose()
			-- animationObj:setAnimation(0, "animation", false)
			animationObj:setPosition(0, 0)
			parent:addChild(animationObj)
		end
	end
	return animationObj
end

function ConferenceTournamentBattleView:sendCmdGetData()
	utils.requestServer('allianceTournament.requestOneGame', {{"index",CCInteger:create(self.index)}}, nil, function ( tbl )
			-- dump(tbl, "allianceTournament.requestOneGame", 10)
			self:refreshView(tbl)
	end )
end

function ConferenceTournamentBattleView:refreshView(tbl)
	self.ui.m_lblAbbr1:setString(string.format("#%s %s", tbl.alliance1.serverId or "", tbl.alliance1.abbr or ""))
	self.ui.m_lblAbbr2:setString(string.format("#%s %s", tbl.alliance2.serverId or "", tbl.alliance2.abbr or ""))
	self.ui.m_lblTitle1:setString(self.ctCtrl:getBattleRoundDes(tbl.battleTeamNum))
	self.ui.m_lblOwnNum:setString(self:getOwnNum(tbl))
	self.alliance1 = tbl.alliance1
	self.alliance2 = tbl.alliance2
	self.battleTeamNum = atoi(tbl.battleTeamNum)
	self:generateBattleData(tbl)
	self:setBattleView()
end

function ConferenceTournamentBattleView:setBattleView()
	local now = getTimeStamp()
	if now < self.startTime then -- 比赛开始前
		self:updateLiveStatus(true)
		self:showBattleViewByRound(1)
	else 
		local fightAniEndTime = self.startTime + self.aniCostTime * #self.battleData
		if now < fightAniEndTime then -- 比赛直播中，战斗动画未完成
			self:updateLiveStatus(true)
			self.nowRound = math.floor((now - self.startTime) / self.aniCostTime) + 1
			local delayTime = (now - self.startTime) % self.aniCostTime
			self.endTime = self.endTime + delayTime
		else  -- 比赛直播中，战斗动画完成或者是比赛结束，都是回放
			self:updateLiveStatus(false)
		end
		self:startBattle()
	end
	self:updateTime(1)
end

function ConferenceTournamentBattleView:getOwnNum(tbl)
	local ownNum = 0
	for k, v in ipairs(tbl.playerList1 or {}) do
		v.index = k
		v.abbr = tbl.alliance1.abbr
		v.serverId = tbl.alliance1.serverId
		if v.uid == utils.getSelfUid() then
			ownNum = k 
		end
	end

	for k, v in ipairs(tbl.playerList2 or {}) do 
		v.index = k
		v.abbr = tbl.alliance2.abbr
		v.serverId = tbl.alliance2.serverId
		if v.uid == utils.getSelfUid() then
			ownNum = k 
		end
	end
	self.ui.m_nodeOwnNum:setVisible(ownNum > 0)
	return ownNum
end

function ConferenceTournamentBattleView:generateBattleData(tbl)
	self.startTime = math.floor(tonumber(tbl.startTime) / 1000 or 0)
	self.endTime = math.floor(tonumber(tbl.endTime) / 1000 or 0)
	local playerList1 = tbl.playerList1
	local playerList2 = tbl.playerList2
	for k, v in ipairs(tbl.battleDetail or {}) do
		local perData = {
			playerList1 = clone(playerList1),
			playerList2 = clone(playerList2),
			battleInfo = v,
		}
		table.insert(self.battleData, perData)

		if v.winner == v.uid1 then
			playerList1[1].soldier = atoi(playerList1[1].soldier) - atoi(v.uid1PowerLost)
			table.remove(playerList2, 1)
		else
			playerList2[1].soldier = atoi(playerList2[1].soldier) - atoi(v.uid2PowerLost)
			table.remove(playerList1, 1)
		end
	end
	local lastData = {
		playerList1 = clone(playerList1),
		playerList2 = clone(playerList2),
		battleInfo = {},
	}
	table.insert(self.battleData, lastData)
end

function ConferenceTournamentBattleView:showBattleViewByRound(round, continue)
	local battleData = self.battleData[round]
	if battleData then
		-- 战斗中显示
		self:showPlayerInfo(1, battleData.playerList1[1])
		self:showPlayerInfo(2, battleData.playerList2[1])
		self:mergePlayerList(battleData.playerList1, battleData.playerList2)
		if continue == true then
			self:showAttackAni(battleData)
		end
	end
end

function ConferenceTournamentBattleView:showPlayerInfo(index, data)
	if data then
		self.ui["m_lblNum" .. index]:setString(data.index)
		self.ui["m_lblSodierNum" .. index]:setString(data.soldier)
		self.ui["m_lblPlayerName" .. index]:setString(string.format("(%s)%s", data.abbr, data.name))
	else
		self.ui["m_lblNum" .. index]:setString("")
		self.ui["m_lblSodierNum" .. index]:setString("0")
		self.ui["m_lblPlayerName" .. index]:setString("")
		self["m_lblPlayerHp" .. index]:setString("")
		self["m_lblPlayerHp" .. index]:setString("")
	end
	self:addHead(index, data)
end

function ConferenceTournamentBattleView:mergePlayerList(playerList1, playerList2)
	local maxLen = math.max(#playerList1, #playerList2)
	local mergeTbl = {}
	for k=1, maxLen do
		local temp = {}
		if playerList1[k] and playerList2[k] then
			temp[1] = playerList1[k]
			temp[2] = playerList2[k]
		elseif playerList1[k] then
			temp[1] = playerList1[k]
			temp[2] = {}
		elseif playerList2[k] then
			temp[1] = {}
			temp[2] = playerList2[k]
		end
		table.insert(mergeTbl, temp)
	end
	self.listData = mergeTbl
	self.m_tabView:reloadData()
end

function ConferenceTournamentBattleView:addHead(index, data)
	self.ui["m_player" .. index]:setRotation(0)
	self.ui["m_player" .. index]:stopAllActions()
	self.ui["m_player" .. index]:setPosition(self.headPos[index])
	self["m_lblPlayerHp" .. index]:setPosition(ccp(0, 60))
	self.ui["m_nodeHead" .. index]:removeAllChildren()
	if not table.isNilOrEmpty(data) then
		local info = {}
		info.uid = data.uid
		info.pic = data.pic
		info.picVer = data.picVer
		info.picfraId = data.picfraId
		local pic = info.pic
		if not pic or pic == "0" then
			pic = "g044.png"
		else
			pic = pic .. ".png"
		end
		local picfraId = ""
		if info.picfraId and info.picfraId ~= "" then 
			picfraId = info.picfraId
		end
		self.ui["m_sprHeadFrame" .. index]:setVisible(picfraId == "")
	
		local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, pic, picfraId, 0, 65)
		self.ui["m_nodeHead" .. index]:addChild(head)
	end
end

function ConferenceTournamentBattleView:startBattle()
	self:showBattleViewByRound(self.nowRound, true)
	self.nowRound = self.nowRound + 1
end

function ConferenceTournamentBattleView:showAttackAni(battleData)
	self.ui.m_player1:stopAllActions()
	self.ui.m_player2:stopAllActions()
	self.m_lblPlayerHp1:stopAllActions()
	self.m_lblPlayerHp2:stopAllActions()
	if not table.isNilOrEmpty(battleData.battleInfo) then
		local info = battleData.battleInfo

		-- 头像动画
		local showTime1 = 0.2 / self.speed
		local showTime2 = 0.2 / self.speed
		local attackPreTime = 0.3 / self.speed
		local flyTime = 0.5 / self.speed
		local attackTime = 1.0 / self.speed
		local backTime = 0.5 / self.speed
		local hpReduceTime = 0.7 / self.speed
		local hideTime = 0.6 / self.speed
		local endPos1 = ccp(280, 300)
		local endPos2 = ccp(360, 300)
		local disPos1 = ccp(-100, 400)
		local disPos2 = ccp(740, 400)
		-- 出现
		local show1_1 = self:setShowSmokeAni(showTime1, info.winner == info.uid1, 1)
		local show1_2 = cc.ScaleTo:create(showTime2, 1.0)
		local show2_1 = self:setShowSmokeAni(showTime1, info.winner == info.uid2, 2)
		local show2_2 = cc.ScaleTo:create(showTime2, 1.0)
		-- 进攻移动
		local att_pre1 = cc.MoveTo:create(attackPreTime, ccp(self.headPos[1].x-20, self.headPos[1].y))
		local att_pre2 = cc.MoveTo:create(attackPreTime, ccp(self.headPos[2].x+20, self.headPos[2].y))
		local spw1_1 = self:createMoveAnRotateAni(backTime, endPos1, -40)
		local spw2_1 = self:createMoveAnRotateAni(backTime, endPos2, 40)

		-- 攻击
		local attType, attTime = self:getAttackType(info.pLost1, info.pLost2)
		attackTime = attTime
		local att1 = self:setAttackAniByType(attType, attTime)
		local att2 = self:setAttackAniByType(attType, attTime)
		-- 返回
		local spw1_2 = self:createMoveAnRotateAni(backTime, self.headPos[1], 0)
		local spw2_2 = self:createMoveAnRotateAni(backTime, self.headPos[2], 0)

		-- 血量数字动画
		local cSeq = self:showSoldierNumAni(battleData.playerList1[1].soldier, info.uid1PowerLost, battleData.playerList2[1].soldier, info.uid2PowerLost)
		local spwHp = cc.Spawn:create(cc.DelayTime:create(hpReduceTime), cSeq)
		
		-- 掉血动画
		local hpMovTime = 0.5 / self.speed
		local hpFadeInTime = 0.2 /self.speed
		local hpFadeOutTime = 0.2 /self.speed
		local preTime = showTime1+showTime2+attackPreTime+flyTime+attackTime+backTime
		local hpDly1 = cc.DelayTime:create(preTime)
		local hpDly2 = cc.DelayTime:create(preTime)
	    local hpMov1 = cc.MoveTo:create(hpMovTime, ccp(0, 80))
		local hpMov2 = cc.MoveTo:create(hpMovTime, ccp(0, 80))
		local hpFadeIn1 = cc.FadeIn:create(hpFadeInTime)
		local hpFadeIn2 = cc.FadeIn:create(hpFadeInTime)
		local hpFadeOut1 = cc.FadeOut:create(hpFadeOutTime)
		local hpFadeOut2 = cc.FadeOut:create(hpFadeOutTime)
		local hpCb1 = function ()
			self.m_lblPlayerHp1:setString("-" .. info.uid1PowerLost)
			self.m_lblPlayerHp2:setString("-" .. info.uid2PowerLost)
			self:setWinText(info.winner == info.uid1 and 1 or 2)
		end
		local hpCf1 = cc.CallFunc:create(hpCb1)

		local hpSeq1 = cc.Sequence:create(hpDly1, hpCf1, cc.Spawn:create(hpMov1, hpFadeIn1), hpFadeOut1)
		local hpSeq2 = cc.Sequence:create(hpDly2, cc.Spawn:create(hpMov2, hpFadeIn2), hpFadeOut2)
		self.m_lblPlayerHp1:runAction(hpSeq1)
		self.m_lblPlayerHp2:runAction(hpSeq2)

		-- 隐藏
		hideTime = self.aniCostTime / self.speed - preTime - hpReduceTime
		local hide1 = cc.ScaleTo:create(hideTime, 0)
		local hide2 = cc.ScaleTo:create(hideTime, 0)
		if attType == 2 then -- 碾压击飞
			hide1 = self:createMoveAnRotateAni(hideTime, disPos1, 160, 1)
			hide2 = self:createMoveAnRotateAni(hideTime, disPos2, 160, 1)
		else
			hide1 = self:setHideBlastAni(hideTime, info.winner == info.uid1, 1)
			hide2 = self:setHideBlastAni(hideTime, info.winner == info.uid2, 2)
		end

		local callBack2 = function ()
			self:startBattle()
		end
		local callfunc2 = cc.CallFunc:create(callBack2)

		local actions1 = {}
		local actions2 = {}
		if info.winner == info.uid1 then
			actions1 = {show1_1, show1_2, att_pre1, spw1_1, att1, spw1_2}
			actions2 = {show2_1, show2_2, att_pre2, spw2_1, att2, spw2_2, spwHp, hide2, callfunc2}
		else
			actions1 = {show1_1, show1_2, att_pre1, spw1_1, att1, spw1_2, spwHp, hide1, callfunc2}
			actions2 = {show2_1, show2_2, att_pre2, spw2_1, att2, spw2_2}
		end
		local seq1 = cc.Sequence:create(unpack(actions1))
		local seq2 = cc.Sequence:create(unpack(actions2))
		self.ui.m_player1:runAction(seq1)
		self.ui.m_player2:runAction(seq2)

	else
		self:showBattleResult()
	end
end

function ConferenceTournamentBattleView:createMoveAnRotateAni(time, pos, rotAng, type)
	local mov = cc.MoveTo:create(time, pos)
	local eeo = cc.EaseExponentialIn:create(mov)
	if type == 1 then
		eeo = cc.EaseExponentialOut:create(mov)
	end
	local rot = cc.RotateTo:create(time, rotAng)
	local spw = cc.Spawn:create(eeo, rot)
	return spw
end

-- 血量改变动画
function ConferenceTournamentBattleView:showSoldierNumAni(oN1, deN1, oN2,deN2)
	local circleTime = 10 
	local actionList = {}
	local bN1 = math.floor(deN1/(circleTime+1))
	local fN1 = oN1 - deN1
	local bN2 = math.floor(deN2/(circleTime+1))
	local fN2 = oN2 - deN2
	for k=1, circleTime do
		local callBack = function ()
			local str1 = k == circleTime and fN1 or oN1 - bN1*k
			local str2 = k == circleTime and fN2 or oN2 - bN2*k
			self.ui.m_lblSodierNum1:setString(str1)
			self.ui.m_lblSodierNum2:setString(str2)
		end
		local callfunc = cc.CallFunc:create(callBack)
		table.insert(actionList, callfunc)
		table.insert(actionList, cc.DelayTime:create(0.1/self.speed))
	end
	local seq = cc.Sequence:create(unpack(actionList))
	return seq
end

-- 战斗结果类型
function ConferenceTournamentBattleView:getAttackType(uid1PowerLost, uid2PowerLost)
	local type = 0
	local max = math.max(atoi(uid1PowerLost), atoi(uid2PowerLost))
	local min = math.min(atoi(uid1PowerLost), atoi(uid2PowerLost))
	min = min or 1
	local attTime = 1.0 / self.speed
	if max/min <= 2 then -- 焦灼
		type = 0 
		attTime = 0.8 / self.speed
	elseif max/min > 2 and max/min <=9 then -- 正常
		type = 1
		attTime = 0.5 / self.speed
	else -- 碾压
		type = 2
		attTime = 0.1 / self.speed
	end

	return type, attTime
end

function ConferenceTournamentBattleView:setAttackAniByType(type, attTime)
	local action = nil 
	local cb = function ()
		if self.aniBrust then
			self.aniBrust:setAnimation(0, "animation", false)
		end
	end
	local cf = cc.CallFunc:create(cb)
	if type == 0 or type == 1 then
		action = CCShake:call("create", attTime, 5)
	else
		action = cc.DelayTime:create(attTime)
	end
	return cc.Spawn:create(action, cf)
end

function ConferenceTournamentBattleView:updateTime(t)
	if self.startTime and self.endTime then
		local now = getTimeStamp()
		if now <= self.startTime then
			local leftTime = math.max(0, self.startTime - now)
			self.ui.m_lblTitle2:setString(getLang("140164", CC_SECTOA(leftTime)))
			if leftTime < 10 then
				local sf = utils.getSafeSpriteFrame(string.format("CTF_num_%d.png", leftTime), "blankFrame.png")
				self.ui.m_sprCdTime:setVisible(true)
				if sf then
					self.ui.m_sprCdTime:setSpriteFrame(sf)
				end
				-- 等待CD结束开始战斗
				if leftTime == 0 then
					self.ui.m_sprCdTime:setVisible(false)
					self:startBattle()
				end
			end
		elseif now < self.endTime then
			local leftTime = math.max(self.endTime - now, 0)
			self.ui.m_lblTitle2:setString(getLang("52248387", leftTime))
		else
			self.ui.m_lblTitle2:setString("")
		end
	end
end

function ConferenceTournamentBattleView:setShowSmokeAni(showTime, isWin, index)
	local action = nil
	local show = cc.ScaleTo:create(showTime, 1.3)
	if isWin then
		action = show
	else
		local cb = function ()
			local smokeAni = nil
			if index == 1 then
				smokeAni = self.aniSmoke1
			else
				smokeAni = self.aniSmoke2
			end
			if smokeAni then
				smokeAni:setAnimation(0, "animation", false)
			end
		end
		local cf = cc.CallFunc:create(cb)
		action = cc.Spawn:create(show, cf)
	end
	return action
end

function ConferenceTournamentBattleView:setHideBlastAni(hideTime, isWin, index)
	local action = nil
	local hide = cc.ScaleTo:create(hideTime, 0)
	if isWin then
		action = hide
	else
		local cb = function ()
			local blastAni = nil
			if index == 1 then
				blastAni = self.aniBlast1
			else
				blastAni = self.aniBlast2
			end
			if blastAni then
				blastAni:setAnimation(0, "animation", false)
			end
		end
		local cf = cc.CallFunc:create(cb)
		action = cc.Spawn:create(hide, cf)
	end
	return action
end

function ConferenceTournamentBattleView:updateLiveStatus(isLive)
	self.ui.m_nodeLive:setVisible(isLive)
	self.ui.m_nodeVideo:setVisible(not isLive)
	self.ui.m_nodeLiveBtn:setVisible(isLive)
	self.ui.m_nodeVideoBtn:setVisible(not isLive)
end

function ConferenceTournamentBattleView:showBattleResult()
	local params = {}
	if self.ctCtrl:getSelfAllianceId() == self.alliance1.allianceId
	or self.ctCtrl:getSelfAllianceId() == self.alliance2.allianceId then
		local isWin = false
		if atoi(self.score1) == atoi(self.score2) then
			isWin = (self.ctCtrl:getSelfAllianceId() == self.alliance1.allianceId 
						and self.winIndex == 1)
					or (self.ctCtrl:getSelfAllianceId() == self.alliance2.allianceId 
						and self.winIndex == 2)
		else
			isWin = (self.ctCtrl:getSelfAllianceId() == self.alliance1.allianceId 
						and atoi(self.score1) > atoi(self.score2))
					or (self.ctCtrl:getSelfAllianceId() == self.alliance2.allianceId 
						and atoi(self.score1) < atoi(self.score2))
		end
		params = {
			type = 2,
			battleTeamNum = self.battleTeamNum,
			isWin = isWin,
		}
	else
		params = {
			type = 1,
			score1 = self.score1,
			score2 = self.score2,
			icon1 = self.alliance1.icon,
			icon2 = self.alliance2.icon,
			serverId1 = self.alliance1.serverId,
			serverId2 = self.alliance2.serverId,
			abbr1 = self.alliance1.abbr,
			abbr2 = self.alliance2.abbr,
			winIndex = self.winIndex,
		}
	end

	self.ui.m_aniParNode1:setVisible(self.score1 > self.score2)
	self.ui.m_aniParNode2:setVisible(self.score1 < self.score2)

	local view = Drequire("game.ConferenceTournament.ConferenceTournamentBattleResultView"):create(params)
	PopupViewController:addPopupView(view)
end

function ConferenceTournamentBattleView:setWinText(winSide)
	self.winTimes = self.winSide == winSide and self.winTimes + 1 or 1
	self.winSide = winSide
	local str = self.winTimes == 1 and getLang("52248379") or getLang("52248415", self.winTimes)
	self.ui.m_lblWinTips1:setString(winSide == 1 and str or "")
	self.ui.m_lblWinTips2:setString(winSide == 2 and str or "")
	self.ui.m_nodeWinAni1:setVisible(winSide == 1)
	self.ui.m_nodeWinAni2:setVisible(winSide == 2)
end

function ConferenceTournamentBattleView:onEnter()
	UIComponent:call("showPopupView", 1)
    local function update(dt) self:updateTime(dt) end
	self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function ConferenceTournamentBattleView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function ConferenceTournamentBattleView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function ConferenceTournamentBattleView:onTipBtnClick()
	
end

function ConferenceTournamentBattleView:onClickBattleReport(pSender, event)
	local view = Drequire("game.ConferenceTournament.ConferenceTournamentReportListView"):create(self.index)
	PopupViewController:addPopupInView(view)
end

function ConferenceTournamentBattleView:onClickStart(pSender, event)
	self.ui.m_btnStart:setVisible(false)
	self.ui.m_btnPause:setVisible(true)
	self.aniCostTime = self.ctCtrl.battleAniTime
	self.speed = 1
end

function ConferenceTournamentBattleView:onClickPause(pSender, event)
	self.ui.m_btnStart:setVisible(true)
	self.ui.m_btnPause:setVisible(false)
	self.aniCostTime = 10000000
end

function ConferenceTournamentBattleView:onClickAccelerate(pSender, event)
	self.speed = self.speed == 1 and 2 or 1
	self.ui.m_sprAccelerate:setVisible(self.speed == 2)
end

-- TableView
function ConferenceTournamentBattleView:cellSizeForTable(tview, idx)
	if idx == 0 then
		return 640, 100
	else
		return 640, 44
	end
end

function ConferenceTournamentBattleView:tableCellAtIndex(tview, idx)
    if idx >= #self.listData then
        return nil
    end
    
    local cell = tview:dequeueCell()
    if idx < #self.listData then
        local data = self.listData[idx+1]
        if cell then
            cell:refreshCell(data, idx + 1)
        else
            cell = Drequire("game.ConferenceTournament.ConferenceTournamentBattleCell"):create(data, idx + 1)
        end
    end
    return cell
end

function ConferenceTournamentBattleView:tableCellTouched(tview, cell)
    
end

function ConferenceTournamentBattleView:numberOfCellsInTableView(tview)
    return #self.listData
end

return ConferenceTournamentBattleView
