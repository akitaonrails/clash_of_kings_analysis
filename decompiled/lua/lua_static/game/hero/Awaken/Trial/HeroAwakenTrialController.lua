-- 英雄觉醒试炼控制类
local HeroAwakenTrialController = class("HeroAwakenTrialController")
local _HeroAwakenTrialController_ = _HeroAwakenTrialController_ or nil

function HeroAwakenTrialController.getInstance()
    if not _HeroAwakenTrialController_ then
        _HeroAwakenTrialController_ = HeroAwakenTrialController.new()
    end
    return _HeroAwakenTrialController_
end

function HeroAwakenTrialController:ctor()
	-- self.trialInfo = {}
	self.generalAwakeChallengeNum = PlayerInfoController:getGeneralAwakeChallengeNum()
	self.generalAwakeChallengeMaxNum = PlayerInfoController:getGeneralAwakeChallengeMaxNum()
end

function HeroAwakenTrialController:purge()
	self.trialInfo = nil
	self.trialRewardConfig = nil
	self.trailArmyTypeConfig = nil
	self.trialChallengeBuffConfig = nil
	self.buildingNameTbl = nil
end

function HeroAwakenTrialController:createUIIcon() 
    local normalServer = not isCrossServerNow()
    local funOpen = CCCommonUtilsForLua:isFunOpenByKey("hero_challenge_monster_siege")
    local resOk = DynamicResourceController2:call("checkDynamicResource", "HeroAwake_face")

    if normalServer and funOpen and resOk then
        self:tryCreateIcon()
    end
end

function HeroAwakenTrialController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function HeroAwakenTrialController:getIconConfig()
	return {iconName = "game.hero.Awaken.Trial.HeroAwakenTrialEnterIcon", iconType = 5}
end

function HeroAwakenTrialController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function HeroAwakenTrialController:reqInfo()
	utils.requestServer('generalAwakeChallenge.info', nil, nil, function ( tbl )
		-- dump( tbl, 'generalAwakeChallenge.info' , 10)
		self.trialInfo = tbl
		postNotification("MsgUpdateHeroTrialAwakenView")
	end )
end

function HeroAwakenTrialController:reqTrail(difficulty, monsterType, generalId, pointId)
	PopupViewController:call("forceClearAll", true)
    local  requestParam = {
		{"difficulty",CCInteger:create(atoi(difficulty))},
		{"monsterType",CCInteger:create(atoi(monsterType))},
		{"generalId",CCInteger:create(atoi(generalId))},
		{"pointId",CCInteger:create(atoi(pointId))},
	}
	utils.requestServer('generalAwakeChallenge.start', requestParam, nil, function ( tbl )
		-- dump( tbl, 'generalAwakeChallenge.start' , 10)
		self.generalAwakeChallengeNum = self.generalAwakeChallengeNum + 1
		postNotification("MsgHeroTrialAwakenChallengeStart")
		LuaController:flyHint("","",getLang("683524"))
	end )

	local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
    local selfIndex = WorldController:call("getIndexByPoint", selfPoint)
	local targetPoint = WorldController:call("getPointByIndex", atoi(pointId))
	if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
		WorldMapView:call("gotoTilePoint", selfPoint)
	else
		SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, selfIndex)
	end

	XEvtTimer:delayTimer(0.5, function()
		WorldMapView:call("instance"):call("gotoTilePoint", targetPoint, false, -1, -1, 3)
	end)
end

function HeroAwakenTrialController:reqSweep(difficulty, generalId)
    local  requestParam = {
		{"difficulty",CCInteger:create(atoi(difficulty))},
		{"generalId",CCInteger:create(atoi(generalId))},
	}
	utils.requestServer('generalAwakeChallenge.sweep', requestParam, nil, function ( tbl )
		-- dump( tbl, 'generalAwakeChallenge.sweep' , 10)
		self.generalAwakeChallengeNum = self.generalAwakeChallengeNum + 1
		postNotification("MsgHeroTrialAwakenChallengeStart")
		LuaController:flyHint("","",getLang("683683"))
		self:reqInfo()
	end )
end

function HeroAwakenTrialController:reqOneReward(progress)
    local  requestParam = {
		{"progress",CCInteger:create(atoi(progress)-1)},
	}
	utils.requestServer('generalAwakeChallenge.oneReward', requestParam, nil, function ( tbl )
		-- dump( tbl, 'generalAwakeChallenge.oneReward' , 10)
		if tbl.rewardArray then
			createTableFlyReward(tbl.rewardArray)
		end
		local dict = CCDictionary:create()
		dict:setObject(CCInteger:create(atoi(progress)), "progress")
		postNotification("MsgUpdateHeroTrialAwakenRewardView", dict)
	end )
end

function HeroAwakenTrialController:reqAllReward()
	utils.requestServer('generalAwakeChallenge.allReward', nil, nil, function ( tbl )
		-- dump( tbl, 'generalAwakeChallenge.allReward' , 10)
		if tbl.rewardArray then
			createTableFlyReward(tbl.rewardArray)
		end
		self:reqInfo()
	end )
end

function HeroAwakenTrialController:getTrialArmyTypeConfig()
	if table.isNilOrEmpty(self.trailArmyTypeConfig) then
		self.trailArmyTypeConfig = {}
		local k1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "hero_challenge_monster_siege", "k1")
		if not string.isNilOrEmpty(k1) then
			local tbl = string.split(k1, "|") 
			for k, v in ipairs(tbl or {}) do
				local tmp = {}
				local arr = string.split(v, ";") 
				tmp.index = atoi(arr[1])
				tmp.icon = arr[2] .. ".png"
				tmp.type = 2
				table.insert(self.trailArmyTypeConfig, tmp)
			end
		end
	end
	return self.trailArmyTypeConfig
end

function HeroAwakenTrialController:getTrialRewardConfig()
	if table.isNilOrEmpty(self.trialRewardConfig) then
		self.trialRewardConfig = {}
		local xmlData = CCCommonUtilsForLua:getGroupByKey("general_awaken_challenge_reward")
		if xmlData then
			local all_data = {}
			for k, v in pairs(xmlData) do
				if table.isNilOrEmpty(all_data[v.generalid]) then 
					all_data[v.generalid] = {}
				end
				if table.isNilOrEmpty(all_data[v.generalid][v.difficulty]) then
					all_data[v.generalid][v.difficulty] = {}
				end
				local tmp = {
					level = v.level,
					rewardid = v.rewardid,
					basic_rewardid = v.basic_rewardid,
					state = "0"
				}
				table.insert(all_data[v.generalid][v.difficulty], tmp)
			end
			self.trialRewardConfig = all_data
		end
	end
	return self.trialRewardConfig
end

function HeroAwakenTrialController:getTrialChallengeBuffConfig()
	if table.isNilOrEmpty(self.trialChallengeBuffConfig) then
		local xmlData = CCCommonUtilsForLua:getGroupByKey("general_awaken_challenge_buff")
		if xmlData then
			local all_data = {}
			for k, v in pairs(xmlData) do
				if table.isNilOrEmpty(all_data[v.type]) then 
					all_data[v.type] = {}
				end

				local tmp = {
					difficulty = v.difficulty,
					dialog = v.dialog,
					dialog_num = v.dialog_num,
				}
				table.insert(all_data[v.type], tmp)
			end
			self.trialChallengeBuffConfig = all_data
		end
	end
	return self.trialChallengeBuffConfig
end

function HeroAwakenTrialController:openMainView()
		local funOpen = CCCommonUtilsForLua:isFunOpenByKey("hero_challenge_monster_siege")
		if not funOpen then
			LuaController:flyHint("","",getLang("146313"))
			return 
		end

		local normalServer = not isCrossServerNow()
		if normalServer then
			local view = Drequire("game.hero.Awaken.Trial.HeroAwakenTrialView"):create()
			PopupViewController:addPopupView(view)
		else
			LuaController:flyHint("","",getLang("683589"))
		end
end

function HeroAwakenTrialController:getBuildingNameByPoint(point)
	if table.isNilOrEmpty(self.buildingNameTbl) then
		self.buildingNameTbl = {}
		local k3 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "hero_challenge_monster_siege", "k3")
		local tbl = string.split(k3, "|")
		for k, v in ipairs(tbl) do
			local tblTmp = string.split(v, ",")
			local tmpData = {
				point = ccp(atoi(tblTmp[1]), atoi(tblTmp[2])),
				name = tblTmp[3] or ""
			}
			table.insert(self.buildingNameTbl, tmpData)
		end
	end
	local strName = ""
	for k, v in ipairs(self.buildingNameTbl or {}) do
		if v.point.x == point.x and v.point.y == point.y then
			strName = getLang(v.name)
		end
	end
	return strName
end

function HeroAwakenTrialController:addArmyAndDifficultyNode(param)
	local monsterType, monsterDifficulty, scale = -1, -1, 1
	if param:objectForKey("monsterType") ~= nil then
		monsterType = atoi(param:valueForKey("monsterType"):getCString())
	end
    if param:objectForKey("monsterDifficulty") ~= nil then
		monsterDifficulty = atoi(param:valueForKey("monsterDifficulty"):getCString())
	end
	if param:objectForKey("scale") ~= nil then
		scale = atoi(param:valueForKey("scale"):getCString())
	end
	local parent = param:objectForKey("parentNode")

	if parent then
		self:getTrialArmyTypeConfig()
		local armyData = self.trailArmyTypeConfig[atoi(monsterType) + 1]
		if monsterType > -1 then
			local data1 = {
				type = 2,
				icon = armyData.icon,
				index = armyData.index,
				canTouch = false
			}
			local cellHard = Drequire("game.hero.Awaken.Trial.HeroAwakenTrialLevelNode"):create()
			cellHard:setPosition(ccp(-65, -30))
			cellHard:setScale(scale)
			cellHard:refreshCell(data1)
			parent:addChild(cellHard)
		end
		if monsterDifficulty > -1 then
			local data2 = {
				type = 1,
				difficulty = atoi(monsterDifficulty) + 1,
				canTouch = false
			}
			local cellLevel = Drequire("game.hero.Awaken.Trial.HeroAwakenTrialLevelNode"):create()
			cellLevel:setPosition(ccp(-18, -30))
			cellLevel:setScale(scale)
			cellLevel:refreshCell(data2)
			parent:addChild(cellLevel)
		end
	end
end

function HeroAwakenTrialController:mergeRewardTbl(rewardTbl)
	local mergeTbl = {}
	for k, v in ipairs (rewardTbl or {}) do
		for subK, subV in pairs(v) do
			local id = subV.value.id
			if mergeTbl[id] then
				mergeTbl[id].value.num = tostring(atoi(mergeTbl[id].value.num) + atoi(subV.value.num))
			else
				mergeTbl[id] = clone(subV)
			end
		end
	end
	return mergeTbl
end

return HeroAwakenTrialController