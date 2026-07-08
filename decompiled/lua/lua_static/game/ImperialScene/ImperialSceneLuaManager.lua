require("game.ImperialScene.ImperialNpc")

ImperialSceneLuaManager = class("ImperialSceneLuaManager")

local OpenLeftCityCmd = class("OpenLeftCityCmd", LuaCommandBase)

function OpenLeftCityCmd.create( openType, notifyMainScene )
	Dprint("OpenLeftCityCmd.create")
	local ret = OpenLeftCityCmd.new()
	ret:initWithName("branchcity.open")
	ret.notifyMainScene = true
	
	if notifyMainScene ~= nil then
		ret.notifyMainScene = notifyMainScene
	end

	if openType ~= -1 then
		ret:putParam("branchCityType", CCInteger:create(openType))
	end
	return ret
end

function OpenLeftCityCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "branchcity.open" then
		return false
	end
	Dprint("OpenLeftCityCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		Dprint("OpenLeftCityCmd nil == params")
		return true
	end
	local tbl = dictToLuaTable(params)
	if nil ~= tbl["errorCode"] then
		Dprint("OpenLeftCityCmd:handleReceive ... errorCode .. " .. tbl["errorCode"])
		return true
	end

	local branchcityopen = tbl["branchcityopen"]
	ImperialSceneLuaManager.getInstance():handleOpenLeftScene(branchcityopen, self.notifyMainScene)

	return true
end

local ismanager = nil

function ImperialSceneLuaManager.getInstance()
	if nil == ismanager then
		ismanager = ImperialSceneLuaManager.new()
	end
	return ismanager
end

function ImperialSceneLuaManager:ctor(  )
	-- 左侧主城的解锁等级
	self.leftSceneOpenMinLevel = 100
	self.leftHeroOpenMinLevel = 100

	-- 是否已经打开了左侧主城
	self.branchcityopen = 0
	self.m_branchCityData = nil
end

function ImperialSceneLuaManager:isLeftSceneOpened(  )

	-- 分城是否开放
	Dprint("ImperialSceneLuaManager:isLeftSceneOpened self.branchcityopen ", self.branchcityopen)
	local switch = CCCommonUtilsForLua:call("isFunOpenByKey", "subcity")
	Dprint("ImperialSceneLuaManager:scene switch", switch)
	return (self.branchcityopen == 1 or self.branchcityopen == true) and switch
	
end

function ImperialSceneLuaManager.purge(	)
	Dprint("ImperialSceneLuaManager.purge")
	ismanager = nil
end

function ImperialSceneLuaManager:initData(dict, dataConfig)
	if nil == dict then
		return
	end

	if dataConfig ~= nil then
		local subcity_reward = dataConfig:objectForKey("subcity_reward")
		-- Dprint("subcity_reward", subcity_reward)
		if nil ~= subcity_reward then
			subcity_reward = tolua.cast(subcity_reward, "CCDictionary")
			-- Dprint("subcity_reward", subcity_reward)
			self.leftSceneOpenMinLevel = subcity_reward:valueForKey("k4"):intValue()
			-- Dprint("leftSceneOpenMinLevel", self.leftSceneOpenMinLevel)
			self.heroSceneOpenMinLevel = subcity_reward:valueForKey("k5"):intValue() -- 15 英雄殿堂地图解锁
		end
		-- 欧盟协议
		local permit_choose_country = dataConfig:objectForKey("permit_choose_country")
		if nil ~= permit_choose_country then
			permit_choose_country = tolua.cast(permit_choose_country, "CCDictionary")
			self.permit_choose_country = permit_choose_country:valueForKey("k1"):getCString()
			self.isInPermitCountry = false
			local tempRegCountry = GlobalDataCtr.getRegCountry()
			if string.find(self.permit_choose_country..";", tempRegCountry..";") ~= nil then
				self.isInPermitCountry = true
			end
		end
		-- 巨龙季后赛协议
		local dragon_state = dataConfig:objectForKey("dragon_state")
		if dragon_state then
			dragon_state = tolua.cast(dragon_state, "CCDictionary")
			dragon_state = dictToLuaTable(dragon_state)
			self.dragon_state_uidStr = ""
			self.dragon_state_isShow = false
			self.dragon_state_version = 0
			if nil ~= dragon_state.k1 then
				self.dragon_state_uidStr = dragon_state.k1
			end
			if nil ~= dragon_state.k2 then
				self.dragon_state_version = tonumber(dragon_state.k2)
			end
			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			local uid = playerInfo:getProperty("uid")
			local tempTbl = string.split(self.dragon_state_uidStr, ";")
			local preVerSion = cc.UserDefault:getInstance():getIntegerForKey("dragon_state", "0")
			if preVerSion < self.dragon_state_version and nil ~= tempTbl and #tempTbl > 0 then
				for k,v in pairs(tempTbl) do
					if tonumber(v) == tonumber(uid) then
						self.dragon_state_isShow = true
						break
					end
				end
			end
		end

		-- 加速道具批量
		local use_multy_speed_type = dataConfig:objectForKey("use_multy_speed_type")
		if use_multy_speed_type then
			use_multy_speed_type = tolua.cast(use_multy_speed_type, "CCDictionary")
			use_multy_speed_type = dictToLuaTable(use_multy_speed_type)
			self.use_multy_speed_Building = ""
			self.use_multy_speed_Science = ""
			self.use_multy_speed_Hightech = ""
			self.use_multy_speed_Hospital = ""
			self.use_multy_speed_Fort = ""
			self.use_multy_speed_Soldier = ""
			self.use_multy_speed_UpStar = ""
			self.use_multy_speed_Glory6 = ""
			self.use_multy_speed_Tactical = ""
			if nil ~= use_multy_speed_type.k1 then
				self.use_multy_speed_Building = use_multy_speed_type.k1
			end
			if nil ~= use_multy_speed_type.k2 then
				self.use_multy_speed_Science = use_multy_speed_type.k2
			end
			if nil ~= use_multy_speed_type.k3 then
				self.use_multy_speed_Hightech = use_multy_speed_type.k3
			end
			if nil ~= use_multy_speed_type.k4 then
				self.use_multy_speed_Hospital = use_multy_speed_type.k4
			end
			if nil ~= use_multy_speed_type.k5 then
				self.use_multy_speed_Fort = use_multy_speed_type.k5
			end
			if nil ~= use_multy_speed_type.k6 then
				self.use_multy_speed_Soldier = use_multy_speed_type.k6
			end
			if nil ~= use_multy_speed_type.k7 then
				self.use_multy_speed_UpStar = use_multy_speed_type.k7
			end
			if nil ~= use_multy_speed_type.k8 then
				self.use_multy_speed_Glory6 = use_multy_speed_type.k8
			end

			if nil ~= use_multy_speed_type.k9 then
				self.use_multy_speed_Tactical = use_multy_speed_type.k9
			end
			-- 锻造
			self.use_multy_speed_Forging = ""
			if use_multy_speed_type.k10 then
				self.use_multy_speed_Forging = use_multy_speed_type.k10
			end
			-- 先祖之魂
			self.use_multy_speed_RaceScience = ""
			if use_multy_speed_type.k11 then
				self.use_multy_speed_RaceScience = use_multy_speed_type.k11
			end
			--扩建
			self.use_multy_speed_Extension = ""
			if use_multy_speed_type.k12 then
				self.use_multy_speed_Extension = use_multy_speed_type.k12
			end
			--制造军械
			self.use_multy_speed_Armament = ""
			if use_multy_speed_type.k13 then
				self.use_multy_speed_Armament = use_multy_speed_type.k13
			end
			--士兵改造
			self.use_multy_speed_ArmyReform = ""
			if use_multy_speed_type.k14 then
				self.use_multy_speed_ArmyReform = use_multy_speed_type.k14
			end
		end

		-- 加速道具 类型
		local use_multy_goods_type = dataConfig:objectForKey("use_multy_goods_type")
		if use_multy_goods_type then
			use_multy_goods_type = tolua.cast(use_multy_goods_type, "CCDictionary")
			use_multy_goods_type = dictToLuaTable(use_multy_goods_type)
			self.use_multy_goods_Building = ""
			self.use_multy_goods_Science = ""
			self.use_multy_goods_Hightech = ""
			self.use_multy_goods_Hospital = ""
			self.use_multy_goods_Fort = ""
			self.use_multy_goods_Soldier = ""
			self.use_multy_goods_UpStar = ""
			self.use_multy_goods_Glory6 = ""
			self.use_multy_goods_Tactical = ""
			if nil ~= use_multy_goods_type.k1 then
				self.use_multy_goods_Building = use_multy_goods_type.k1
			end
			if nil ~= use_multy_goods_type.k2 then
				self.use_multy_goods_Science = use_multy_goods_type.k2
			end
			if nil ~= use_multy_goods_type.k3 then
				self.use_multy_goods_Hightech = use_multy_goods_type.k3
			end
			if nil ~= use_multy_goods_type.k4 then
				self.use_multy_goods_Hospital = use_multy_goods_type.k4
			end
			if nil ~= use_multy_goods_type.k5 then
				self.use_multy_goods_Fort = use_multy_goods_type.k5
			end
			if nil ~= use_multy_goods_type.k6 then
				self.use_multy_goods_Soldier = use_multy_goods_type.k6
			end
			if nil ~= use_multy_goods_type.k7 then
				self.use_multy_goods_UpStar = use_multy_goods_type.k7
			end
			if nil ~= use_multy_goods_type.k8 then
				self.use_multy_goods_Glory6 = use_multy_goods_type.k8
			end
			if nil ~= use_multy_goods_type.k9 then
				self.use_multy_goods_Tactical = use_multy_goods_type.k9
			end
			-- 锻造
			self.use_multy_goods_Forging = ""
			if use_multy_goods_type.k10 then
				self.use_multy_goods_Forging = use_multy_goods_type.k10
			end
			-- 先祖之魂
			self.use_multy_goods_RaceScience = ""
			if use_multy_goods_type.k11 then
				self.use_multy_goods_RaceScience = use_multy_goods_type.k11
			end
			--扩建
			self.use_multy_goods_Extension = ""
			if use_multy_goods_type.k12 then
				self.use_multy_goods_Extension = use_multy_goods_type.k12
			end
			--制造军械
			self.use_multy_goods_Armament = ""
			if use_multy_goods_type.k13 then
				self.use_multy_goods_Armament = use_multy_goods_type.k13
			end
			--士兵改造
			self.use_multy_goods_ArmyReform = ""
			if use_multy_goods_type.k14 then
				self.use_multy_goods_ArmyReform = use_multy_goods_type.k14
			end
		end
		-- 加速道具 城堡等级限制
		local use_multy_limit = dataConfig:objectForKey("use_multy_limit")
		if use_multy_limit then
			use_multy_limit = tolua.cast(use_multy_limit, "CCDictionary")
			use_multy_limit = dictToLuaTable(use_multy_limit)
			self.use_multy_limit_level = ""
			if nil ~= use_multy_limit.k1 then
				self.use_multy_limit_level = tonumber(use_multy_limit.k1)
			end
		end
	end

	local branchcityopen = dict:objectForKey("branchcityopen")
	Dprint("ImperialSceneLuaManager:initData branchcityopen", branchcityopen)
	if self.m_branchCityData == nil and branchcityopen ~= nil then
		self.m_branchCityData = branchcityopen:intValue()
	end

	--国王的援军
	--  - "newCompensateObj" = {
 -- -     "compensateCount" = "1"
 -- -     "recordObj" = {
 -- -         "lostPower"  = "900000"
 -- -         "reward"     = "wood,0,3585060|stone,0,60210|iron,0,209250|food,0,2565540|goods,200208,5|goods,200204,2"
 -- -         "rewardTime" = "1548091703000"
 -- -         "time"       = "1544091703000"
 -- -         "uid"        = "1897083838002012"
 -- -         "uuid"       = "8IJAEFHHJGJHJGJS"
 -- -     }
 -- - }
	if nil ~= dict:objectForKey("newCompensateObj") then
		local newCompensateObj = dict:objectForKey("newCompensateObj")
		newCompensateObj = tolua.cast(newCompensateObj, "CCDictionary")
		newCompensateObj = dictToLuaTable(newCompensateObj)
		self:setKingCompensateData(newCompensateObj)
	end
end

function ImperialSceneLuaManager:setKingCompensateData(tbl)
	Dprint("ImperialSceneLuaManager:setKingCompensateData")
	--设置国王的援军参数
	local t = GlobalData:call("shared")
    t:setProperty("KingCompensateCount", tonumber(tbl.compensateCount))

    self.m_kingCompensateTbl = tbl.recordObj
    --显示国王援助icon
	CCSafeNotificationCenter:call("postNotification", "push.battle.compensate")

end

function ImperialSceneLuaManager:getKingCompensateData(dict)
	Dprint("ImperialSceneLuaManager:getKingCompensateData ")
	dict:setObject(CCString:create(self.m_kingCompensateTbl.lostPower), "lostPower")
	dict:setObject(CCString:create(self.m_kingCompensateTbl.reward), "reward")
	dict:setObject(CCString:create(self.m_kingCompensateTbl.rewardTime), "rewardTime")
	dict:setObject(CCString:create(self.m_kingCompensateTbl.time), "time")
	dict:setObject(CCString:create(self.m_kingCompensateTbl.uid), "uid")
	dict:setObject(CCString:create(self.m_kingCompensateTbl.uuid), "uuid")
	local tempTbl = dictToLuaTable(dict)
end

function ImperialSceneLuaManager:setBranchOpenType( )
	if self.m_branchCityData ~= nil then
		self.branchcityopen = self.m_branchCityData
		self.m_branchCityData = nil
		Dprint("ImperialSceneLuaManager:setBranchOpenType self.branchcityopen", self.branchcityopen)

		-- 此时需要告知主城重新配置一下主城的HFViewport
		CCSafeNotificationCenter:call("postNotification", "msg_config_hfviewport")
	end
end

function ImperialSceneLuaManager:handleOpenLeftScene( bopen, notifyMainScene )
	Dprint("handleOpenLeftScene", bopen)
	Dprint("self.branchcityopen", self.branchcityopen)

	if nil == bopen then
		return
	end
	Dprint("bopen", bopen)
	self.branchcityopen = tonumber(bopen)
	if self.branchcityopen == 1 then
		Dprint("change self.branchcityopen")
		-- 抛消息告知主城
		if notifyMainScene then
			CCSafeNotificationCenter:call("postNotification", "left_scene_opened")
		end
		-- 请求宝箱数据
		NpcController.getInstance():getNpcRwd()
	elseif self.branchcityopen == 2 then
		-- 抛消息告知主城
		if CCCommonUtilsForLua:isFunOpenByKey("new_story_guide") then
			self.m_branchCityData = nil
			-- GuideControllder:call("setGuide", "")
		end

		-- if notifyMainScene then
		-- 	CCSafeNotificationCenter:call("postNotification", "hero_scene_opened")
		-- end
	end
end

function ImperialSceneLuaManager:checkAndOpenLeftScene(  )
	Dprint("ImperialSceneLuaManager:checkAndOpenLeftScene", self.branchcityopen)
	local isFirst = FunBuildController:call("getIsFirst")
	Dprint("ImperialSceneLuaManager:checkAndOpenLeftScene isFirst", isFirst)
	local viewCnt = PopupViewController:call("getCurrViewCount")
	Dprint("ImperialSceneLuaManager:checkAndOpenLeftScene viewCnt", viewCnt)
	Dprint("ImperialSceneLuaManager:checkAndOpenLeftScene leftSceneOpenMinLevel ", self.leftSceneOpenMinLevel)
	local mycitylv = FunBuildController:call("getMainCityLv")
	local switch = CCCommonUtilsForLua:call("isFunOpenByKey", "subcity")
	Dprint("ImperialSceneLuaManager:checkAndOpenLeftScene mycitylv", mycitylv)
	Dprint("ImperialSceneLuaManager:checkAndOpenLeftScene switch", switch)

	if self.branchcityopen ~= 1 then
		local playerInfo = GlobalData:call("getPlayerInfo")
		if playerInfo:call("getUpdirectSkip") and self:isLeftSceneOpened() == false then
			if CCCommonUtilsForLua:isFunOpenByKey("new_story_guide") then
				local cmd = OpenLeftCityCmd.create(1, false) -- 解锁英雄地图
				cmd:send()
			end

			local cmd = OpenLeftCityCmd.create(2, false) -- 解锁分城地图
			cmd:send()

			return
		end

		local needCheck = false
		local openType = 2
		if self.branchcityopen == 0 and (mycitylv >= atoi(self.heroSceneOpenMinLevel) and mycitylv < self.leftSceneOpenMinLevel)then
			needCheck = true
			openType = 1
		elseif (self.branchcityopen == 2 or self.branchcityopen == 0) and mycitylv >= self.leftSceneOpenMinLevel then
			needCheck = true
			openType = 2
		end
		Dprint("ImperialSceneLuaManager:checkAndOpenLeftScene", openType, isFirst, needCheck, switch)
		if CCCommonUtilsForLua:isFunOpenByKey("new_story_guide") then
			if openType == 1 and isFirst and needCheck and switch then
				-- 向后台发送解锁请求
				local cmd = OpenLeftCityCmd.create(openType) -- 解锁英雄地图
				cmd:send()
				return
			end
		end

		if isFirst == true 
			and viewCnt == 0 
			and needCheck == true
			and switch == true
			then
			-- 向后台发送解锁请求
			local cmd = OpenLeftCityCmd.create(openType) -- 解锁英雄地图
			cmd:send()
		end
	end
end

function ImperialSceneLuaManager:getPosIdByBuildingId( buildingId )

	if nil == buildingId then
		return 0
	end

	buildingId = tonumber(buildingId)
	local ret = buildingId % 100
	-- Dprint("getPosIdByBuildingId ", tostring(buildingId), tostring(ret))


	return ret
end

function ImperialSceneLuaManager:isShowBuildFenCheng(  )
	-- 这个可能会有等级限制
	return self.branchcityopen == 0 and FunBuildController:call("getMainCityLv") >= 13
end
