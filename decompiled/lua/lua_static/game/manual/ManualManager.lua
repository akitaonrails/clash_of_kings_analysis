local ManualManager = ManualManager or {}
local userdefault = CCUserDefault:sharedUserDefault()
local ManualPrefix = "Manual_"
--主界面配置
local manualConfig = {}
--二级界面配置
local manual2Config = {}
--评估配置
local manualCalc = {}

--art of name
local MANUAL_TECH = 1 --科技
local MANUAL_HIGH_T = 2 --贤者之塔
local MANUAL_SUIT = 3 --套装
local MANUAL_DRAGON_C = 4 --龙晶
local MANUAL_DRAGON = 5 --龙
local MANUAL_DRAGON_L = 6 --龙语
local MANUAL_LORD = 7 --领主
local MANUAL_MILITARY_R = 8 --军衔
local MANUAL_VIP = 9 --VIP
local MANUAL_HERO = 10 --英雄

--goType2buildId
local goType2buildType = {
	["1"] = 403000,
	["3"] = 429000,
	["6"] = 431000,
}


function ManualManager:initConfig(dataConfig)
	--if CCCommonUtilsForLua:isFunOpenByKey("power_info") == false then return end
	if dataConfig == nil then 
		return 
	end
	
	if table.isNilOrEmpty(manualCalc) then
		manualCalc = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "manual_calc"))
	end
	if table.isNilOrEmpty(manualConfig) then
		manualConfig = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "manual"))
	end
	if table.isNilOrEmpty(manual2Config) then
		manual2Config = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "manual_child"))
	end
	-- dump(manualCalc, "manualCalc")
	-- dump(manualConfig, "manualConfig")
	-- dump(manual2Config, "manual2Config")
	
	local manualDataConfig = dataConfig:objectForKey("power_info")
	if nil ~= manualDataConfig then
		manualDataConfig = tolua.cast(manualDataConfig, "CCDictionary")
		if nil ~= manualDataConfig then
			manualDataConfig = dictToLuaTable(manualDataConfig)
			if nil ~= manualDataConfig then
				ManualManager.manualOpen = tonumber(manualDataConfig.k1) --成长手册开启功能
				ManualManager.showCD = tonumber(manualDataConfig.k2) --显示间隔
			end
		end
	end
end

function ManualManager:getManualConfig()
	local config = {}

	local mainCityLv = FunBuildController:call("getMainCityLv")
	for index, value in ipairs4ScatteredT(manualConfig) do
		local childs = splitString(value.child, ";")
		local push = false
		for _, v in ipairs(childs) do
			local t = manual2Config[v]
			local level = tonumber(t.level)
			if (mainCityLv >= level) then
				push = true
				break
			end
		end

		if push then
			config[#config + 1] = value
		end
	end

	return config
end

function ManualManager:getDetailConfig(id)
	local data = manualConfig[id]
	local config = {}
	local childs = splitString(data.child, ";")
	local mainCityLv = FunBuildController:call("getMainCityLv")

	for index, value in ipairs(childs) do
		local t = manual2Config[value]
		local level = tonumber(t.level)
		if (mainCityLv >= level) then
			config[#config + 1] = t
		end
	end

	return config
end

function ManualManager:getSystemStars(calcId, goType)
	local stars = 0
	local molecule = 0

	local data = manualCalc[calcId]
	local denominator = data.k1
	local starRange = splitString(data.k3, "|")
	local realRange = {}
	for index, value in ipairs(starRange) do
		local t = splitString(value, ";")
		realRange[#realRange + 1] = t
	end

	local globalData = GlobalData:call("shared")
	local playerInfo = globalData:getProperty("playerInfo")

	goType = tonumber(goType)

	if (goType == MANUAL_TECH) then
		local scienceInfo = globalData:getProperty("scienceInfo")
		local infoMap = scienceInfo:getProperty("infoMap")
		for k, v in pairs(infoMap) do
			molecule = molecule + v:getProperty("scienceLv")
		end
	elseif (goType == MANUAL_HIGH_T) then
		local highTechData = HighTechController.getInstance():getHighTechInfo()
		--dump(highTechData, "highTechData")
		for _, techInfo in pairs(highTechData) do
			if (techInfo.level) then
				molecule = molecule + techInfo.level
			end
		end
	elseif (goType == MANUAL_SUIT) then
		--不连龙晶
		for i = 0, 5 do
			local uuid = EquipmentController:call("FindOnEquipBySite", i)
			if (uuid ~= "") then
				local info = EquipmentController:call("getMyEquipInfoByUuid", uuid)
				if (info) then
					molecule = molecule + info:call("getWeight")
					MyPrint("equip power", info:call("getPower"))
				end
			end
		end
	elseif (goType == MANUAL_DRAGON_C) then
		--龙晶
		local uuid = EquipmentController:call("FindOnEquipBySite", 6)
		if (uuid ~= "") then
			local info = EquipmentController:call("getMyEquipInfoByUuid", uuid)
			if (info) then
				molecule = molecule + info:call("getCost")
				MyPrint("MANUAL_DRAGON_C cost", info:call("getCost"))
			end
		end
	elseif (goType == MANUAL_DRAGON) then
		local dragons = DragonController:call("getDragonVector")
		for _, dragonInfo in ipairs(dragons) do
			molecule = molecule + dragonInfo:call("getLevel")
		end
	elseif (goType == MANUAL_DRAGON_L) then
		local curKid = KnightTitleController:call("getCurrentOnId")
		if curKid > 0 then
			local kInfo = KnightTitleController:call("getKnightInfoById", curKid)
			local bedgeIdVec = kInfo:getProperty("mateVec")
			local size = #bedgeIdVec
			dump(bedgeIdVec, "bedgeIdVec")
			for i = 1, size do
				local itemId = bedgeIdVec[i]
				local info = ToolController:call("getToolInfoByIdForLua", itemId)
				local icon = info:getProperty("icon")
				local lv = string.match(icon, "%d+")
				MyPrint("lv", lv)
				lv = tonumber(lv)
				if (lv) then
					molecule = molecule + math.pow(2, lv - 1)
				end
			end
		end
	elseif (goType == MANUAL_LORD) then
		molecule = playerInfo:getProperty("level")
	elseif (goType == MANUAL_MILITARY_R) then
		local armedInfo = ArmedRankController:call("getArmedRankInfo")
		molecule = armedInfo:call("getLevel")
	elseif (goType == MANUAL_VIP) then
	    local SVIPLevel = playerInfo:getProperty("SVIPLevel")
	    local vipPoints = playerInfo:getProperty("vipPoints")
	    molecule = VipUtil:call("getVipLevel", vipPoints) + SVIPLevel
	elseif (goType == MANUAL_HERO) then
		local heroManager = require("game.hero.HeroManager")
		local heroInfo = heroManager:getHeroInfo()
		for k, v in pairs(heroInfo) do
			if v.level then
				molecule = molecule + v.level
			end
		end
	end

	if (denominator == 0) then 
		MyPrint("denominator can't be zero!")
		return 0 
	end

	MyPrint("getSystemStars", goType, molecule, denominator)
	local percent = (molecule / denominator) * 100
	MyPrint("getSystemStars", percent)

	--protect
	if percent < 0 then percent = 0 end
	if percent > 100 then percent = 100 end

	for _, range in ipairs(realRange) do
		local down = tonumber(range[1])
		local up = tonumber(range[2])

		if percent < down then
			break
		elseif percent > up then
			stars = stars + 0.5
		else
			stars = stars + 0.5
			break
		end
	end

	return stars
end

function ManualManager:gotoSystem(goType, id)
	goType = tonumber(goType)

	ManualManager:visitSystem(id)

	if (goType == MANUAL_DRAGON_L or goType == MANUAL_SUIT or goType == MANUAL_TECH) then
		local buildType = goType2buildType[tostring(goType)]

		local buildId = FunBuildController:call("getMaxLvBuildByType", buildType)    
		if buildId and tonumber(buildId) == 0 then
	        LuaController:flyHint("", "", getLang("E100174"))
	        return
	    end

	end

	if (goType == MANUAL_TECH) then
	    local dict = CCDictionary:create() 
	    dict:setObject(CCString:create("ScienceListView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	elseif (goType == MANUAL_HIGH_T) then
		local HighTechBookView = require("game.HighTech.HighTechView")
		local view = HighTechBookView.create()
		PopupViewController:call("addPopupInView", view)
	elseif (goType == MANUAL_SUIT) then
		local dict = CCDictionary:create() 
	    dict:setObject(CCString:create("SuitListView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	elseif (goType == MANUAL_DRAGON_C) then
		local dict = CCDictionary:create() 
	    dict:setObject(CCString:create("EquipLongjingView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	elseif (goType == MANUAL_DRAGON) then
		--关闭之前的界面 不然会有bug
		PopupViewController:call("removeAllPopupView")

		if CCCommonUtilsForLua:isFunOpenByKey("dragon_lua") then
			local view = Drequire("game.NewDragon.NewDragon_V2.DragonListNewView"):create()
			PopupViewController:call("addPopupInView", view)
		else
			local dict = CCDictionary:create() 
		    dict:setObject(CCString:create("DragonCaveView"), "name")
		    LuaController:call("openPopViewInLua", dict)
		    
			local dict = CCDictionary:create() 
		 	dict:setObject(CCString:create("DragonListView"), "name")
		 	LuaController:call("openPopViewInLua", dict)
		end
	elseif (goType == MANUAL_DRAGON_L) then
        local view = require("game.CommonPopup.Knight.KnightListView"):create()
        PopupViewController:addPopupInView(view)
	elseif (goType == MANUAL_LORD) then
		local dict = CCDictionary:create() 
	    dict:setObject(CCString:create("GeneralsPopupView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	elseif (goType == MANUAL_MILITARY_R) then
		local dict = CCDictionary:create() 
	    dict:setObject(CCString:create("ArmedStateView"), "name")
	    LuaController:call("openPopViewInLua", dict)
	elseif (goType == MANUAL_VIP) then
	    local vipView = Drequire("game.Vip.VipDetailView"):create()
	    PopupViewController:addPopupInView(vipView)
	elseif (goType == MANUAL_HERO) then
		local lua_path = "game.hero.NewUI_v2.HeroListView"
		local view = Drequire(lua_path):create(1)
		PopupViewController:call("addPopupInView", view)	
	end

	--二级界面打点
end

function ManualManager:visitSystem(id)
	if not id then 
		return
	end
	local key = ManualPrefix .. id
	userdefault:setBoolForKey(key, true)
	userdefault:flush()
end

function ManualManager:hasVisitedSystem(id)
	local key = ManualPrefix .. id
	return userdefault:getBoolForKey(key)
end

function ManualManager:isSystemNewVisible(id)
	local data = manual2Config[id]
	local mainCityLv = FunBuildController:call("getMainCityLv")
	local level = tonumber(data.level)
	if mainCityLv >= level then
		local visited = ManualManager:hasVisitedSystem(id)
		if (visited == true) then
			return false
		else
			return true
		end
	end

	return false
end

function ManualManager:isSystemSetNewVisible(childs)
	local childt = splitString(childs, ";")
	for _, cid in ipairs(childt) do
		local visible = ManualManager:isSystemNewVisible(cid)
		if visible == true then return true end
	end

	return false
end

function ManualManager:saveLocalShowCD()
	if ManualManager.showCD == nil then return false end
	local key = ManualPrefix .. "nextShowTime"
	local current = math.floor(GlobalData:call("getTimeStamp"))
	local nextShowTime = current + ManualManager.showCD
	userdefault:setStringForKey(key, tostring(nextShowTime))
	userdefault:flush()
end

function ManualManager:cdHasFinished()
	local key = ManualPrefix .. "nextShowTime"
	local nextShowTime = userdefault:getStringForKey(key, "")
	if (nextShowTime == "") then return true end
	nextShowTime = tonumber(nextShowTime)
	local current = math.floor(GlobalData:call("getTimeStamp"))
	return current > nextShowTime
end

function ManualManager:isManualVisible()
	local mainCityLv = FunBuildController:call("getMainCityLv")
	if ManualManager.manualOpen == nil then return false end

	if (mainCityLv >= ManualManager.manualOpen) then
		return true
	end

	return false
end

function ManualManager:isManualShowInMainCity()
	local open = ManualManager:isManualVisible()
	if open == false then return false end

	local first = userdefault:getBoolForKey(ManualPrefix .. "first")
	--MyPrint("first", first)
	if (first == false) then
		return true
	else
		local cdOk = ManualManager:cdHasFinished()
		if cdOk == false then return false end
		local mainCityLv = FunBuildController:call("getMainCityLv")
		for index, value in ipairs4ScatteredT(manualConfig) do
			local childs = splitString(value.child, ";")
			for _, id in ipairs(childs) do
				local show = ManualManager:isSystemNewVisible(id)
				if (show == true) then return true end 
			end 
		end
	end

	return false
end

return ManualManager
