
PveDataController = class("PveDataController")
local _instance = nil
local _hasInitOk = false

local  MSG_REMOVE_TILEPOPUP = "msg_remove_tilepopup"
-- require("game.Training.PveCommand")
function PveDataController.getInstance()
    if _instance == nil then
        _instance = PveDataController.new();
    end
    --MyPrint("PveController.getInstance",_instance)
    return _instance;
end

PveDataController.__index = PveDataController

function PveDataController:create()
	MyPrint("-------call PveDataController:create -----")
	local view = PveDataController.new()
	return view
end

function PveDataController:ctor()
	MyPrint("PveDataController:ctor")
 	self.m_heroArray = {}
	self.m_totalStar = 0
	self.levelScore = {}
	self.levelbaseScore = {}
	self.levelProgress = {}
	self.heroDataList = {}
	self.baseLeadLimit = 0
	self.heroPveViewNum = 0
	self.enemyInitArmyNum = 1
	self:getEnlessRewardConfig()
	self:getEnlessSoldierConfig()
	self:getEnlessBuffConfig()
end

--
--"_cok_"          = "262777000238
--"addLeadArray" = {
--    1 = {
--        "addLead"   = "11000"
--        "generalId" = "53529"
--    }
--	}
--	"addingTime"     = "1526263568"
--	"baseLeadLimit"  = "100000"
--	"groupId"        = "1"
--	"infoDic" = {
--	}
--	"lastResetTimes" = "10001"
--	"maxGroupId"     = "2"
--	"receiveStages"  = ""
--	"stage"          = "1"

--"queueArray" = {
--	1 = {
--	"army"      = "107309;111000|107308;111000|107307;111000|107306;111000"
--	"generalId" = "53530"
--	"leadLimit" = "111000"
--  "maxLeadLimit" = "111000"
--	"queueId"   = "1"
--	}


-- 玩家打到的关卡
function PveDataController:getCurStage()
	if self:isInEndlessView() then
		return atoi(self.stage)
	end

	local stage = self.stage
	if stage then
		stage = tonumber(stage)
	else
		stage = 0
	end

	-- 是否通关
	if stage == 15 and tonumber(self.maxStagePass) == 1 then
		stage = 16
	end

	--Dprint("== @@ PveDataController:getCurStage()", stage, self.maxStagePass)

	return stage
end

function PveDataController:isCanSaoDang()
	-- dump(self.groupId, "PveDataController:isCanCleanNow1+++")
	-- dump(self.maxPassedGroupId, "PveDataController:isCanCleanNow2+++")
	if self.maxPassedGroupId and self.groupId then
		local maxPassedGroupId = tonumber(self.maxPassedGroupId)
		local groupId = tonumber(self.groupId)
		if groupId < 1 then  --没选
			return false
		end
		if maxPassedGroupId < 1 then 
			return false
		end
		return groupId <= maxPassedGroupId
	end
	return false
end

function PveDataController:hasPassMax()
	-- dump(self.maxStagePass, "PveDataController:hasPassMax+++")
	if self.maxStagePass and self.maxStagePass == "1" then
		return true
	end
	return false
end

function PveDataController:refreshAllLevelBase(param)

	--Dprint("@@ refreshAllLevelBase", param.maxStagePass, param.stage)
	-- dump(param, "PveDataController:refreshAllLevelBase+++",10)
	self.m_queueArray  	= param.queueArray -- 英雄队列
	self.maxGroupId		= param.maxGroupId -- 开启的难度 (1-N)
	self.groupId        = param.groupId -- 当前难度 (小于1代表没有选)
	self.heroDataList  	= param.addLeadArray 	-- 可选择的英雄
	self.stage			= param.stage			-- 当前关卡
	self.receiveStages 	= param.receiveStages 	-- 已领取的宝箱
	self.maxLeadLimit	= param.maxLeadLimit 	-- 最大带兵量
	self.lastResetTimes = param.lastResetTimes 	-- 重置次数
	self.maxStagePass 	= param.maxStagePass	-- 是否通关
	self.maxPassedGroupId = param.maxPassedGroupId	-- 当前已通关的难度级别
	self.passedMaxGroup    = param.passedMaxGroup  -- 是否通过前三关
    self.curTroop = 0
	self.endlessEndTime = tonumber(param.endlessEndTime) or 0 --无尽试炼结束时间
	
    if param.army then
    	local troop =  string.split(param.army, "|")
    	for k,v in pairs(troop) do
    		  local  troopData = string.split(v, ";")
    		  if #troopData > 2 then
    		  	 self.curTroop =  self.curTroop + troopData[2]
    		  	end    		
    	end
    end  

	local stage_ = tonumber(self.stage)
	if stage_ > 0 then
		stage_ = (stage_ - 1) * 2 + 1
	else
		stage_ = 1
	end
	CCSafeNotificationCenter:postNotification("PveMapNode_v2_updateView", CCInteger:create(atoi(stage_)))

	if param.noPopup == nil then
		-- 选择难度
		if (not self.groupId or tonumber(self.groupId) < 1)
		or (self:isEndlessChallengeOpen() and self.heroPveViewNum == 1 and self.passedMaxGroup == "1") then
			local view = Drequire("game.Training.HeroPveLevelSelectView"):create()
			PopupViewController:call("addPopupView", view)
			self.heroPveViewNum = self.heroPveViewNum + 1
			return
		end
		
		if not self.m_queueArray or #self.m_queueArray == 0 then
			local PveController = require("game.Training.PveController")
			PveController:getInstance():openHeroSelect()
			return
		else
			CCSafeNotificationCenter:postNotification("PveHeroView_SelectHeroUpdate")
		end
	end
end


function PveDataController:getTotalStar()
	if self.starList == nil or #self.starList == 0 then 
		return 0
	end
	-- dump(self.starList , "self.starList")
	local star = 0
	for k,v in pairs(self.starList) do 
		MyPrint("getTotalStar ",v)
		if v ~= "" then 
			star = star + tonumber(v)
		end
	end
	return star
end

function PveDataController:getHeroLeadForce( heroid)
	--Dprint("@@ getHeroLeadForce", heroid)
	for k,v in pairs(self.heroDataList) do
		if tonumber(heroid) == tonumber(v.generalId) then
			return v.addLead
		end
	end
	return 0
end

function PveDataController:getLevelStar(level)
	-- dump(self.starList,"self.starList in getlevel star")
	if self.starList == nil or #self.starList == 0 or tonumber(level) > #self.starList then 
		return 0 
	end
	local star = self.starList[tonumber(level) ]
	-- MyPrint("PveDataController:getLevelStar star",star)
	if star == nil or star == "" then 
		return 0
	end
	return tonumber(star)
end

function PveDataController:getPveMarchHeroIds()
	local index = 1
	local ret = {}
	local retZero = {}
	for k,v in pairs(self.m_queueArray or {}) do 
		-- dump(v,"per queue data")
		local heroid = v.generalId
		if atoi(v.leadLimit) > 0 then
			ret[index] = heroid
			index = index+1
		else
			table.insert( retZero, #retZero+1, heroid )
		end
	end
	for k, v in ipairs(retZero) do
		table.insert( ret, #ret+1, v)
	end
	return ret
end

function PveDataController:getPveMarchHeroInfoById(heroId)
	for k, v in pairs(self.m_queueArray) do 
		if v.generalId == heroId then
			return v
		end
	end
	return {}
end

function PveDataController:sendChallengePve(dict)
	local tmp = dictToLuaTable(dict)
	-- dump(tmp,"sendChallengePve")
	local pos     = tmp.XXindex
	local army    = tmp.army
	local queueId = tmp.queueId
	local stage   = tmp.level
	local isEndless   = tmp.isEndless

	self.isAttacing = true
	--- 播放动画
	CCSafeNotificationCenter:postNotification("MsgShowOremoveEffect", CCString:create(tostring(stage)))

	if isEndless == "1" then
		utils.requestServer( 'endlessChall.challenge', 
		{{"stage",CCInteger:create(stage)},
		{"queueId",CCInteger:create(queueId)},
		{"army",CCString:create(army)}}, 
		true, function ( tbl )
			-- dump( tbl, 'endlessChall.challenge,,,' , 10)
			local PveController = require("game.Training.PveController")
			PveController:getInstance():OpenBattleResultLater(isEndless)

			if self.queueArray then
				for i, v in pairs(self.queueArray) do
					if tonumber(v.generalId) == tonumber(tbl.generalId) then
						v.army 			= tbl.army
						v.leadLimit 	= tbl.leadLimit
						v.maxLeadLimit 	= tbl.maxLeadLimit
						break
					end
				end
	
				CCSafeNotificationCenter:postNotification("PveHeroView_SelectHeroUpdate")
			end
	
			self.challegeResult = tonumber(tbl.result) == 1
			self.isPass = atoi(tbl.isPass) == 1
			self.challegeGeneralId = tbl.generalId

		end ,
		false, 
		function () 
			self.isAttacing = false
			CCSafeNotificationCenter:postNotification("MsgShowOremoveEffect")
		end)
	else
		local cmd = Drequire("game.Training.command.PveStartChallegeCmd"):create(queueId,army, function(tbl)

			--dump(tbl, "@@ PveStartChallegeCmd")
			--- "@@ PveStartChallegeCmd" = {
			---     "_cok_"        = "366188001032"
			---     "addingTime"   = "1526372971"
			---     "army"         = "107007;111000|107106;111000"
			---     "generalId"    = "53530"
			---     "infoDic" = {
			---         "army"    = "107008;13524|107009;13524"
			---         "queueId" = 1
			---     }
			---     "leadLimit"    = "107709"
			---     "maxLeadLimit" = "111000"
			---     "queueId"      = "1"
			---     "result"       = "1"
			---     "stage"        = "10"
			---     "maxStagePass" = true
			--- }
	
	
			local PveController = require("game.Training.PveController")
			PveController:getInstance():OpenBattleResultLater()
	
			if self.queueArray then
				for i, v in pairs(self.queueArray) do
					if tonumber(v.generalId) == tonumber(tbl.generalId) then
						v.army 			= tbl.army
						v.leadLimit 	= tbl.leadLimit
						v.maxLeadLimit 	= tbl.maxLeadLimit
						break
					end
				end
	
				CCSafeNotificationCenter:postNotification("PveHeroView_SelectHeroUpdate")
			end
	
			self.challegeResult = tonumber(tbl.result) == 1
			self.challegeGeneralId = tbl.generalId
			self.maxStagePass 	= tbl.maxStagePass
			--Dprint("@@ PveStartChallegeCmd result",self.challegeResult)
	
		end, function (tbl)
			self.isAttacing = false
			CCSafeNotificationCenter:postNotification("MsgShowOremoveEffect")
		end)
		cmd:sendAndRelease()
	end
end

function PveDataController:refreshArmInfoInPve(dict)
	local index = 1
	self.armyString = {}
	for k,v in pairs(self.m_queueArray) do 
		local key = string.format("army_%d", index)
		local keyForce = string.format("forceNumMax_%d", index)
		local keyGeneralId = string.format("generalid_%d", index)
		local soldierMaxLevel = string.format("soldierMaxLevel_%d", index)

        dict:setObject(CCString:create(v.army), key)                -- 可选择士兵
        dict:setObject(CCString:create(v.leadLimit), keyForce)      -- 队列上限
        dict:setObject(CCString:create(v.generalId), keyGeneralId)  -- 英雄id
		if v.soldierMaxLevel then
			dict:setObject(CCString:create(v.soldierMaxLevel), soldierMaxLevel)  -- 最大士兵等级
		end
		index = index + 1
	end
	dict:setObject(CCString:create(tostring(#self.m_queueArray)), "troopTypeNum")
end


function PveDataController:getHeroIdBy( queueId )
	if tonumber(queueId) ==  -1 then 
		local ret = {} 
		for k ,v in pairs(self.m_queueArray) do
			ret[k] = v.generalId
		end
		return ret
	end
	if self.m_queueArray == nil or self.m_queueArray[tonumber(queueId)] == nil then 
		return ""
	end
	return self.m_queueArray[queueId].generalId
end

function PveDataController:getQueueInfoById(heroId)
	if self.m_queueArray then
		for i, v in ipairs(self.m_queueArray) do
			if tonumber(v.generalId) == tonumber(heroId) then
				return v
			end
		end
	end
	return nil
end

function PveDataController:getNpcDataBy( base_id )

	-- dump(self.m_enemyData,"getNpcDataBy")
	if self.m_enemyData == nil then 
		MyPrint("npcc data is nil ")
		return nil 
	end

	for k,v in pairs(self.m_enemyData) do
		if tostring(base_id) == v.npcId then 
			MyPrint("base_id",base_id)
			return v 
		end 
	end
	return nil 
end

function PveDataController:geLevelScore(level)
	return self.levelScore[level]
end

function PveDataController:getLevelBaseScore( level )
	return self.levelbaseScore[level]
end

function PveDataController:getNowProgressTerm( level )
	return self.levelProgress[level]
end

function PveDataController:getNpcDataByIndex( pos )
	MyPrint("getNpcDataByIndex =",pos)
	-- dump(self.m_enemyData ,"npcData in level ")
	if self.m_enemyData == nil then
		return nil
	end
	return self.m_enemyData[tonumber(pos)]
end

-- 无尽的试炼
function PveDataController:isEndlessChallengeOpen()
	return CCCommonUtilsForLua:isFunOpenByKey("endless_hero_challenge")
end

function PveDataController:refreshEndlessAllLevelBase(param)
	self.stage			= param.stage			-- 当前关卡
	self.receiveStages 	= param.recvMaxStage 	-- 已领取的宝箱
	self.maxLeadLimit	= param.maxLeadLimit 	-- 最大带兵量
	self.leadRate       = param.leadRate -- 进度超过玩家百分比
	self.groupId        = 4 -- 无尽的试炼当前难度为4
    self.curTroop = 0
	self.enemyInitArmyNum = tonumber(param.enemyInitArmyNum) or 1 -- 当前关的兵数量
    
    if param.army then
    	local troop =  string.split(param.army, "|")
    	for k,v in pairs(troop) do
    		  local  troopData = string.split(v, ";")
    		  if #troopData >= 2 then
    		  	 self.curTroop =  self.curTroop + troopData[2]
    		  	end    		
    	end
    end  

	self.m_queueArray  	= param.queueArray or {} -- 英雄队列

	local stage_ = tonumber(self.stage)
	stage_ = stage_ % 15 == 0 and 15 or stage_ % 15
	if stage_ > 0 then
		stage_ = (stage_ - 1) * 2 + 1
	else
		stage_ = 1
	end
	CCSafeNotificationCenter:postNotification("PveMapNode_v2_updateView", CCInteger:create(atoi(stage_)))

	CCSafeNotificationCenter:postNotification("PveHeroView_SelectHeroUpdate")
end

function PveDataController:setHeroPveViewNum(value)
	self.heroPveViewNum = value
end

function PveDataController:isInEndlessView()
	return self:isEndlessChallengeOpen() and atoi(self.groupId) == 4
end

function PveDataController:getEnlessRewardConfig()
    self.endlessRewardStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "endless_hero_challenge", "k12")
	if self.endlessRewardStr == "" then
		self.endlessRewardStr = "43002729;43002728;43002727"
	end
end

function PveDataController:getEnlessSoldierConfig()
	local ratioStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "endless_hero_challenge", "k6")
	if string.isNilOrEmpty(ratioStr) then
		self.endlessSoldierRatio = 5000
	else
		self.endlessSoldierRatio = atoi(ratioStr)
	end
end

function PveDataController:getEnlessBuffConfig()
	self.endlessBuffConfig = CCCommonUtilsForLua:getGroupByKey("endless_hero_challenge_buff_dialog")
end

function PveDataController:getEffectDialog(effectId)
	local dialogId = ""
	local id = ""
	for k, v in pairs(self.endlessBuffConfig or {}) do
		if v.effectId == effectId then
			dialogId = v.dialogId
			id = v.id
		end
	end
	return dialogId, id
end

function PveDataController:getEndlessRewardByStage(stage)
	local rewardArr = string.split(self.endlessRewardStr, ";")
	local rewardId = "43002727"
	if atoi(stage) % 10 == 0 then
		rewardId = rewardArr[1]
	elseif atoi(stage) % 5 == 0 then
		rewardId = rewardArr[2]
	else
		rewardId = rewardArr[3]
	end
	return rewardId
end

function PveDataController:parseEndlessReward()
	local rewardArr = string.split(self.endlessRewardStr, ";")
	local titleArr = {"52052116", "52052117", "52052118"}
	local function doRefresh()
		local rewardTab = {}
		for i = 1, #(rewardArr or {}) do
			local titleStr = getLang(titleArr[i] or "52052118")
			rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
			local rwd = GlobalData:call("getCachedRewardData", rewardArr[i])
			local rwdData = arrayToLuaTable(rwd)
			for _, v in pairs(rwdData) do
				rewardTab[#rewardTab + 1] = v
			end
		end
		local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, 1, getLang("671114"), "")
		PopupViewController:call("addPopupView", view)
	end

	local rewards = {}
	for i = 1, #(rewardArr or {}) do
		rewards[#rewards+1] = rewardArr[i]
	end

	XEvtTimer:getMultiReward(rewards, function()
        for i = 1, #rewards do
        	XEvtTimer:getRewardById(rewards[i], function()
        	end)
        end

        doRefresh()
	end)
end

function PveDataController:dealWithEndlessBuffData(data)
	local buffData = {}
	local tempData = {}
	local buffTempData = {}
	for k, v in pairs(data) do
		local arr =  string.split(v,";")
		local dialogId, id = self:getEffectDialog(arr[1]) 
		if dialogId == "" then
			dialogId = v
		end
		local temp = {
			id = id, 
			dialog = dialogId .. ";" .. arr[2],
		} 
		tempData[dialogId] = temp
	end

	for k, v in pairs(tempData) do
		table.insert(buffTempData, #buffTempData+1, v)
	end

	table.sort( buffTempData, function (a, b)
		return atoi(a.id) < atoi(b.id)
	end )

	for k, v in pairs(buffTempData) do
		table.insert(buffData, #buffData+1, v.dialog)
	end
	return buffData
end

return PveDataController
