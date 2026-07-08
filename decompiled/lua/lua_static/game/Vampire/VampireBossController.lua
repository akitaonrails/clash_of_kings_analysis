-- 暗影之主控制类
local VampireBossController = class("VampireBossController")
local _VampireBossController_ = _VampireBossController_ or nil

function VampireBossController.getInstance()
    if not _VampireBossController_ then
        _VampireBossController_ = VampireBossController.new()
		guiCommonGlobal.controllerAutoPurge(_VampireBossController_)
    end
    return _VampireBossController_
end

function VampireBossController:ctor()
	self.m_refreshDataKey = "Vampire_data_back"
	self.m_dataConfig = nil
end

function VampireBossController:purge()
	self.m_data = nil
	self.m_dataConfig = nil
end

function VampireBossController:checkBeOpen()
	local result = false
	if CCCommonUtilsForLua:isFunOpenByKey("vampire_coming") then

		if isCrossServerNow() then
			-- LuaController:flyHint("", "", "跨服时不适用boss")   --610002=跨服时，不可使用本功能
			return false
		end
		result = ActivityController.getInstance():isActivityOpenWithTime("57679")
		-- dump(result, "VampireBossController:checkBeOpen result 222222222 ")
		-- result = true
	end

	return result
end
-- 协议名： vampire_comping.ui
-- 发送：
-- 返回：
-- 	activityEndTime (long) 活动结束时间
-- 	score2box (Sting) 积分对应宝箱 20;43007347|40;43007347|60;43007347
-- 	stateType (int) 阶段类型 1 2 3
-- 	stateEndTime (long) 阶段结束时间
-- 	activityWeek (int) 第几周

-- 	bossId (Sting) attack表的id
-- 	pointId (int) 世界点id
-- 	maxArmyNum (long) 最大兵力
-- 	curArmyNum (long) 当前兵力
	
-- 	attackLimit (int) 攻击次数回复上限
-- 	curAttackNum (int) 现在拥有的攻击次数
-- 	score (long) 当前用户积分
-- 	gotReward (String) 已领取积分 20;40;60
	
	
-- 2、领取宝箱奖励
-- 协议名： vampire_comping.reward
-- 发送：
-- 		score (int) 要领取的积分进度
-- 返回：
-- 	rewardArr

function VampireBossController:reqSeverBossInfo(beForce)
	-- if self.m_data == nil or beForce then
	if true then
		utils.requestServer( 'vampire_comping.ui', 
			{}, nil, function ( tbl )
			self:parseData(tbl)
			--   CCSafeNotificationCenter:postNotification("AllPeopleActView_refresh")
		end )
	else
		gNotifierCenter:trigger(self.m_refreshDataKey)
	end
end

function VampireBossController:parseData(data)
	dump(data, "data is:")
	data.stateEndTime = (tonumber(data.stateEndTime) or 0) / 1000 
	data.score = tonumber(data.score)
	data.maxArmyNum = tonumber(data.maxArmyNum)
	data.curArmyNum = tonumber(data.curArmyNum)
	data.pointId = tonumber(data.pointId)
	data.stateType = tonumber(data.stateType)
	-- data.score = tonumber(data.score)
	-- data.score = tonumber(data.score)
	local tbl = string.splitNSep(data.score2box, "|;" )
	local tbl2 = string.split(data.gotReward, ";")
	local scoreTbl = {}
	local scoreTmp = {}
	for i, group in ipairs(tbl) do
		local tmp = {
			score = tonumber(group[1]),
			rewardId = group[2],
			state = "0",
		}
		scoreTbl[i] = tmp
		scoreTmp[group[1]] = tmp
	end
	
	for i, num in pairs(tbl2) do
		-- dump(num, "num is:")
		if scoreTmp[num] then
			scoreTmp[num].state = "1"
		end
	end
	data.scoreTbl = scoreTbl
	data.maxWave = tonumber(data.maxWave)
	data.curWave = tonumber(data.curWave)
	data.nextWaveTime = (tonumber(data.nextWaveTime) or 0) / 1000
	data.winType = tonumber(data.winType)
	data.winWaveNum = tonumber(data.winWaveNum)
	self.m_data = data
	gNotifierCenter:trigger(self.m_refreshDataKey)
end

function VampireBossController:getBossInfoData()
	-- dump(self.m_data, "VampireBossController getBossInfoData data is:")
	return self.m_data or {}
end

function VampireBossController:getDataConfig()
	if self.m_dataConfig == nil then
		-- local data = acitvity_vampirecoming
		local data = CCCommonUtilsForLua:getPropDictByIdGroup("data_config", "acitvity_vampirecoming")
		local tbl = {}
		local tmp = string.split(data.k3 or "60;1",";")
		tbl.recoverTime = tmp[1]
		tbl.recoverCount = tmp[2]
		self.m_dataConfig = tbl
	end
	return self.m_dataConfig
end

function VampireBossController:createCurBossSpine()
	if self.m_data == nil then
		return nil
	end
	local m_isRenma = true
	local jsonFile = "Spine/World/rm.json"
	local atlasFile = "World/World_3.atlas"
	if DynamicResourceController2:call("checkDynamicResource", "worldboss")  then
		local bossId = self.m_data.bossId
		local jsonName = CCCommonUtilsForLua:getPropByIdGroup("worldboss", m_BossId, "monster_update")
	 	local fileUtils = cc.FileUtils:getInstance()
		local wirtePath = fileUtils:getWritablePath()
		local jsonTempFile = string.join("", wirtePath, "dresource/", jsonName, ".json")
		local atlasName = CCCommonUtilsForLua:getPropByIdGroup("worldboss", m_BossId, "atlas")
		local atlasTempFile = string.join("", wirtePath, "dresource/", atlasName, ".atlas")

	 if fileUtils:isFileExist(jsonTempFile) and fileUtils:isFileExist(atlasTempFile) then
			m_isRenma = false;
			jsonFile = jsonTempFile
			atlasFile = atlasTempFile
		end
	end
	
	local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
	if animationObj then 
		animationObj:setToSetupPose()
		animationObj:setAnimation(0, actname, true) --初始状态都是待机
	end
	return animationObj
end


return VampireBossController