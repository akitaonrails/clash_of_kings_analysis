FortressController = class("FortressController")
FortressStageData = class("FortressStageData")
FortressStageRankRwdData = class("FortressStageRankRwdData")

function FortressStageRankRwdData:ctor( str )
	self.bottomRank = nil
	self.topRank = nil
	self.rwdId = ""

	local t = string.split(str, ";")
	if #t == 2 then
		self.rwdId = t[2]
		local tt = string.split(t[1], "-")
		if #tt >= 1 then
			self.bottomRank = atoi(tt[1])
		end
		if #tt >= 2 and tt[2] ~= "" then
			self.topRank = atoi(tt[2])
		end
	end
end

function FortressStageRankRwdData:isContain( rank )
	if nil == self.bottomRank then
		return false
	end
	if rank < self.bottomRank then
		return false
	end
	if nil == self.topRank then
		return true
	end
	return rank <= self.topRank
end

function FortressStageRankRwdData:checkAndRequestRewardData(  )
	GlobalData:call("checkAndRequestRewardData", self.rwdId)
end

function FortressStageRankRwdData:getRwdData(  )
	local rwd = GlobalData:call("getCachedRewardData", self.rwdId)
	if nil == rwd then
		return {}
	end
	return arrayToLuaTable(rwd)
end

function FortressStageRankRwdData:getBottomRank(  )
	return self.bottomRank
end

function FortressStageRankRwdData:getTopRank(  )
	return self.topRank
end

--------------------------------------------------------
function FortressStageData:ctor(id)
	self.id = id
	self.rankRwdArr = nil
end

function FortressStageData:getCurStage(  )	
	return atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "new_wk_reward", self.id, "stage"))
end

function FortressStageData:getName(  )	
	return getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "new_wk_reward", self.id, "name"))
end

function FortressStageData:getEarnPointWayIds(  )
	local str = CCCommonUtilsForLua:call("getPropByIdGroup", "new_wk_reward", self.id, "score")
	return string.split(str, ";")
end

function FortressStageData:getRankRewardArr(  )
	if nil == self.rankRwdArr then
		self.rankRwdArr = {}
		local str = CCCommonUtilsForLua:call("getPropByIdGroup", "new_wk_reward", self.id, "rankreward")
		local t = string.split(str, "|")
		for i=1,#t do
			local data = FortressStageRankRwdData.new(t[i])
			self.rankRwdArr[#self.rankRwdArr + 1] = data
		end
	end

	return self.rankRwdArr
end

function FortressStageData:checkAndRequestRewardData(  )
	local arr = self:getRankRewardArr()
	for i=1,#arr do
		local data = arr[i]
		data:checkAndRequestRewardData()
	end
end

--积分规则一级列表数据汇总
local function processGroupInfo(cellId, type)
	if cellId ~= "" then
		local cell = {}
		local name = CCCommonUtilsForLua:call("getPropByIdGroup", "new_wk_source", cellId, "name")
		--排序
		local order = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "new_wk_source", cellId, "order")) or 0
		--是否显示推荐
		local isRecommend = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "new_wk_source", cellId, "show")) or 0
		local sub_str =  CCCommonUtilsForLua:call("getPropByIdGroup", "new_wk_source", cellId, "group")
		local groups = string.split(sub_str,";")
		local subCellData = {}
		local buff = 0
		if type == 1 then	--远征积分加成
			buff = FortressController.getInstance():getCurrentBuffValue()
		else	-- 个人远征积分加成
			buff = FortressController.getInstance():getPersonBuffValue()
		end
		cell = {name=name, order=order, state = 0,buff = buff,isRecommend = isRecommend, points = groups}
		return cell
	end
end

--获取个人积分规则列表
function FortressStageData:getPersonalScore()
	local personTbl = {}
	local str =  CCCommonUtilsForLua:call("getPropByIdGroup", "new_wk_reward", self.id, "personal_score")
	local personData = string.split(str,";")
	for k,v in pairs(personData or {}) do
		local cell = processGroupInfo(v, 2)
		table.insert( personTbl, cell )
	end
	table.sort( personTbl, function (a, b)
        return atoi(a.order) < atoi(b.order)
    end)
	return personTbl
end

--获取远征积分规则列表
function FortressStageData:getExpeditionScore( )
	local expeTbl = {}
	local str =  CCCommonUtilsForLua:call("getPropByIdGroup", "new_wk_reward", self.id, "expedition_score")
	local expeData = string.split(str,";")
	for k,v in pairs(expeData or {}) do
		local cell = processGroupInfo(v, 1)
		table.insert( expeTbl, cell )
	end
	table.sort( expeTbl, function (a, b)
        return atoi(a.order) < atoi(b.order)
    end)
	return expeTbl
end

--------------------------------------------------------
local __instance = nil
function FortressController.getInstance(  )
	if nil == __instance then
		__instance = FortressController.new()
	end
	return __instance
end

function FortressController:ctor(  )
	self.curStage = 0
	self.myPoint = 0
	self.myAllPoint = 0
	self.expedPoint = 0 --远征积分
	self.stageDatas = {}
	self.myCurRank = 0
	self.countryData = {}
	-- 已经领取的id
	self.rewardedList = {}

	-- 远征战斗阶段用过的高迁的数量
	self.extCnt = 0

	-- 配置信息
	self.openLevel = 0
	-- 分配资源的上限
	self.m_maxAllot = 999999999
	self.m_healEff = 0

	-- 历史十阶段的数据
	self.historyData = {}

	-- isMyThroneOccupy 0 自己王座没有被占领 1 自己王座被对方占领
	-- isOccupyOtherThrone 0 没有占领对方王座 1占领对方王座
	self.isMyThroneOccupy = false
	self.isOccupyOtherThrone = false

	self.buffValue = 0 --buff加成
	self.throneRate = 0
	
	local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", "57155", "para2")
	--para2 = "6,0"
	self.openDay = string.split(para2,",")
end

function FortressController.purge(  )
	__instance = nil
end

function FortressController:getPointArrayByType( t )
	local ret = {}

	local mainCityLv = FunBuildController:call("getMainCityLv")
	if mainCityLv >= 30 then
		mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
	end

	local dictTable = CCCommonUtilsForLua:getGroupByKey("new_wk_person_reward")
 	for k,v in pairs(dictTable or {}) do
		if atoi(v.type) == t then
			if atoi(v.stage) == self.curStage then
				if atoi(v.castle_min) <= mainCityLv and atoi(v.castle_max) >= mainCityLv then
					ret[#ret + 1] = v
				end
			end
		end
	end

	local function compare( data1, data2 )
		return atoi(data1.target) < atoi(data2.target)
	end
	table.sort(ret, compare)

	for i=1,#ret do
		ret[i].target = atoi(ret[i].target)
		if i == 1 then
			ret[i].bottom = 0
		else
			ret[i].bottom = atoi(ret[i - 1].target)
		end
	end

    return ret
end

-- 返回ids
function FortressController:getMyPointMarkArray(  )
	return self:getPointArrayByType(1)
end

function FortressController:getMyAlliancePointMarkArray(  )
	return self:getPointArrayByType(2)
end

--远征积分宝箱
function FortressController:getMyExpPointMarkArray()
	return self:getPointArrayByType(3)
end

--新版远征阶段个人奖励
function FortressController:getMyPointMarkArray_V2()
	return self:getPointArrayByType(4)
end

function FortressController:getMyPoint(  )
	return self.myPoint
end

function FortressController:getMyAlliancePoint(  )
	return self.myAllPoint
end

function FortressController:getMyCurRank(  )
	return self.myCurRank
end

function FortressController:getCurStage(  )
	return self.curStage
end

function FortressController:getExpedPoint()
	return self.expedPoint
end

function FortressController:getCurStageData(  )
	if self.stageDatas[self.curStage] == nil then
		local xmldata = CCCommonUtilsForLua:getGroupByKey("new_wk_reward")
		for k,v in pairs(xmldata) do
			if atoi(v.stage) == self.curStage then
				local data = FortressStageData.new(v.id)
				self.stageDatas[self.curStage] = data
				data:checkAndRequestRewardData()
			end
		end
	end
	return self.stageDatas[self.curStage]
end

function FortressController:getMyOwnServerId(  )
	local crs = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
	if crs > 0 then
		return crs
	end

	return GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
end

function FortressController:startGetPointData(  )
	myRequire("game.fortress.FortressCommand")
	local cmd = FortressPointCommand.new()
	cmd:send()
end

function FortressController:endGetPointData( params )
	if nil == params then
		return
	end

	params = dictToLuaTable(params)

	self.curStage = tonumber(params.state) or self.curStage
	ActivityController:call("getInstance"):call("setFortressStage", self.curStage)
	self.myPoint = tonumber(params.score) or self.myPoint
	self.myAllPoint = tonumber(params.alliancescore) or self.myAllPoint
	self.expedPoint = tonumber(params.expedscore) or self.expedPoint
	self.extCnt = tonumber(params.count) or self.extCnt
	self.countryData = params.kingdominfolist or self.countryData
	self.buffValue = tonumber(params.buffValue) or self.buffValue

	table.stable_sort(self.countryData, function(a, b)
		if nil == a or nil == b then
			return false
		end
		return atoi(a.serverid) < atoi(b.serverid)
	end)

	self.myCurRank = tonumber(params.rank) or self.myCurRank
	if self.myCurRank < 0 then
		self.myCurRank = 0
	end
	self.rewardedList = params.rewardlist or self.rewardedList

	if params.isMyThroneOccupy ~= nil then
		self.isMyThroneOccupy = math.tonumber(params.isMyThroneOccupy) == 1
	end
	if params.isOccupyOtherThrone ~= nil then
		self.isOccupyOtherThrone = math.tonumber(params.isOccupyOtherThrone) == 1
	end

	local obj = ActivityController:call("getActObj", "57155")
	if nil ~= obj then
		local endTime = params.endTime
		if nil ~= endTime then
			endTime = tonumber(endTime) / 1000
			endTime = GlobalData:call("changeTime", endTime)
			endTime = math.max(0, endTime)
			obj:setProperty("endTime", endTime)
		end
	end
	--勇士奖励 数据
	if self:isWarriorOpen() then
		self:parseWarrior(params)
	end

	self.armyLimitScore = params.armyLimitScore 			--个人当前值
	self.armyLimitMaxScore = params.armyLimitMaxScore		--个人限制最大值
	self.armyExpedLimitScore = params.armyExpedLimitScore	--远征当前值
	self.armyExpedLimitMaxScore = params.armyExpedLimitMaxScore--远征限制最大值

	CCSafeNotificationCenter:call("postNotification", "msg_fortress_point_data_back")
end

function FortressController:isSelfThroneOccupied(  )
	return self.isMyThroneOccupy
end

function FortressController:isOpponentThroneOccupied(  )
	return self.isOccupyOtherThrone
end

function FortressController:isHasGetReward( id )
	if nil == id or id == "" then
		return false
	end

	id = tostring(id)
	for i,v in ipairs(self.rewardedList) do
		if id == tostring(v) then
			return true
		end
	end

	return false
end

function FortressController:startGetMyReward( id )
	myRequire("game.fortress.FortressCommand")
	local cmd = FortressGetMyRwdCommand.new(id)
	cmd:send()
end

function FortressController:startGetAllReward( id )
	myRequire("game.fortress.FortressCommand")
	local cmd = FortressGetAllRwdCommand.new(id)
	cmd:send()
end

function FortressController:endGetMyRwd( params )
	if nil == params then
		return
	end

	local rewardinfo = params:objectForKey("rewardinfo")
	if nil ~= rewardinfo then
		PortActController:call("flyReward", rewardinfo, true)
		local rwdInfo = RewardController:call("retReward", rewardinfo)
		MyPrint("rwdInfo", rwdInfo)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end

	self.rewardedList = arrayToLuaTable(params:objectForKey("rewardlist"))
	CCSafeNotificationCenter:call("postNotification", "msg_fortress_my_rwd_back")
end

function FortressController:endGetAllRwd( params )
	if nil == params then
		return
	end

	local rewardinfo = params:objectForKey("rewardinfo")
	if nil ~= rewardinfo then
		PortActController:call("flyReward", rewardinfo, true)
		local rwdInfo = RewardController:call("retReward", rewardinfo)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end
	
	self.rewardedList = arrayToLuaTable(params:objectForKey("rewardlist"))
	CCSafeNotificationCenter:call("postNotification", "msg_fortress_all_rwd_back")
end

function FortressController:checkServerCanJoin( serverId )
	if self.curStage ~= 8 then
		return false
	end

	serverId = atoi(serverId)
	if CCCommonUtilsForLua:call("isKuaFuWangZhan") and serverId>0 and serverId == GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId") then
		return true
	end

	for i=1,#self.countryData do
		if serverId == tonumber(self.countryData[i].serverid or 0) and serverId ~= 0 and serverId ~= GlobalData:call("getPlayerInfo"):getProperty("selfServerId") then
			return true
		end
	end

	return false
end

-- 获取敌国的serverid
function FortressController:getTargetServerId(  )
	local myId = self:getMyOwnServerId()
	local res = {}
	for i = 1, #self.countryData do
		local sid = atoi(self.countryData[i].serverid)
		if sid ~= myId then
			table.insert(res, sid)
		end
	end
	return res
end

function FortressController:parseActivityPanelInfo( params )
	self:endGetPointData(params)
end

function FortressController:getKingThroneServerId(  )
	local selfServerId = self:getMyOwnServerId()
	for i,v in ipairs(self.countryData) do
		if selfServerId ~= tonumber(v.serverid) then
			return v.serverid
		end
	end

	return 0
end

function FortressController:getFortressStageName( stage )
	if nil == stage or "" == stage then
		return ""
	end
	stage = tonumber(stage)
	local xmldata = CCCommonUtilsForLua:getGroupByKey("new_wk_reward")
	for k,v in pairs(xmldata) do
		if tonumber(v.stage) == stage then
			return getLang(v.name)
		end
	end
	return ""
end

function FortressController:parseConfig( dataConfig )
	if nil == dataConfig then
		return
	end
	local wk = dataConfig:objectForKey("17_wk")
	if wk then
		self.openLevel = wk:valueForKey("k8"):intValue()
		self.m_maxAllot = wk:valueForKey("k7"):intValue()
		self.m_healEff = wk:valueForKey("k9"):intValue()
	end
	local wk_info_new1 = dataConfig:objectForKey("wk_info_new1")
	if wk_info_new1 then
		self.throneRate = wk_info_new1:valueForKey("k13"):doubleValue()
	end
end

function FortressController:canJoinWKActivity(  )
	local obj = ActivityController:call("getActObj", "57155")
	if nil == obj then
		return false
	end
	local myMainLv = FunBuildController:call("getMainCityLv")
	local myStrarLv = FunBuildController:call("getMainCityHonorLv")
	myMainLv = myMainLv + myStrarLv
	if myMainLv >= self.openLevel then
		return true
	end

	return false
end

function FortressController:getKingThroneQianChengCnt(  )
	return self.extCnt
end

function FortressController:getRwdIdByRankAndStage( rank, stage )
	rank = tonumber(rank)
	stage = tonumber(stage)
	local rankreward = ""
	local xmldata = CCCommonUtilsForLua:getGroupByKey("new_wk_reward")
	-- dump(xmldata, "xmldata")
	for k,v in pairs(xmldata) do
		if tonumber(v.stage) == stage then
			rankreward = v.rankreward
		end
	end
	rankreward = string.split(rankreward, "|")
	for i,v in ipairs(rankreward) do
		v = string.split(v, ";")
		if #v == 2 then
			v[1] = string.split(v[1], "-")
			if #v[1] == 1 then
				if rank == tonumber(v[1][1]) then
					return v[2]
				end
			elseif #v[1] == 2 then
				if rank >= tonumber(v[1][1]) and rank <= tonumber(v[1][2]) then
					return v[2]
				end
			end
		end
	end
	return ""
end

function FortressController:startGetHistoryData(  )
	myRequire("game.fortress.FortressCommand")
	local cmd = FortressGetHistoryCommand.new()
	cmd:send()
end

-- win 1=赢，0=输
function FortressController:endGetHistoryData( dict )
	if nil == dict then
		return 
	end

	local ranklist = dict:objectForKey("ranklist")
	if nil == ranklist then
		return
	end

	self.historyData = arrayToLuaTable(ranklist)

	local function compare( data1, data2 )
		return tonumber(data1.begintime) > tonumber(data2.begintime)
	end

	table.sort(self.historyData, compare)

	local function compareKing( data1, data2 )
		if tonumber(data1.win) == 1 then
			return true
		else
			return false
		end
	end

	local function comparePlayer( data1, data2 )
		return tonumber(data1.ranking) < tonumber(data2.ranking)
	end

	for i,v in ipairs(self.historyData) do
		table.sort( v.kingdomlist, compareKing )
		table.sort(v.userlist, comparePlayer)
	end

	CCSafeNotificationCenter:call("postNotification", "msg_endGetHistoryData")
end

function FortressController:isHasRewardNotGet(  )
	local data = self:getMyPointMarkArray()
	local now = self:getMyPoint()
	for i,v in ipairs(data) do
		local top = tonumber(v.target)
		if now >= top and self:isHasGetReward(v.id) == false then
			return true
		end
	end

	data = self:getMyAlliancePointMarkArray()
	now = self:getMyAlliancePoint()
	for i,v in ipairs(data) do
		local top = tonumber(v.target)
		if now >= top and self:isHasGetReward(v.id) == false then
			return true
		end
	end

	return false
end

function FortressController:startGetExpReward(id)
	myRequire("game.fortress.FortressCommand")
	local cmd = FortressGetExpRwdCommand.new(id)
	cmd:send()
end

function FortressController:endGetExpRwd(params)
	if nil == params then
		return
	end

	local rewardinfo = params:objectForKey("rewardinfo")
	if nil ~= rewardinfo then
		PortActController:call("flyReward", rewardinfo, true)
		local rwdInfo = RewardController:call("retReward", rewardinfo)
		MyPrint("rwdInfo", rwdInfo)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end
	self.rewardedList = arrayToLuaTable(params:objectForKey("rewardlist"))
	CCSafeNotificationCenter:call("postNotification", "msg_fortress_exp_rwd_back")
end

--获取当前buff加成
function FortressController:getCurrentBuffValue()
	return self.buffValue
end

-- 获取个人buff加成
function FortressController:getPersonBuffValue(  )
	return 0 --与shiyu沟通，新版远征不算个人积分加成
end

--超级矿撤回盟友军队
function FortressController:retreatAlly(index)
	local cmd = Drequire("game.command.ExpeditionRetreatCmd"):create(index)
	cmd:send()
end

---周六挑战勇士-----
-- ---请求领宝箱奖励
function FortressController:reqGetReward(index)
	-- index -2 代表领排行榜里的奖励， -1 代表都完成后的额外奖励 0以及以上代表具体奖励的index，从0开始
	utils.requestServer( 'newExpedition.rewardExtra', 
	{{"index",CCInteger:create(index)}}, nil, function ( tbl )
	
		if tbl.rewards then
			createTableFlyReward(tbl.rewards)
		end
		if index == -2 then
			--排行榜宝箱领奖
			self.iResultReward  = true
            CCSafeNotificationCenter:call("postNotification", "FortressResultView_refresh")
			return
		elseif index == -1 then
			 self.warriorIsReward = true
		else
			self.warriorTask[index + 1].isReward = true
        end
		CCSafeNotificationCenter:call("postNotification", "msg_fortress_point_data_back")
		
    end )
end

--请求挑战
function FortressController:reqChallenge()
	utils.requestServer( 'newExpedition.startExtraMission', 
	{{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
	
		self.isOpenWarriorR = true
		if tbl.refresh then
			local data = {extra_reward = tbl.refresh}
			self:parseWarrior(data)
			CCSafeNotificationCenter:call("postNotification", "msg_fortress_point_data_back")
		end
		
    end )
end

---请求开启
function FortressController:reqOpen()
	utils.requestServer( 'newExpedition.invalidProtect', 
	{{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
	
		if tbl.refresh then
			local extraR = tbl.refresh
			if extraR.rewards and extraR.rewards[3] then
				self.warriorTask[3].now = tonumber(extraR.rewards[3].now)
				self.warriorTask[3].target = tonumber(extraR.rewards[3].need)
			end
			self.endTime = self.warriorTask[3].now /1000 + self.warriorTask[3].target * 60
			CCSafeNotificationCenter:call("postNotification", "msg_fortress_point_data_back")
		end
		
    end )
end

--请求远征结算
function FortressController:reqResultData(activityId,callback)
	utils.requestServer( 'newExpedition.finalRank', 
	{{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
	
		self:parseResult(tbl)
		if callback then
			callback(tbl)
		end
		
    end )
end

function FortressController:parseResult(tbl)
	self.rankData = {}
	local  function createRankData(rankTbl,index)
		if #rankTbl > 1 then
			table.stable_sort(rankTbl, function(a, b)
				return atoi(a.score) > atoi(b.score)
			end)
		end

		for i,value in ipairs( rankTbl) do
			if nil == self.rankData[i] then
			   self.rankData[i] = {}
			end
			local data = {}
			data.score = value.score
			data.pic = value.u_info.pic
			data.picVer = tonumber(value.u_info.picVer)
			data.name = string.join("#", value.u_info.name, value.u_info.sid)
			data.allianceName = value.u_info.abbr or ""
			data.uid =  value.u_info.uid
		
			self.rankData[i][index] = data
		end
	end
	if tbl.selfRank then
	   createRankData( tbl.selfRank,1)
	end
	if tbl.enemyRank then
		createRankData( tbl.enemyRank,2)
	 end
	if tbl.isReward then
		self.iResultReward = tbl.isReward == "1"
	end
	if tbl.isWin then
		self.isSelfWin = tbl.isWin == "1"
	end
	if tbl.winRewardId  and tbl.loseRewardId then
		self.rewardIds = {tbl.winRewardId,tbl.loseRewardId}
	end
	if tbl.kingdominfolist then
		self.countryData = tbl.kingdominfolist
		table.stable_sort(self.countryData, function(a, b)
			if nil == a or nil == b then
				return false
			end
			return atoi(a.serverid) < atoi(b.serverid)
		end)
	end
	CCSafeNotificationCenter:call("postNotification", "FortressResultView_refresh")
end

---三个任务是否都完成了
function FortressController:isAllTaskFinish()
	local isfinish = true
	for index, value in ipairs(self.warriorTask) do
		if value.now < value.target then
			isfinish = false
			break
		end
	end
	return isfinish
end

--解析任务数据
function FortressController:parseWarrior(params)
	if params.open_extra_reward then
		self.isOpenWarriorR  = params.open_extra_reward == "1"
	end
	if params.extra_reward then
		local extraR = params.extra_reward
		self.warriorReward = extraR.rewardId
		self.warriorIsReward = extraR.isReward == "1"
		self.warriorTask = {}
		for index, value in ipairs(extraR.rewards) do
			-- body
			local data = {type = tonumber(value.type),target = tonumber(value.need),now = tonumber(value.now),isReward = value.isReward == "1" ,isFinish = now == target}
			self.warriorTask[index] = data
		end
		self.endTime = self.warriorTask[3].now /1000 + self.warriorTask[3].target * 60
	end
end

function FortressController:isWarriorOpen()  
	return CCCommonUtilsForLua:isFunOpenByKey("new_expedition_extra") and CCCommonUtilsForLua:isFunOpenByKey("new_wonder_rule") and self:getCurStage() == 8 and os.date("!%w",LuaController:call("getWorldTime")) == self.openDay[1]
end

function FortressController:isResultOpen()  
	local getActObj = ActivityController:call("getActObj", "57155")
	if not getActObj then return false end
	local startTime = tonumber(getActObj:getProperty("startTime"))
	local intervel = getTimeStamp()  - startTime 
	-- 条件 开关开启 && 准备阶段 && 星期日 && 距离57155活动开始时间 < 48 小时
    return CCCommonUtilsForLua:isFunOpenByKey("new_expedition_extra")  and os.date("!%w",LuaController:call("getWorldTime")) == self.openDay[2] and intervel < 48*60*60
end

--远征结果玩家登陆领奖提示 当天首次登录弹
function FortressController:loginFirstPop()
    if FunBuildController:call("getMainCityLv") < 8 then return end
	if DynamicResourceController2:call("checkDynamicResource", "fortress_face") == false then return end
	CCLoadSprite:call("loadDynamicResourceByName", "fortress_face")
	
    local lcoalStr = "FortressResult_Firstopen"..PlayerInfoController:getUid()
	local stage = self:getCurStage()
	if stage <= 2 and self:isResultOpen() then
		local ispop = cc.UserDefault:getInstance():getBoolForKey( lcoalStr, false)
		if ispop ==  false then
			--弹出结果领奖提示
			local callback = function ()
				if DynamicResourceController2:call("checkDynamicResource", "fortress_face") then
					local view = Drequire("game.fortress.FortressResultLoginPopView"):create(self.isSelfWin)
					if view then
						PopupViewController:addPopupView(view)
						cc.UserDefault:getInstance():setBoolForKey(lcoalStr, true) 
					end
				end
			end
			self:reqResultData("57155",callback)
		end
	else
		cc.UserDefault:getInstance():setBoolForKey(lcoalStr, false) 
	end
end

--[[ 远征积分变化详情
	newExpedition.scoreHistory
	scores		数组
		winServerId	赢的国家id
		loseServerId	输的国家id
		score		变化的分值
		winBaseScore	赢国家的基础分
		loseBaseScore	输国家的基础分
 ]]
function FortressController:reqScoreHistory()
	utils.requestServer( 'newExpedition.scoreHistory', nil, nil, function ( tbl )
		local data = {}
		for i,v in ipairs(tbl.scores or {}) do
			data[v.winServerId] = data[v.winServerId] or {}
			table.insert(data[v.winServerId], {
				base = v.winBaseScore, fromK = v.loseServerId, score = v.score
			})
			if v.winServerId ~= v.loseServerId then
				data[v.loseServerId] = data[v.loseServerId] or {}
				table.insert(data[v.loseServerId], {
					base = v.loseBaseScore, toK = v.winServerId, score = v.score
				})
			end
		end

		local dataK = {}
		for k,v in pairs(data or {}) do
			local base = 0
			local from = 0
			local to = 0
			for _,vv in ipairs(v or {}) do
				if base == 0 then
					base = atoi(vv.base)
				end
				if vv.fromK then
					from = from + atoi(vv.score)
				end
				if vv.toK then
					to = to + atoi(vv.score)
				end
			end
			dataK[k] = {kingdom = k, base = base, from = from, to = to, total = base + from - to}
		end
		
		self.ScoreDetail = {}
		for k,v in pairs(data or {}) do
			table.insert(self.ScoreDetail, dataK[k])
			for _,vv in ipairs(v or {}) do
                if (vv.fromK and vv.fromK ~= k) or (vv.toK and vv.toK ~= k) then
                    vv.total = dataK[k].total
                    vv.kingdom = k
                    table.insert(self.ScoreDetail, vv)
                end
			end
		end
		table.stable_sort(data, function(a, b)
			return atoi(a.total) > atoi(b.total)
		end)

		CCSafeNotificationCenter:postNotification("FortressScoreDialog:refresh")
    end )
end

--[[ 积分排行榜
	请求参数
		statusId	获取那个阶段排行榜，不传默认没有排行  3采集 4杀怪 5建造或升级建筑 6研究科技 7训练士兵 8战斗

	返回值
		state		当前状态，阶段
		endTime		当前阶段时间戳
		scoresArray1	array		当前阶段国家排行返回数据
			serverid	服务器id
			score		积分
			name		王国名字
			banner		旗子
		scoresArray2	array		阶段排行榜信息
			uid		uid
			serverId	服务器id
			score		积分
			ranking		排名
			name		玩家名字
			abbr		联盟简称
			pic		图片
			picfraId
			picVer
 ]]
function FortressController:reqScoreRank(statusId)
	for i,v in ipairs(self.ScoreRankData or {}) do
		if statusId == v.stage and v.endTime and v.scoresArray1 then
			CCSafeNotificationCenter:postNotification("FortressScoreRankView:refresh", CCInteger:create(statusId))
			return
		end
	end

	GameController:call("showWaitInterface")
	utils.requestServer( 'newexpidition.newrank', {{"statusId",CCInteger:create(statusId)}}, nil, function ( tbl )
		if self.ScoreRankData == nil then
			self.ScoreRankData = {
				{title = "690320", stage = 3, showStage = 3}, --690320=采集阶段
				{title = "690321", stage = 5, showStage = 4}, --690321=城建阶段
				{title = "690322", stage = 4, showStage = 5}, --690322=杀怪阶段
				{title = "690327", stage = 6, showStage = 6}, --690327=科研阶段
				{title = "690323", stage = 7, showStage = 7}, --690323=造兵阶段
				{title = "690324", stage = 8, showStage = 8}, --690324=远征阶段
			}
		end

		for i,v in ipairs(self.ScoreRankData or {}) do
			if statusId == v.stage then
				v.endTime = atoi(tbl.endTime) / 1000
				v.scoresArray1 = tbl.scoresArray1
				v.scoresArray2 = tbl.scoresArray2

				table.sort(v.scoresArray1, function (a, b)
					return atoi(a.score) > atoi(b.score)
				end)
				break
			end
		end
		GameController:call("removeWaitInterface")
		CCSafeNotificationCenter:postNotification("FortressScoreRankView:refresh", CCInteger:create(statusId))
	end )
end

function FortressController:getShowStage(stage)
	if stage == 4 then
		return 5
	elseif stage == 5 then
		return 4
	else
		return stage
	end
end

return FortressController