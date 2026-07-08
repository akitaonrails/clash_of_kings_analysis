local BuildingBtnManager = class("BuildingBtnManager")

local BuildingBtnManagerInstance = BuildingBtnManagerInstance or nil

local buildType2btn = {
	--医院
	["411000"] = "game.buildingBtns_v2021.HospitalBtn",
	--大使馆
	["402000"] = "game.buildingBtns_v2021.EmbassyBtn",
	--英雄殿堂
	["433000"] = "game.buildingBtns_v2021.HeroBuildingBtn",
	--城墙
	["419000"] = "game.buildingBtns_v2021.CityWallBtn",

	-- 主堡
	["400000"] = "game.buildingBtns_v2021.MainCityBtn",
	--校场
	["427000"] = "game.buildingBtns_v2021.TrainFieldBtn",
	--行军帐篷
	["410000"] = "game.buildingBtns_v2021.TroopsBtn",
	--许愿池
	["428000"] = "game.buildingBtns_v2021.SacrificeBtn",
	--学院
	["403000"] = "game.buildingBtns_v2021.MagicHouseBtn",
	--伐木场
	["413000"] = "game.buildingBtns_v2021.WoodFactoryBtn",
	--铁矿场
	["414000"] = "game.buildingBtns_v2021.IronFactoryBtn",
	--秘银矿
	["412000"] = "game.buildingBtns_v2021.SilverFactoryBtn",
	--箭塔
	["418000"] = "game.buildingBtns_v2021.ArrowTowerBtn",
	--农田
	["415000"] = "game.buildingBtns_v2021.FarmlandBtn",

	--工坊
	["430000"] = "game.buildingBtns_v2021.WorkShopBtn",
	--祷告礼堂
	["440000"] = "game.buildingBtns_v2021.Glory6BlessBtn",
	--部队旗帜
	["9990001"] = "game.buildingBtns_v2021.BuildFlagBtn",
	--铁匠铺
	["429000"] = "game.buildingBtns_v2021.BlacksmithBtn",
    
    --市场 
	["401000"] = "game.buildingBtns_v2021.MarketTreasureMapBtn",
	--战争大厅
	["407000"] = "game.buildingBtns_v2021.BuildWarBtn",
	--战争堡垒
	["416000"] = "game.buildingBtns_v2021.BuildFortBtn",
	--瞭望塔
	["417000"] = "game.buildingBtns_v2021.BuildWatchBtn",
	--奇迹
	["422000"] = "game.buildingBtns_v2021.WonderBtn",
	--文明堡垒
	-- ["443000"] = "game.buildingBtns_v2021.ExtensionBtn",
	--科研工坊
	["437000"] = "game.buildingBtns_v2021.ScienceStoneBtn",
	--步兵营
	["423000"] = "game.buildingBtns_v2021.BuildInfantryBtn",
	--骑兵营
	["424000"] = "game.buildingBtns_v2021.BuildCavalryBtn",
	--弓兵营
	["425000"] = "game.buildingBtns_v2021.BuildArcherBtn",
	--车兵营
	["426000"] = "game.buildingBtns_v2021.BuildVehicleBtn",
	--上古龙塔
	["432000"] = "game.buildingBtns_v2021.DragonTowerBtn",
	--贤者之塔
	["436000"] = "game.buildingBtns_v2021.HighTechBtn",
	--戒律大厅
	["439000"] = "game.buildingBtns_v2021.BuildNewArmsBtn",
	--庇护所
	["441000"] = "game.buildingBtns_v2021.BuildNewArmsRecoverBtn",
	--银行
	["438000"] = "game.buildingBtns_v2021.BankBuildingBtn",
	--仓库
	["404000"] = "game.buildingBtns_v2021.CellarBuildingBtn",
	--火器营
	["444000"] = "game.buildingBtns_v2021.ArtilleryBtn",
	--天空之镜
	["445000"] = "game.buildingBtns_v2021.SkyLandBtn",
    -- 龙语神殿
    ["431000"] = "game.buildingBtns_v2021.KnightBtn",
    -- 监狱
    ["434000"] = "game.buildingBtns_v2021.PrisonBtn",
    -- 墓地
    ["435000"] = "game.buildingBtns_v2021.GraveyardBtn",
    -- 文明堡垒
    ["443000"] = "game.buildingBtns_v2021.FortressBtn",
    -- 神迹之塔不需要

	----------------[ 以下为特殊建筑 ]------------------ 
	--酒馆
	["9990005"] = "game.buildingBtns_v2021.TavernBtn",
	--旅行商人
	["9990008"] = "game.buildingBtns_v2021.MerchantBtn",
	--兄弟会
	["9990012"] = "game.buildingBtns_v2021.BrotherhoodBtn",	
	--喷泉/鼎
	["9990020"] = "game.buildingBtns_v2021.FlowerbedsBtn",
	--文明圣殿
	["9990027"] = "game.buildingBtns_v2021.PrestigeBtn",
	--码头
	["9990009"] = "game.buildingBtns_v2021.ShipsideBtn",
    -- 客服中心
    ["9990004"] = "game.buildingBtns_v2021.CustomerServiceBtn",
 }

--建筑升级中，btn1是否显示
local buildType2BtnShow = {
	["402000"] = true,
	["433000"] = true,
}

function BuildingBtnManager.getInstance()
    if BuildingBtnManagerInstance == nil then
		BuildingBtnManagerInstance = BuildingBtnManager.new()
	end
	return BuildingBtnManagerInstance
end

function BuildingBtnManager:ctor()
	
end

function BuildingBtnManager:fireCommonEvent(key, data)
	Dprint('BuildingBtnManager:fireCommonEvent', key)
	if key == "addBtn" then
		self:addBtn(data)
	elseif key == "clearBtn" then
		self:clearShowBtn()
	elseif key == "getBtnNum" then
		if self.showBtn then
			local btnNum = self.showBtn:getBtnNum()
			data:setObject(CCString:create(tostring(btnNum)), "btnNum")
		end
	end
end

function BuildingBtnManager:addBtn(param)
	if CCCommonUtilsForLua:isFunOpenByKey("lua_building_btn") == false then return end
	self:clearShowBtn()

	if param then
		local btnNode = param:objectForKey("btnNode")
		btnNode = tolua.cast(btnNode, "cc.Node")
		if btnNode then
			local buildType = param:valueForKey("buildType"):getCString()
			--工坊需要特殊处理下，本身是普通建筑但是不能升级和建造，只能放到SpeBuildingBtn处理
			if string.sub(buildType,1, 6) == "430000" then
				buildType = "430000"				
			end

			--如果新手村，通过配置表判断下当前建筑菜单是否能弹出
			if BeginnerStoryMgr:isInBeginnerStory() then 
				if not BeginnerStoryMgr:open_BuildingMenu(buildType) then 
					return
				end
			end

			local btnFile = buildType2btn[buildType]
			if btnFile then
				self.showBtn = Drequire(btnFile):create(param)
                self.showBtn:createAllBtns()
				btnNode:addChild(self.showBtn)
			end

			if self.showBtn then
				local btnNum = self.showBtn:getBtnNum()
				param:setObject(CCString:create(tostring(btnNum)), "btnNum")
				local btnList = {}
				if self.showBtn.getBtnList then
					btnList = self.showBtn:getBtnList()
				end
				if #btnList > 0 then
					param:setObject(CCString:create(tostring(#btnList)), "addBtnNum")
					for i, btn in ipairs(btnList) do
						param:setObject(btn, "addBtn"..i)
					end
				end
			end
		end
	end
end

function BuildingBtnManager:getGuideNodeByKey(key)
	if CCCommonUtilsForLua:isFunOpenByKey("lua_building_btn") == false then return end
	if self.showBtn and self.showBtn.getGuideNodeByKey then return self.showBtn:getGuideNodeByKey(key) end
end

function BuildingBtnManager:clearShowBtn()
	self.showBtn = nil
end

function BuildingBtnManager:getBtn1State(key)	
	return buildType2BtnShow[key]
end

return BuildingBtnManager