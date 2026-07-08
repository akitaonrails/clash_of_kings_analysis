-- 纷争战场战斗部分控制类
local FactionController = class("FactionController")
local _FactionController_ = _FactionController_ or nil

 --671965=休息阶段
local factionStepsName = {
	[0] = "671965",	-- 关闭阶段
	[1] = "671965",	-- 准备阶段
	[2] = "671961",	-- 宣战阶段
	[3] = "671962",	-- 公示阶段
	[4] = "671963",	-- 纷争阶段
	[5] = "671964",	-- 结算阶段
	[6] = "52248048",	-- 冲刺阶段
	[7] = "52248049",	-- 兑换阶段
}

local kingdomStateName = {
	["0"] = "52248041", 	-- =独立
	["1"] = "52248042", 	-- =附属
	["2"] = "52248043", 	-- =争霸
	["3"] = "52248256", 	-- =带合服
}

local ClashCivIcons = {
    "avatar_zhanshi_GreatWall1_face.png",
    "avatar_zhanshi_Pyramid1_face.png",
    "avatar_zhanshi_Arena1_face.png",
    "avatar_zhanshi_Atlantis_face.png"
}

function FactionController.getInstance()
    if not _FactionController_ then
        _FactionController_ = FactionController.new()
		guiCommonGlobal.controllerAutoPurge(_FactionController_)
    end
    return _FactionController_
end

function FactionController.setNil()
	_FactionController_ = nil
end



function FactionController:ctor()
	self.m_refreshMassDataKey = "faction_mass_data_back"
	self.m_refreshClashDataKey = "faction_clash_data_back"
	self.m_refreshClashPoint = "refresh_faction_clash_point"		-- 刷新地图上点信息
	self.m_refreshKingdomDataKey = "faction_kingdom_data_back"
	self.m_refreshServerFightInfoKey = "faction_server_fight_info"
	self.m_refreshDeclareInfoKey = "faction_declare_data_back"
	self.m_refreshMassIconShowKey = "refresh_mass_icon_show_key"
	self.m_refreshPresentInfoKey = "faction_refresh_present_info_key"
	self.m_refreshPresentDetailKey = "faction_refresh_present_detail_key"
	self.m_refreshClashKingRewardKey = "faction_clash_king_reward_key"
	self.m_refreshClashKingdomInfoKey = "faction_clashKingdom_info_key"
	self.m_onFactionDonateArmyKey = "faction_donate_army_key"
	self.m_pointList = {}
	self.m_refreshTime = 0
	self.m_presentInfo = {}
	self.m_viewBuffId = "6727"
	self.m_presentDetail = {}
	self.m_goodsTbl = {}
end


function FactionController:purge()
	self.m_massData = nil
	_FactionController_ = nil
	self.m_refreshTime = 0
	self.m_showMassIcon =  nil
	DataController.TimeEventController:removeTimeListener(self.m_refreshClashDataKey)
	DataController.TimeEventController:removeTimeListener("faction_screen_alarm")
	self.m_overviewData = nil
	self.m_presentInfo = nil
	self.m_presentDetail = nil
	self.m_clashKingRewardGet = nil
	self.m_goodsTbl = nil
	self.m_bannerTbl = nil
	self.m_donateLv = nil
	self.m_alreadyDonate = nil
end

function FactionController:isFactionOpen()

    if CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom") and self.factionCurTurn and self.factionCurTurn > 0 then
		local serverType = GlobalData:call("shared"):getProperty("serverType")
        return serverType == ServerType.SERVER_NORMAL
            or serverType == ServerType.SERVER_TEST
    else
        return false
    end
end

function FactionController:isViewOpen()

	return CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom") and self.factionCurTurn and self.factionCurTurn > 0
end


function FactionController:isS3Open()
	return CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_S3")
end

function FactionController:getFlagsData() --联盟旗帜
    

	if   not  self.factionFlags then 
		self.factionFlags = {}
		local _xmlData = CCCommonUtilsForLua:getGroupByKey("clash_kingdom_banner")

		for _,v in pairs(_xmlData) do 
           
			self.factionFlags[v.id] = v
		end 
	end 
	
    return self.factionFlags
end 

function FactionController:getFlagsConds() --联盟旗帜条件
    

	if   not  self.factionFlagsConds then 
         
		self.factionFlagsConds = {}
		local _xmlData = CCCommonUtilsForLua:getGroupByKey("clash_kingdom_banner_un_cond")

		for _,v in pairs(_xmlData) do 
           
			self.factionFlagsConds[v.id] = v
		end 
	end 
	
    return self.factionFlagsConds
end 

function FactionController:getFlagSpriteName(avatar) --联盟旗帜条件
    

	 local index = tonumber(avatar)

	 if index and index <= 6 then 
		  
		return "NewWorld_"..index..".png"
	 end 
	 
     local  flagMap = self:getFlagsData()
	  
	 local  flagInfo  =  flagMap[tostring(avatar)]
	 
	 if not flagInfo then return  "NewWorld_1.png" end 
     
	 if not flagInfo.icon then return  "NewWorld_1.png" end 


	 return flagInfo.icon == "" and  "NewWorld_1.png" or flagInfo.icon..".png"
end 


function FactionController:initData(dict)
	local faction = dict:objectForKey("factionInfo")
	local ccud = cc.UserDefault:getInstance()
    if faction then
		local tbl = dictToLuaTable(faction)
		self.factionNum = atoi(tbl.faction)
		self.factionList = tbl.factionList
		self.factionStartTime = tonumber(tbl.startTime or 0) / 1000
		self.factionEndTime = tonumber(tbl.endTime or 0) / 1000
		self.factionCurTurn = atoi(tbl.turn)
		self.factionMaxTurn = atoi(tbl.turnMax)
		if self.factionCurTurn > self.factionMaxTurn then
			self.factionCurTurn = self.factionMaxTurn
		end
		if self.factionCurTurn == 1 then
			for k, v in pairs (self:getAdventureConfigs()) do
				local savekey = "Adventure_"..utils.getSelfUid().."_".. k
				ccud:setBoolForKey(savekey,false)
				ccud:flush()
			end
		end
		local state = tonumber(tbl.state)		-- 0.领导国、1.隶属国、2.反叛国
		if state == 2 then
			self.factionNum = tbl.serveId and tonumber(tbl.serveId) or PlayerInfoController:getSelfServerId()
		end
		local playerInfo = GlobalData:call("getPlayerInfo")
		playerInfo:setProperty("factionNum", self.factionNum)

		self.factionFightTime = {}
		self.maxMember = 100
		if tbl.factionFight then
			local rallyTime = tbl.factionFight.waitTime or "5;15;30;60"
			local temp = string.split(rallyTime, ";")
			if #temp == 4 then
				for i = 1, 4 do
					self.factionFightTime[i] = tonumber(temp[i])
				end
			else
				self.factionFightTime = {5, 15, 30, 60}
			end
			self.maxMember = atoi(tbl.factionFight.maxMember)
		end
    end
	local alreadyDonate = dict:valueForKey("alreadyDonate"):getCString()
	if alreadyDonate and alreadyDonate ~= '' then
		self.m_alreadyDonate = alreadyDonate
	end
end

function FactionController:fireEvent(newKey, dict)
	if newKey == "showMassView" then
		local tbl = dictToLuaTable(dict)
		self:showMassView(tbl)
	elseif newKey == "getFactionState" then
		local curFactionState = self:getFactionState()
		dict:setObject(CCInteger:create(curFactionState), "curFactionState")
	elseif newKey == "getClashTeleportState" then
		local info = self:getFactionKingdomInfoData()
		local curState = atoi(info.state)
		if curState == FACTION_STATE.FIGHTING_STATE then
			local tbl = dictToLuaTable(dict)
			local teleportState = 0
			local goServerId = tbl.goServerId
			if goServerId ~= PlayerInfoController:getSelfServerId() then
				if isCrossServerNow() then
					if goServerId == utils.getSelfServerId() then
						teleportState = 8
					else
						teleportState = 9
					end
				elseif self:checkTeleportServer(goServerId) then
					teleportState = 7
				end
			end
			dict:setObject(CCInteger:create(teleportState), "teleportState")
		end
	elseif newKey == "getMailContent" then
        local content = dict:valueForKey("content"):getCString()
        local afterContent = self:getMailContent(content)
		dict:setObject(CCString:create(afterContent), "afterContent")
	elseif newKey == "reqMinmapData" then
		local curFactionState = self:getFactionState()
		if curFactionState == FACTION_STATE.ANNOUNCING_STATE 
		and CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_resource") then
			self:reqMinmapData()
		end
	elseif newKey == "checkSameFaction" then
		local serverId = atoi(dict:valueForKey("serverId"):getCString())
		local sameFaction = self:checkSameFaction(serverId)
		dict:setObject(CCBool:create(sameFaction), "sameFaction")
	elseif newKey == "getFactionDonate" then
		dict:setObject(CCString:create(self.m_alreadyDonate or ''), "alreadyDonate")
	elseif newKey == "checkAtkSameFactionCastle" then
		local hasEffect = self:checkAtkSameFactionCastle(dict)
		dict:setObject(CCBool:create(hasEffect), "curHasEffect")
	elseif newKey == "checkProtectCoverEft" then 
		local hasEffect = self:checkCurHasEffectByParams(dict, "6957")
		dict:setObject(CCBool:create(hasEffect), "curHasEffect")
	elseif newKey == "checkUnableAddSpeedEft" then 
		local hasEffect = self:checkCurHasEffectByParams(dict, "6959")
		dict:setObject(CCBool:create(hasEffect), "curHasEffect")
	end
end

function FactionController:checkSameFaction(serverId)
	local curFactionState = self:getFactionState()
	if curFactionState == FACTION_STATE.FIGHTING_STATE then
		local serverInfo = self:serverDataById(serverId)
		if serverInfo then
			local belong = atoi(serverInfo.belong)
			-- state为2时为反叛
			if belong == self.factionNum and serverInfo.state ~= '2' then
				return true
			end
		end
	end
	return false
end

function FactionController:serverDataById(serverId)
    
	local serverMapData = require("game.NewWorld.NewWorldMapMgr"):getInstance():getServerList()

	for k,group in pairs(serverMapData) do 
      
		if group[serverId] then 
			return group[serverId]
		end 
	     
	end 
	
	return nil 

end 
function FactionController:checkTeleportServer(goServerId)
	local mainCityLv = FunBuildController:call("getMainCityLv")
	if mainCityLv <= _limit_cross_server then
		-- 小于5级走通用迁服逻辑
		return false
	end
	local info = self:getFactionKingdomInfoData()
	if not table.isNilOrEmpty(info) then
		if self:findDataByServerId(info.fightObj.fightArr, goServerId)
		or self:findDataByServerId(info.fightObj.defenceArr, goServerId)
		or info.kingdomInfo.serverId == goServerId then
			return true
		end
	end
	return false
end

function FactionController:findDataByServerId(arrData, goServerId)
	if not table.isNilOrEmpty(arrData) then
		local serverData = table.find(arrData, function(cur)
			return atoi(cur.serverId) == goServerId
		end)
		if serverData then
			return true
		end
	end
	return false
end

---------------------Strat 协议：faction.team.ls  获取集结相关信息
function FactionController:reqSeverFactionMassInfo()
	utils.requestServer( 'faction.team.ls', 
		{}, nil, function ( tbl )
		self:parseMassData(tbl)
	end )
end

function FactionController:getFactionMassInfoData()
	return self.m_massData or {}
end

function FactionController:parseMassData(data)
	self.m_massData = {}
	local list = data.list
	local AllianceTeamInfoLua = Drequire("game.NewWorld.AllianceTeamInfoLua")
	for i, info in pairs(data.list or {}) do
		self.m_massData[#self.m_massData + 1] = AllianceTeamInfoLua.new(info)
	end
	for i, info in pairs(data.helplist or {}) do
		self.m_massData[#self.m_massData + 1] = AllianceTeamInfoLua.new(info)
	end
	gNotifierCenter:trigger(self.m_refreshMassDataKey)
end

---------------------Strat 协议 clashCivilization.listInfo 获取古迹相关信息
function FactionController:reqSerClashCivilizationInfo(point)
	local params = {}
	local cmd = 'clashCivilization.listInfo'
	if point ~= nil then
		cmd = 'clashCivilization.info'
		params[1] = {"pointId",CCInteger:create(point)}
	end
	utils.requestServer( cmd, 
		params, nil, function ( tbl )
		self:parseClashData(tbl)
	end )
end

function FactionController:getClashData()
	return self.m_clashData
end

function FactionController:parseClashData(tbl)
	self.m_clashData = tbl.list
	local pointList = {}
	for i, clash in pairs(self.m_clashData) do
		clash.state = tonumber(clash.state) or 0
		clash.endTime = (tonumber(clash.endTime) or 0) / 1000 
		clash.maxDefence = tonumber(clash.maxDefence) or 0
		clash.curDefence = tonumber(clash.curDefence) or 0
		clash.fortuneAddDefence = tonumber(clash.fortuneAddDefence) or 0
		clash.pointId = tonumber(clash.pointId) or 0
		clash.clashIndex = tonumber(clash.clashIndex) or 1
		clash.crashEndTime = (tonumber(clash.crashEndTime) or 0) / 1000 
		clash.targetId = (tonumber(clash.targetId) or 0) / 1000 
		clash.nextFightTime = (tonumber(clash.nextFightTime) or 0) / 1000		
		pointList[clash.pointId] = clash.clashIndex
	end
	self.m_pointList = pointList

	gNotifierCenter:trigger(self.m_refreshClashDataKey)
end

---------------------Strat clashKingdom.clash.info 纷争战场界面
-- selfScore代表王国势力值
function FactionController:reqSerClashKingdomInfo()
	local cmd = 'clashKingdom.clash.info'
	local params = {}
	utils.requestServer( cmd, 
		params, nil, function ( tbl )
		self:parseKingdomData(tbl)
	end )
end

function FactionController:getFactionKingdomInfoData()
	return self.m_kingdomInfo or {}
end

function FactionController:parseKingdomData(tbl)
	self.m_kingdomInfo = tbl
	self.mainGroup =  tbl.mainGroup
	self.fightRebel = tbl.fightRebel
	self.factionCurTurn = atoi(tbl.kingdomInfo.curTurn)
	self.factionMaxTurn = atoi(tbl.kingdomInfo.maxTurn)
	if self.factionCurTurn > self.factionMaxTurn then
		self.factionCurTurn = self.factionMaxTurn
	end
	
	gNotifierCenter:trigger(self.m_refreshClashDataKey)
	local endTime = tonumber(tbl.endTime or 0) / 1000
	if endTime > 0 and self.m_refreshTime ~= endTime then
		local function refreshKingdomInfo()
			self:reqSerClashKingdomInfo()
		end
		-- 到时间+5秒后，重新刷新一下数据，仅请求一次。
		DataController.TimeEventController:addTimeListener({
			key = self.m_refreshClashDataKey,
			time = endTime + 5,
			_callBack = refreshKingdomInfo,
		})
		self.m_refreshTime = endTime
	end
	self:tryGetWorldMapData()
end
---------------------Strat clashKingdom.match.leader.choose 宣战阶段领导国宣战
-- 选择宣战国
function FactionController:reqSerMatchLeaderChoose(arr, fromMap)
	local cmd = 'clashKingdom.match.leader.choose'
	local params = {{"fightServer", arr}}
	if fromMap ~= nil then
		params = {{"fightServer", arr},{"miniMap", CCInteger:create(fromMap)}}
	end
	utils.requestServer( cmd, 
		params, nil, function ( tbl )
		self:parseMatchLeaderChoose(tbl)
	end )
end

function FactionController:parseMatchLeaderChoose(tbl)
	if tbl.success == "1" then
		local info = self.m_kingdomInfo.matchLeaderObj
		table.append(info.declareInfoArr, info.fightInfoArr)
		info.fightInfoArr = {}
		local temp = {}
		for i, key in pairs(tbl.infoDic.fightServer) do
			temp[tostring(key)] = true
		end
		local allTbl = info.declareInfoArr
		info.declareInfoArr = {}
		for i, data in pairs(allTbl) do
			if temp[data.serverId] then
				info.fightInfoArr[#info.fightInfoArr + 1] = data
			else
				info.declareInfoArr[#info.declareInfoArr + 1] = data
			end
		end
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52248073"))
	end
	gNotifierCenter:trigger(self.m_refreshDeclareInfoKey)
end
---------------------Strat clashKingdom.match.leader.choose.info
-- 宣战国列表信息
function FactionController:reqSerMatchLeaderChooseInfo()
	local cmd = 'clashKingdom.match.leader.choose.info'
	utils.requestServer( cmd, nil, nil, function ( tbl )
		if self.m_kingdomInfo and self.m_kingdomInfo.matchLeaderObj then
			local matchLeaderObj = self.m_kingdomInfo.matchLeaderObj
			matchLeaderObj.declareInfoArr = tbl.declareInfoArr
			matchLeaderObj.fightInfoArr = tbl.fightInfoArr
		end
		gNotifierCenter:trigger(self.m_refreshDeclareInfoKey)
	end )
end
---------------------Strat 选择势力标志clashKingdom.change.kingdom.avatar   更换王国icon
function FactionController:reqChangeKingdomAvatar(id)
	local cmd = 'ckd_banner.setUp'
	local params = {{"bannerId", CCString:create(id)}}
	utils.requestServer( cmd, 
		params, nil, function ( tbl )
		self:parseChangeKingdomAvatar(tbl.bannerObj)
		self:reqKingdomAvatarData()
	end )
end


function FactionController:reqKingdomAvatarData() --请求联盟数据 

	if isCrossServerNow() then  return end 
	local cmd = 'ckd_banner.getData'
	local params = {}
	utils.requestServer( cmd, 
		params, nil, function ( tbl )
			self.m_frogsArr =  tbl.banners
			gNotifierCenter:trigger("FactionFlag_update",tbl) --购买记录
	end )
end


function FactionController:parseChangeKingdomAvatar(tbl)
	
		local curInfo = self:getFactionKingdomInfoData()
		curInfo.kingdomInfo.avatar = tbl.bannerId
	
	    gNotifierCenter:trigger(self.m_refreshClashDataKey)
		gNotifierCenter:trigger("FactionFlag_setEnd")
end
---------------------Strat clashKingdom.match.belong.choose 宣战阶段附属国国王决断
function FactionController:reqMatchBelongChoose(index)
	local cmd = 'clashKingdom.match.belong.choose'
	local params = {{"choose", CCInteger:create(index)}}
	utils.requestServer( cmd, 
		params, nil, function ( tbl )
		self:parseMatchBelongChoose(tbl)
	end )
end

function FactionController:parseMatchBelongChoose(tbl)
	if tbl.success == "1" then
		local curInfo = self:getFactionKingdomInfoData()
		curInfo.matchBelongObj.kingChoose = tbl.infoDic.choose
	end
	gNotifierCenter:trigger(self.m_refreshKingdomDataKey)
end
---------------------Strat  clashKingdom.match.belong.vote 宣战阶段附属国投票
function FactionController:reqMatchBelongVote(index)
	local cmd = 'clashKingdom.match.belong.vote'
	local params = {{"vote", CCInteger:create(index)}}
	utils.requestServer( cmd, 
		params, nil, function ( tbl )
		self:parseMatchBelongVote(tbl)
	end )
end

function FactionController:parseMatchBelongVote(tbl)
	if tbl.infoDic.vote and tbl.infoDic.vote ~= "0" then
		local curInfo = self:getFactionKingdomInfoData()
		curInfo.matchBelongObj.userChoose = tbl.infoDic.vote
		curInfo.matchBelongObj.loyalRate = tbl.loyalRate
		curInfo.matchBelongObj.rebelRate = tbl.rebelRate
	end
	gNotifierCenter:trigger(self.m_refreshKingdomDataKey)
end
---------------------Strat  clashKingdom.get.server.fight.info  交战国列表战斗数据
function FactionController:reqServerFightInfo(index)  
	local cmd = 'clashKingdom.get.server.fight.info'
    self.requestServerId = index
	local params = {{"serverId", CCInteger:create(index)}}
	utils.requestServer( cmd, params, nil, function ( tbl )
		gNotifierCenter:trigger(self.m_refreshServerFightInfoKey, tbl)
	end )
end
---------------------Strat  clashKingdom.present.info     纷争之主分配奖励信息
function FactionController:reqPresentInfo(groupId)  
	local cmd = 'clashKingdom.present.info'
	local params = {{"groupId", CCInteger:create(tonumber(groupId))}}
	utils.requestServer( cmd, params, nil, function ( tbl )
		self:parsePresentInfo(tbl)
	end )
end

function FactionController:parsePresentInfo(tbl)
	if tbl and tbl.presentArray then
		table.sort(tbl.presentArray, function(a,b)
			return atoi(a.presentId) < atoi(b.presentId)
		end)
	end

	self.m_presentInfo[tostring(tbl.infoDic.groupId)] = tbl
	gNotifierCenter:trigger(self.m_refreshPresentInfoKey)
end

function FactionController:getPresentInfo(groupId)
	return self.m_presentInfo[tostring(groupId)] or {}
end
---------------------Strat  clashKingdom.present.detail     纷争之主分配奖励详细信息
function FactionController:reqPresentDetail(presentId,groupId)  
	local cmd = 'clashKingdom.present.detail'
	local params = {
		{"presentId", CCString:create(presentId)},
		{"groupId", CCInteger:create(tonumber(groupId))},
}
	utils.requestServer( cmd, params, nil, function ( tbl )
		self:parsePresentDetail(tbl)
	end )
end

function FactionController:parsePresentDetail(tbl)
	--tostring(tbl.infoDic.groupId)
	self.m_presentDetail[tostring(tbl.infoDic.groupId)] = tbl
	gNotifierCenter:trigger(self.m_refreshPresentDetailKey)
end

function FactionController:getPresentDetail(groupId)
	return self.m_presentDetail[tostring(groupId)] or {}
end
---------------------Strat  clashKingdom.present.search     纷争之主搜索封赏玩家
function FactionController:reqPresentSearch(presentId,name,groupId)  
	local cmd = 'clashKingdom.present.search'
	local params = {
		{"presentId", CCString:create(presentId)},
		{"name", CCString:create(name)}
	}

	local _groupId = tostring(groupId)
	utils.requestServer( cmd, params, nil, function ( tbl )
		self.m_presentDetail[_groupId] = self.m_presentDetail[_groupId] or {}
		self.m_presentDetail[_groupId].recommendArray = tbl.searchArray
		gNotifierCenter:trigger(self.m_refreshPresentDetailKey)
	end )
end
---------------------Strat  clashKingdom.send.present     纷争之主封赏玩家
function FactionController:reqSendPresent(presentId, uid,groupId)  
	local cmd = 'clashKingdom.send.present'
	local params = {
		{"presentId", CCString:create(presentId)},
		{"sendUid", CCString:create(uid)}
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
		self.m_presentDetail.rewardPlayerArray = tbl.rewardPlayerArray
		local rwdData = self:getRwardDataByPresentId(presentId,groupId)
		rwdData.maxNum = tbl.maxNum
		rwdData.curNum = tbl.curNum
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000863"))
		gNotifierCenter:trigger(self.m_refreshPresentDetailKey)
		gNotifierCenter:trigger(self.m_refreshPresentInfoKey)
	end )
end
---------------------Strat    clashKingdom.clash.king.reward.check     纷争之主是否领奖
function FactionController:reqClashKingRewardCheck()  
	local cmd = 'clashKingdom.clash.king.reward.check'
	local params = {}
	utils.requestServer( cmd, params, nil, function ( tbl )
		self.m_clashKingRewardGet = tbl.reward
		gNotifierCenter:trigger(self.m_refreshClashKingRewardKey, tbl)
	end )
end

function FactionController:checkHadGetReward()
	return self.m_clashKingRewardGet == '1'
end
---------------------Strat  clashKingdom.clash.king.reward     纷争之主领奖
function FactionController:reqClashKingReward()  
	local cmd = 'clashKingdom.clash.king.reward'
	local params = {}
	utils.requestServer( cmd, params, nil, function ( tbl )
		self.m_clashKingRewardGet = tbl.reward
		createTableFlyReward(tbl.rewardArray)
		gNotifierCenter:trigger(self.m_refreshClashKingRewardKey, tbl)
	end )
end

---------------------Strat clashKingdom.clash.kingdom.info    纷争服信息
-- param @ string: serverId
function FactionController:reqKindomInfoById(serverId)  
	local cmd = 'clashKingdom.clash.kingdom.info'
	local params = {
		{"serverId", CCInteger:create(serverId)},
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
		gNotifierCenter:trigger(self.m_refreshClashKingdomInfoKey, tbl)
	end )
end
---------------------Strat clashKingdom.mini.map   纷争小地图信息
function FactionController:reqMinmapData(serverId)
	local cmd = 'clashKingdom.mini.map'
	local params = {}
	utils.requestServer( cmd, params, nil, function ( tbl, params )
		CCSafeNotificationCenter:postNotification("FACTIONCLASH_MINIMAPDATA", params)
	end )
end
---------------------Strat clashKingdom.donate.army   纷争起义捐兵
-- param @ string: donateArmy -------- armyId1;num1|armyId2;num2 
-- - 返参
--   | needDonate              | long   | 需要捐献兵数
--   | totalDonate             | long   | 已经捐献兵数                      
--   | alreadyDonate           | String | 玩家已捐兵详细 armyId1;num1|armyId2;num2
--   | donateNum               | long   | 已经捐献人数      
function FactionController:reqDonateArmy(donateArmy)  
	local cmd = 'clashKingdom.donate.army'
	local params = {
		{"donateArmy", CCString:create(donateArmy)},
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
		self.m_kingdomInfo.needDonate = tbl.needDonate
		self.m_kingdomInfo.totalDonate = tbl.totalDonate
		self.m_alreadyDonate = tbl.alreadyDonate
		self.m_kingdomInfo.donateNum = tbl.donateNum
		LuaController:flyHint("", "", getLang("52248240"))
		gNotifierCenter:trigger(self.m_onFactionDonateArmyKey, tbl)
		CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)
		CCSafeNotificationCenter:postNotification(MSG_TROOPS_CHANGE)
	end )
end

function FactionController:getWeatherId()
	if self.m_kingdomInfo and self.m_kingdomInfo.fortuneId then
		return self.m_kingdomInfo.fortuneId
	end
	return nil
end

function FactionController:getWeatherTurn()
	if self.m_kingdomInfo and self.m_kingdomInfo.fortuneTurn then
		return self.m_kingdomInfo.fortuneTurn
	end
	return nil
end

function FactionController:getFactionFightRebel()
	return self.fightRebel 
end

function FactionController:getKingdomState()
	if self.m_kingdomInfo and self.m_kingdomInfo.kingdomInfo then
		return self.m_kingdomInfo.kingdomInfo.kingdomState
	end
	return nil
end

function FactionController:reqKingdomBuff()  
	local cmd = 'clashKingdom.kingdom.buff'
	local params = {
		
	}
	utils.requestServer( cmd, params, nil, function ( tbl )
		self.m_serverBuffArr = {}
		for _,v in pairs(tbl.serverBuffArr) do
			self.m_serverBuffArr[v.serverId]  = v 
		end
	end )
end



function FactionController:getAdventureConfigs()  
	 
	if not self.adventureConfigs then 

		self.adventureConfigs = {}
		local _xmlData = CCCommonUtilsForLua:getGroupByKey("clash_kingdom_server_task")

		for _,v in pairs(_xmlData) do 
           
			self.adventureConfigs[v.id] = v
		end 
	end 

	return self.adventureConfigs
end


function FactionController:reqAdventureTaskData()  


	--if isCrossServerNow() then return end 
	local cmd = 'clash_kingdom_server_task.getData'
	local params = {
		
	}
	utils.requestServer(cmd,params, nil, function ( tbl )
		
		gNotifierCenter:trigger("FactionAdventureTask_update",tbl) --购买记录
	end )
end


function FactionController:getKingdomBuffSpriteName(serverId)
     
	local buffConfig = self:getKingdomBuffConfig()
    
	local localData = self.m_serverBuffArr[tostring(serverId)]
	
	if localData   and  buffConfig then 
		local id =  localData.buffConfigId
         
		if id and buffConfig[id]   then
			return buffConfig[id].pic or "fenzheng_bg_gezi03"
		end 
		
	end 
    
	return "fenzheng_bg_gezi03"
end 



function FactionController:getKingdomMapConfig()  
	 
	if not self.KingdomMapConfig then 
	   self.KingdomMapConfig = {}
	   local _xmlData = CCCommonUtilsForLua:getGroupByKey("clash_kingdom_world_map")

	   for _,v in pairs(_xmlData) do 
		  
		   self.KingdomMapConfig[#self.KingdomMapConfig + 1] = v
		   
	   end 
	   
	end 
   

	return self.KingdomMapConfig

end

function FactionController:getSelfServerConfig(groupId)  
	 
	local  KingdomMapConfig = self:getKingdomMapConfig()

	for index = 1, #KingdomMapConfig  do 
        
	
 
		local config  = KingdomMapConfig[index]
        
		if tostring(groupId) ==  tostring(config.id )  then  

		  return config ,index
		end

	end  
   
	return nil 
end


function FactionController:getSelfServerData(groupId,name) --根据sever或者相应的数据
   local config = self:getSelfServerConfig(groupId)

   if config and  config[name] then 

	  return config[name]
   end 

   return CCCommonUtilsForLua:getPropByIdGroup("data_config","faction_overview",name)
end   
------

function FactionController:getKingdomBuffConfig()  
	 
	 if not self.KingdomBuffConfig then 
		self.KingdomBuffConfig = {}
		local _xmlData = CCCommonUtilsForLua:getGroupByKey("clash_kingdom_buff")

		for _,v in pairs(_xmlData) do 
           
			self.KingdomBuffConfig[v.id] = v
		end 
		
	 end 
	

	 return self.KingdomBuffConfig

end

function FactionController:FormatNum(num)
    if num <= 0 then
        return 0
    else
        local t1, t2 = math.modf(num)
        ---小数如果为0，则去掉
        if t2 > 0 then
            return num
        else
            return t1
        end
    end
end

function FactionController:getKingdomBuff(serverId)  
	
	local id = tostring(serverId)
	if  self.m_serverBuffArr and self.m_serverBuffArr[id]  then 
        

		if self.m_serverBuffArr[id].CLASH_KINGDOM_BUFF then 
			local buffValue  =   self.m_serverBuffArr[id].CLASH_KINGDOM_BUFF[self.m_viewBuffId] or "0"
			if buffValue == "0" then
				local buffInfo = self.m_serverBuffArr[id].CLASH_KINGDOM_BUFF
				for k, v in pairs(buffInfo) do
					buffValue = v
					local formatCfg = DataController.LuaEffectController:getEffectFormatConfigByEffect(k)
					if formatCfg and formatCfg.plus_minus then
						if formatCfg.plus_minus == "1" then
							return "-"..self:FormatNum(tonumber(buffValue)).."%", -1*tonumber(buffValue)
						else
							return self:FormatNum(tonumber(buffValue)).."%", tonumber(buffValue)
						end
					end
				end
			end
			return self:FormatNum(tonumber(buffValue)).."%" , tonumber(buffValue)
		end 
	
	end 
	
	return "0%",0
end
------------------------------------------------------------------------------------
function FactionController:getFactionConfig()
	if self.m_factionConfig == nil then
		self.m_factionConfig = {}
		local data = CCCommonUtilsForLua:getPropDictByIdGroup("data_config", "clash_civilization")
		local skins = string.split(data.k2, '|')
		local poses = string.split(data.k1, '|')
		local names = string.split(data.k4, '|')
		local tmp = {}
		for i = 1, 4 do
			self.m_factionConfig[i] = {
				pos = poses[i],
				skin = skins[i],
				name = names[i],
			}
		end
	end
	return self.m_factionConfig
end

function FactionController:getSkinByIndex(index)
	local avatar = AvatarController:getInstance()
	local config = self:getFactionConfig()
	local skin = config[index].skin
	return avatar:createNodeByAvatarConfig(skin, -128, -45)
end

function FactionController:getNameByIndex(index)
	local config = self:getFactionConfig()
	return getLang(config[index].name)
end

function FactionController:getIconByIndex( index )
	return ClashCivIcons[index] or ClashCivIcons[1]
end

function FactionController:getIndexByPoint(pointId)
	return self.m_pointList[pointId] or 1
end

function FactionController:getClashStateName(state)
	return kingdomStateName[state] or kingdomStateName["0"]
end

function FactionController:getClashStepsName(state)
	return getLang(factionStepsName[atoi(state)])
end

function FactionController:getAvatarIcon(avatar)
	local strPic = self:getFlagSpriteName(avatar)
	local areaSp = utils.getSafeSprite(strPic, "NewWorld_1.png")
	return areaSp
end

function FactionController:getFactionState()
	local info = self:getFactionKingdomInfoData()
	return atoi(info.state)
end
-- 集结快捷入口
function FactionController:getIconConfig()
    return {iconName = "game.NewWorld.FactionMassWarIcon", iconType = 7, order = 2, scene = 'rightDown'}
end

function FactionController:doAfterInit()
     
	
    if not self:isFactionOpen() then
        return
    end
	self:reqSerClashKingdomInfo()
	self:reqSerClashCivilizationInfo()
	self:tryCreateIcon()
	self:checkChatMsg()
	self:reqKingdomBuff() --初始化后拿buff数据
end

function FactionController:tryGetWorldMapData()
	if self.m_hadReqMapData then
		return
	end
	local curFactionState = self:getFactionState()
	if curFactionState == FACTION_STATE.FIGHTING_STATE then
		self.m_hadReqMapData = true
		
		--require("game.NewWorld.NewWorldMapMgr"):getInstance():reqData()
	end
end

function FactionController:initChat(factionChat)
	local playerInfo = GlobalData:call("getPlayerInfo")
	local changeTime = atoi(factionChat.changeTime)
	local newFaction = atoi(factionChat.newFaction)
	local factionShow = factionChat.factionShow
	if newFaction > 0 and changeTime > 0 then
		playerInfo:setProperty("newFaction", newFaction)
		playerInfo:setProperty("changeTime", changeTime)
		CCCommonUtilsForLua:call("setSectForceInfo", tostring(newFaction), tostring(changeTime))
	end
	if not string.isNilOrEmpty(factionShow) then
		playerInfo:setProperty("factionShow", factionShow)
		self:checkChatMsg()
	end
end

function FactionController:checkChatMsg()
	local playerInfo = GlobalData:call("getPlayerInfo")
	local factionShow = playerInfo:getProperty("factionShow")
	local changeTime = playerInfo:getProperty("changeTime")
	if not string.isNilOrEmpty(factionShow) then
		local saveKey = string.join('', 'clash_show_chat_msg_', PlayerInfoController:getUid(), '_', atoi(changeTime))
		-- local showMsg = cc.UserDefault:getInstance():getBoolForKey(saveKey, true)
		-- if showMsg then
			-- cc.UserDefault:getInstance():setBoolForKey(saveKey, false)
			local factionShowTbl = string.splitNSep(factionShow, '|;')
			local factionShowTxt = ""
			for k, v in ipairs(factionShowTbl) do
				factionShowTxt = string.join('', factionShowTxt, getLang(unpack(v)), ' ')
			end
			CCCommonUtilsForLua:call("showForceNoticeMessage", factionShowTxt)
		-- end
	end
end

function FactionController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function FactionController:tryShowIcon( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "visibility",
    visible=isShow}) 
end

function FactionController:tryDestroyIcon(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end

function FactionController:resetMassIconShow(is_show)
	self.m_showMassIcon = is_show
	gNotifierCenter:trigger(self.m_refreshMassIconShowKey)
end

--只在登录时访问检查下，后续全部依靠服务器下发，避免过度访问协议
function FactionController:isCanShowMassIcon()
	if self.m_showMassIcon ~= nil then
		return self.m_showMassIcon
	end
	local massData = self:getFactionMassInfoData()
	if table.isNilOrEmpty(massData) then
		return false
	end
	local info = table.find(massData, function(cur)
		return cur.m_faction == tostring(self.factionNum)
	end)
	self.m_showMassIcon = not not info
	return self.m_showMassIcon
end

function FactionController:showMassView(param)
    local view = Drequire("game.NewWorld.FactionMassWarView").create(param)
    PopupViewController:addPopupInView(view)
end

--------------- 页面展示 strat---------------
function FactionController:jumpToTargetView(goItemId)
	if not self:isFactionOpen() or not self:checkCanShowView() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))	--146313=功能暂未开放，敬请期待！
		return
	end
	if goItemId == '1' then
		self:showTaskView()
	elseif goItemId == '2' then
		self:showStoreView()
	elseif goItemId == '3' then
		self:showView()
	end
end

function FactionController:showView()
	if not self:isFactionOpen() then
		return
	end
	if not self:checkCanShowView() then
		return
	end
	local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomView"):create()
	PopupViewController:addPopupInView(view)
end

function FactionController:showDetailView()
	-- if not self:isFactionOpen() then
	-- 	return
	-- end
	if not self:checkCanShowView() then
		return
	end
	local view = Drequire("game.NewWorld.FactionDetailView"):create()
	PopupViewController:addPopupInView(view)
end

function FactionController:showTaskView()
	local curFactionState = self:getFactionState()
	if curFactionState == FACTION_STATE.FINAL_RANK_STATE or
	curFactionState == FACTION_STATE.FINAL_AWARD_STATE then 
		-- 52248166=纷争已经结束
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52248166"))
		return
	end
	local view = Drequire("game.NewWorld.task.FactionTaskMainView"):create()
	PopupViewController:addPopupInView(view)
end

function FactionController:showStoreView()
    local ctl =  require("game.NewWorld.store.FactionKingdomStoreCtl").getInstance()
    local function callBack(tbl) 
        local view = Drequire("game.NewWorld.store.FactionKingdomStoreView"):create(tbl)
        PopupViewController:addPopupInView(view)
    end
    ctl:repStoreData(callBack)
end

function FactionController:showTreatmentView()
	local time = self.m_kingdomInfo and atoi(self.m_kingdomInfo.canRecoverTime) or 0
	local nowWorldTime = GlobalData:call("getWorldTime")
	local canRecoverTime = GlobalDataCtr.changeTime(time/1000)
	local leftTime = canRecoverTime - nowWorldTime
	local curFactionState = self:getFactionState()
    if curFactionState == FACTION_STATE.AWARD_STATE and leftTime > 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52661632", CC_SECTOA(leftTime)))
        return
    end
    local ctl =  require("game.Treatment.TreatmentCtl").getInstance()
    local function callBack(tbl) 
		tbl.viewTreatmentType = 1
        local view = Drequire("game.Treatment.TreatmentView"):create(tbl)
        PopupViewController:addPopupInView(view)
    end
    ctl:reqTreatmentInfo(1,callBack)
end

function FactionController:showServerRankView(config)
    local curFactionState = self:getFactionState()
    if curFactionState == FACTION_STATE.AWARD_STATE then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("620043"))
        return 
    end
    local factionCurTurn = self.factionCurTurn
    if factionCurTurn and factionCurTurn < 2 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52248000"))
        return 
    end
    local view = Drequire("game.NewWorld.rank.FactionServerRankView"):create(self.factionNum,config)
    PopupViewController:addPopupInView(view)
end

function FactionController:showKingRewardView(param)
	if not self:isFactionOpen() then
		return
	end
	if not self:checkCanShowView() then
		return
	end
    local view = Drequire("game.NewWorld.overview.FactionKingRewardView"):create(param)
    PopupViewController:addPopupInView(view)
end

function FactionController:showGiveRewardView(param)
	if not self:isFactionOpen() then
		return
	end
	if not self:checkCanShowView() then
		return
	end
    local view = Drequire("game.NewWorld.overview.FactionGiveRewardView"):create(param)
    PopupViewController:addPopupInView(view)
end

function FactionController:showGiveRewardSelect(param)
	if not self:isFactionOpen() then
		return
	end
	if not self:checkCanShowView() then
		return
	end
    local view = Drequire("game.NewWorld.overview.FactionGiveRewardSelect"):create(param)
    PopupViewController:addPopupInView(view)
end
--------------- 页面展示 end ---------------

-- 古迹动态type类型：
-- NULL(0),            //占位
-- GET_FIRST(1),       //获得积分第一
-- LOSE_FIRST(2),      //失去积分第一
-- CRASH(3),           //拆除古迹进度
-- DEFEND(4),          //保护古迹进度
-- REBEL_SUCCESS(5),   //起义成功
-- REBEL_FAIL(6),      //起义失败
-- FACTION_ADD(7),     //获得附属国
-- FACTION_LOST(8),    //失去附属国
-- FACTION_KEEP(9),    //势力不变
-- FACTION_LOSE(10),   //势力失败
-- TURN_CHANGE_LEADER(11),     //新一轮争霸国
-- TURN_CHANGE_ALONE(12),      //新一轮独立国
-- TURN_CHANGE_SUBJECTION(13), //新一轮附属国
-- DESTROY(14),             //古迹摧毁
-- DESTROY_ALL(15),         //所有古迹摧毁
-- FINAL_RANK(16)	//最终势力排名
-- FINAL_LEADER(17)	//最终争霸国
-- FINAL_ALONE(18)	//最终独立国
-- FINAL_SUBJECTION(19)	//最终附属国
function FactionController:getMsgList(msgList)
    local tbl = {}
	local curFactionState = self:getFactionState()
	if curFactionState == FACTION_STATE.WAITING_STATE and self.factionCurTurn == 1 then
		table.insert(tbl, {
			msgContent = getLang('52248064')
		})
		return tbl
	end

	table.sort(msgList, function(a, b)
		return a.createTime > b.createTime
	end)

	local settleMark = false
	for i, message in ipairs(msgList) do
        local time = atoi(message.createTime) / 1000
        local temp = string.split(message.message, ";")
        if temp[#temp] == "" then
            temp[#temp] = nil
        end
        if message.type and temp[3] and 
		(message.type == "3" or message.type == "4" or message.type == "14") then
            temp[3] = self:getNameByIndex(tonumber(temp[3]))
        end
        local content = getLang(unpack(temp))

		local isSettle = self:checkSettleType(message.type)
		local settleDes = nil
		if isSettle then
			if not settleMark then
				settleMark = true
				settleDes = getLang("52248033")
			end
		else
			settleMark = false
		end
		table.insert(tbl, {
            msgTime = time,
            msgContent = content,
			msgSettle = isSettle,
			msgDes = settleDes,
        })
    end

    return tbl
end

function FactionController:checkSettleType(msg_type)
	msg_type = atoi(msg_type)
	if msg_type < 5 or msg_type == 14 or msg_type == 15 then
		return false
	end
	return true
end

function FactionController:checkShowPaticleState(save)
	local curFactionState = self:getFactionState()
	if curFactionState == FACTION_STATE.MATCHING_STATE
	or curFactionState == FACTION_STATE.ANNOUNCING_STATE
	or curFactionState == FACTION_STATE.FIGHTING_STATE then
		local saveKey = 'clash_not_show_paticle_state'
		local notShow = cc.UserDefault:getInstance():getBoolForKey(saveKey, false)
		if not notShow then
			if save then
				cc.UserDefault:getInstance():setBoolForKey(saveKey, true)
			end
			return true
		end
	end
	return false
end

function FactionController:checkShowBattleRank()
	local curFactionState = self:getFactionState()
	if curFactionState == FACTION_STATE.AWARD_STATE
	or curFactionState == FACTION_STATE.FIGHTING_STATE then
		return true
	end
	return false
end

function FactionController:checkCanShowView()
	local curFactionState = self:getFactionState()
	if isCrossServerNow() and curFactionState ~= FACTION_STATE.FIGHTING_STATE then
		return false
	elseif self:checkCurIsMaxTurn() and curFactionState == FACTION_STATE.CLOSE_STATE then
		return false
	else
		return true
	end
end

function FactionController:checkCurIsMaxTurn()
	if self.factionCurTurn and self.factionMaxTurn then
		return self.factionCurTurn == self.factionMaxTurn
	end
	return false
end

function FactionController:checkStateIconShow()
    local curFactionState = self:getFactionState()
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD
    and curFactionState == FACTION_STATE.FIGHTING_STATE then
		return true
	end
	return false
end

function FactionController:getStateViewEnterSprName()
	return "icon_clash_faction_enter.png"
end

function FactionController:checkMaxTurnShow()
    local curFactionState = self:getFactionState()
    return  (not self:checkCurIsMaxTurn() or
    (curFactionState < FACTION_STATE.FIGHTING_STATE 
    and curFactionState > FACTION_STATE.CLOSE_STATE))
end

function FactionController:findMassTabIndex()
	local massData = self:getFactionMassInfoData()
	local info = table.findAll(massData, function(cur)
		return cur.m_faction == tostring(self.factionNum)
	end)
	if not table.isNilOrEmpty(info) then
		if #info > 1 then
			table.sort(info, function(a,b)
				local a_pointId = a.m_targetId or a.targetId
				local b_pointId = b.m_targetId or b.targetId
				return self:getIndexByPoint(a_pointId) < self:getIndexByPoint(b_pointId)
			end)
		end
		local pointId = info[1].m_targetId or info[1].targetId
		return self:getIndexByPoint(pointId)
	end
	return 1
end

function FactionController:showAlarm()
    CCSafeNotificationCenter:postNotification("screenAlarm_hide")
    local alartTbl = {}
    alartTbl["fadeTime"] = "3"
    alartTbl["fadeType"] = "red"
    Drequire("game.UIComponent.ScreenAlarmView"):create(alartTbl)

    local function doHide()
        CCSafeNotificationCenter:postNotification("screenAlarm_hide")
    end
    DataController.TimeEventController:addTimeListener({
        key = "faction_screen_alarm",
        offTime = 3,
        _callBack = doHide,
    })
end

function FactionController:getOverviewXmlData()
    if table.isNilOrEmpty(self.m_overviewData) then
        local overviewData = luaXmlController:getGroupByKey('luaxml_faction_overview')
        self.m_overviewData = {}
        for k,v in ipairs4ScatteredT(overviewData) do
            table.insert(self.m_overviewData, v)
        end
		table.sort(self.m_overviewData, function(a,b)
			return atoi(a.cur_turn) < atoi(b.cur_turn)
		end)
    end
    return self.m_overviewData
end 

function FactionController:checkShowStateView()
	if not self:checkSessionOpen() then
		return true
	end
	local saveKey = 'clash_show_state_view'
	local showState = cc.UserDefault:getInstance():getBoolForKey(saveKey, false)
	if not showState then
		cc.UserDefault:getInstance():setBoolForKey(saveKey, true)
		return false
	end
	return true
end

function FactionController:getRwardDataByPresentId(present_id,groupId)
	if table.isNilOrEmpty(self.m_presentInfo[tostring(groupId)]) then
		return
	end
	return table.find(self.m_presentInfo[tostring(groupId)].presentArray, function(cur)
		return cur.presentId == present_id
	end)
end

function FactionController:getRwardDataByIdx(idx,groupId)
	if table.isNilOrEmpty(self.m_presentInfo[tostring(groupId)]) then
		return
	end
	return self.m_presentInfo[tostring(groupId)].presentArray and self.m_presentInfo[tostring(groupId)].presentArray[idx]
end

function FactionController:getBoxGoodsId(idx,groupId)
	if not self.m_goodsTbl[groupId] then
		local goodsStr = self:getSelfServerData(groupId,"k5")
		--CCCommonUtilsForLua:getPropByIdGroup("data_config","faction_overview",'k5')
		local goodsTbl = string.split(goodsStr,';')
		self.m_goodsTbl[groupId] = goodsTbl
	end
	return self.m_goodsTbl[groupId][idx]
end

function FactionController:checkSessionOpen()
	return CCCommonUtilsForLua:isFunOpenByKey("clash_kingdom_season")
end

function FactionController:isFactionKingInAwardState(groupId)
	if not table.isNilOrEmpty(self.m_presentInfo[tostring(groupId)]) then
		local self_uid = utils.getSelfUid()
		local curFactionState = self:getFactionState()
		if self_uid == self.m_presentInfo[tostring(groupId)].kingUid and curFactionState == FACTION_STATE.FINAL_AWARD_STATE then
			return true
		end
	end
	return false
end

function FactionController:isFactionKing()
	local dataInfo = self:getFactionKingdomInfoData()
	if dataInfo and dataInfo.kingdomInfo then
		local kingdomInfo = dataInfo.kingdomInfo
		local beKing = GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID
		return (kingdomInfo.kingdomState == '2' or kingdomInfo.kingdomState == '0') and beKing
	end
end

function FactionController:checkCanGiveReward(groupId)
	if table.isNilOrEmpty(self.m_presentInfo[tostring(groupId)]) then
		return false
	end
	local presentArray = self.m_presentInfo[tostring(groupId)].presentArray
	local info = table.find(presentArray, function(cur)
		return atoi(cur.curNum) < atoi(cur.maxNum)
	end)
	return not not info
end

function FactionController:getXmlBannerData(idx)
	if not self.m_bannerTbl then
		local bannerStr = CCCommonUtilsForLua:getPropByIdGroup("data_config","faction_overview",'k7')
		local bannerTbl = string.splitNSep(bannerStr,'|;')
		self.m_bannerTbl = bannerTbl
	end
	return self.m_bannerTbl
end

function FactionController:checkShowFightLine()
	if self:checkNewWorldMapShowWarInfo() then
		local curFactionState = self:getFactionState()
		if curFactionState == FACTION_STATE.ANNOUNCING_STATE
		or curFactionState == FACTION_STATE.FIGHTING_STATE
		or curFactionState == FACTION_STATE.AWARD_STATE then
			return true
		end
	end
	return false
end

function FactionController:checkNewWorldMapShowWarInfo()
	return self:isFactionOpen() and CCCommonUtilsForLua:isFunOpenByKey("new_worldmap_war_info")
	-- return true
end

-- 52248223=您的炮弹击中了古迹{0}，对方势力的士兵损失惨重，士兵死亡状况如下：\n{1}
-- 52248224=您的炮弹在古迹{0}爆炸，可惜没有杀死对方士兵。
-- 52248225=您的炮弹击中古迹{0}时，古迹中已变成友方士兵，幸好没有误伤友军
-- 52248226=您在古迹{0}中的士兵被势力{1}的领主{2}的炮弹击中，损失惨重，士兵死亡状况如下：\n{3}
-- 52248227=感谢您的帮助，古迹{0}的城防值增加{1}
-- 52248228=古迹{0}的城防值为满，无法增加
-- 52248229=古迹{0}变成敌对势力的，城防值无法增加
-- 52248230=由于{0}玩家的帮助，古迹{1}的城防值增加{2}
-- 52248248=捐献士兵成功，具体捐献状态如下：\n{0}
-- 52248249=返还士兵成功，具体返还状态如下：\n{0}
function FactionController:getMailContent(content)
	local afterContent = ""
    if not string.isNilOrEmpty(content) then
		local strTbl = string.split(content,'|')
		if not table.isNilOrEmpty(strTbl) and #strTbl > 1 then
			local firstTxt = strTbl[1]
			if firstTxt == '52248223' then
				local info = require("game.army.ArmyController"):parseMailContent(strTbl[3])
				afterContent = getLang(firstTxt,self:getNameByIndex(atoi(strTbl[2])),info)
			elseif firstTxt == '52248224' or firstTxt == '52248225' or firstTxt == '52248228' or firstTxt == '52248229' then
				afterContent = getLang(firstTxt,self:getNameByIndex(atoi(strTbl[2])))
			elseif firstTxt == '52248226' then
				local info = require("game.army.ArmyController"):parseMailContent(strTbl[5])
				afterContent = getLang(firstTxt,self:getNameByIndex(atoi(strTbl[2])),strTbl[3],strTbl[4],info)
			elseif firstTxt == '52248227' then
				afterContent = getLang(firstTxt,self:getNameByIndex(atoi(strTbl[2])),strTbl[3])
			elseif firstTxt == '52248230' then
				afterContent = getLang(firstTxt,strTbl[2],self:getNameByIndex(atoi(strTbl[3])),strTbl[4])
			elseif firstTxt == '52248248' or firstTxt == '52248249' then
				local info = require("game.army.ArmyController"):parseMailContent(strTbl[2])
				afterContent = getLang(firstTxt,info)
			end
		end
    end
	return afterContent
end

function FactionController:getDonateArmyLimitLv()
	local info = self:getFactionKingdomInfoData()
	return atoi(info.donateArmyLevel)
end

function FactionController:getFactionDonateData()
	local factionDonateTbl = {}
	if not string.isNilOrEmpty(self.m_alreadyDonate) then
		local arr = string.splitNSep(self.m_alreadyDonate, "|;")
		for _,v in ipairs(arr) do
			factionDonateTbl[v[1]] = v[2]
		end
	end
	return factionDonateTbl
end

-- 建筑提示添加
function FactionController:flyTipAtBuild(flyStr,pos,color)
	local function getResTextNode(str,color,pos)
		local fontNode =  cc.Node:create()
		fontNode:setPosition(ccp(pos.x,pos.y))
		local lbl = CCLabel:create()
		lbl:setSystemFontSize(80)
		lbl:setAnchorPoint(cc.p(0, 0.5))
		lbl:setColor(color)
		lbl:setString(str)
		fontNode:addChild(lbl)
	
	    local function callBack()
		   fontNode:removeFromParent()
	    end
		local moveto = cc.MoveTo:create(0.7, cc.p(pos.x, pos.y + 100))
		local func = cc.CallFunc:create(callBack)
		local fade_out = cc.FadeOut:create(0.3)
		local sequence = cc.Sequence:create(moveto,fade_out,func)
		fontNode:runAction(sequence)
		return fontNode
   	end 

   local world = WorldMapView:call("instance")
   if world then
	   local node = getResTextNode(flyStr,color,ccp(pos.x,pos.y + 200))
	   world:call("getCityBatchNode"):addChild(node,999999999)
   end
end 

-- 运势作用号
function FactionController:checkCurHasEffect(fortuneEffectId)
	if not self:isFactionOpen() then
        return
    end
	local fortuneId = self:getWeatherId()
	if not fortuneId then return end
	local str = CCCommonUtilsForLua:getPropById(tostring(fortuneId), "para1")
    if string.isNilOrEmpty(str) then return end
    local tbl =  string.split(str,"|")
    for i, v in ipairs(tbl) do
        if v == fortuneEffectId then
            return true
        end
    end
    return false
end

-- 检查运势卡作用6951-本轮不可以攻击自己同势力的城堡
function FactionController:checkAtkSameFactionCastle(dict)
	if not self:isFactionOpen() or self:getFactionState() ~= FACTION_STATE.FIGHTING_STATE then
        return false
    end
	local cityIndex = atoi(dict:valueForKey("cityIndex"):getCString())
	local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	local hasEffect = false
	if cityInfo then
		local crossFightSrcServerId = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
		local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
		local currentServerId = GlobalData:call("getPlayerInfo"):getProperty("currentServerId")
		local serverType = GlobalData:call("shared"):getProperty("serverType")
		local sameFaction = false
		local srcServer = cityInfo:getProperty('srcServer')
		if serverType<=ServerType.SERVER_TEST and srcServer>=0 and srcServer ~= selfServerId and crossFightSrcServerId ~= srcServer then --纷争战场 本服看到迁服到的人
			sameFaction = self:checkSameFaction(CC_ITOA(srcServer))
		elseif srcServer<0 and currentServerId == selfServerId and selfServerId ~= crossFightSrcServerId then --纷争战场 跨服的人，看到迁到服的人
			local tileServerId = cityInfo:getProperty('tileServerId')
			sameFaction = self:checkSameFaction(CC_ITOA(tileServerId))
		end
		-- 本轮不可以攻击自己同势力的城堡
		hasEffect = sameFaction and self:checkCurHasEffect("6951") 
	end
	return hasEffect
end

function FactionController:checkCurHasEffectByParams(dict, effId)
	if not self:isFactionOpen() or self:getFactionState() ~= FACTION_STATE.FIGHTING_STATE then
        return false
    end
	local tbl = dictToLuaTable(dict)
	local hasEffect = self:checkCurHasEffect(effId) 
	if effId == "6957" then 
		if tbl.targetType ~= WorldCityType.WORLD_CUP_CLASH_CIVILIZATION then
			return false
		end
		return hasEffect
	elseif effId == "6959" then -- 本轮所有人对古迹行军无法使用行军加速
		local marchInfo = WorldController:call("getWorldMarchInfoByUuid", tbl.uuid)
		if marchInfo and marchInfo:getProperty("targetType") == WorldCityType.WORLD_CUP_CLASH_CIVILIZATION then
			return hasEffect
		end
	end
	
	return false
end

return FactionController