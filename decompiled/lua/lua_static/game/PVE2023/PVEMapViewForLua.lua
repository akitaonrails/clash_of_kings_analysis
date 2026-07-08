

local R = tostring

local LuaTileTable = 
{
	[R(WorldCityType.PVE2023_MONSTER)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersMonster"},
		AddUnderNodeFunc = function ( cityIndex )
			
			return addPVEUndersMonster(cityIndex)
		end,
		TileCreateFunc = function (cityIndex)
			local view =  Drequire("game.PVE2023.PVEMapPoint.PVEMonsterPopView"):create({index=cityIndex})
				-- if view then
				-- 	PopupViewController:addPopupView(view)
				-- end
			return view
		end,

	},
    [R(WorldCityType.PVE2023_PLAYER)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersPlayer"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapPlayerTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc = function ( cityIndex )
			
			return addPVEUndersPlayer(cityIndex)
		end
	},
	[R(WorldCityType.PVE2023_BRIDGE)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapBridgeTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc=function(cityIndex)
			return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_BRIDGE)
		end
	},
	[R(WorldCityType.PVE2023_BRIDGE_2)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapBridgeTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc=function(cityIndex)
			return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_BRIDGE_2)
		end
	},

	[R(WorldCityType.PVE2023_BRIDGE_3)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapBridgeTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc=function(cityIndex)
			return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_BRIDGE_3)
		end
	},
	
	[R(WorldCityType.PVE2023_BRIDGE_4)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapBridgeTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc=function(cityIndex)
			return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_BRIDGE_4)
		end
	},
	
	[R(WorldCityType.PVE2023_HOSPITAL)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapHospitalTileBtns"):create(cityIndex)
			return tile
		end,
        AddUnderNodeFunc=function(cityIndex)
            return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_HOSPITAL)
        end
	},
	[R(WorldCityType.PVE_RECRUIT)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapBridgeTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc=function(cityIndex)
			return addPVEUndersBridge(cityIndex,WorldCityType.PVE_RECRUIT)
		end
	},
	[R(WorldCityType.PVE2023_MONSTER_BASE_1)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapBridgeTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc=function(cityIndex)
			return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_MONSTER_BASE_1)
		end
	},
	[R(WorldCityType.PVE2023_MONSTER_BASE_2)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapBridgeTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc=function(cityIndex)
			return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_MONSTER_BASE_2)
		end
	},
	[R(WorldCityType.PVE2023_MONSTER_BASE_3)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapBridgeTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc=function(cityIndex)
			return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_MONSTER_BASE_3)
		end
	},
	[R(WorldCityType.PVE2023_MONSTER_BASE_4)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapBridgeTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc=function(cityIndex)
			return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_MONSTER_BASE_4)
		end
	},
	[R(WorldCityType.PVE2023_GOD_TREE)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapGodTreeTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc=function(cityIndex)
			return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_GOD_TREE)
		end
	},
	[R(WorldCityType.PVE2023_CONSTRUCTION_BASE)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEUndersBridge"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMapBridgeTileBtns"):create(cityIndex)
			return tile
		end,
		AddUnderNodeFunc=function(cityIndex)
			return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_CONSTRUCTION_BASE)
		end
	},

	[R(WorldCityType.PVE2023_MEDITATION_1)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEMeditation"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMeditationBtns"):create(cityIndex)
			return tile
		end,
        AddUnderNodeFunc=function(cityIndex)
            return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_MEDITATION_1)
        end
	},

	[R(WorldCityType.PVE2023_MEDITATION_2)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEMeditation"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMeditationBtns"):create(cityIndex)
			return tile
		end,
        AddUnderNodeFunc=function(cityIndex)
            return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_MEDITATION_2)
        end
	},

	[R(WorldCityType.PVE2023_MEDITATION_3)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEMeditation"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMeditationBtns"):create(cityIndex)
			return tile
		end,
        AddUnderNodeFunc=function(cityIndex)
            return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_MEDITATION_3)
        end
	},

	[R(WorldCityType.PVE2023_MEDITATION_4)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEMeditation"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMeditationBtns"):create(cityIndex)
			return tile
		end,
        AddUnderNodeFunc=function(cityIndex)
            return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_MEDITATION_4)
        end
	},

	[R(WorldCityType.PVE2023_MEDITATION_5)] = {
		UnderNodeAddFiles = {"game.PVE2023.PVEMapPoint.PVEMeditation"},
		TileCreateFunc = function (cityIndex)
			local tile =  Drequire("game.PVE2023.PVEMapPoint.PVEMeditationBtns"):create(cityIndex)
			return tile
		end,
        AddUnderNodeFunc=function(cityIndex)
            return addPVEUndersBridge(cityIndex,WorldCityType.PVE2023_MEDITATION_5)
        end
	},
}

function createLuaPVETile(vm)
	local cityIndex = vm.cityIndex
	local instance =  PVEMapController:call("getInstance")
	local cityInfo = instance:call("getCityInfoByIndex", cityIndex)
	--阻挡点
	if vm.type == "1" then
		--阻挡点提示
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630025"))
		return
	end
	if instance:call("checkIndexLocked", cityIndex) then
		--锁住的点
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630807"))
		return
	end
	local cityType = cityInfo and cityInfo:getProperty("cityType") or 0
	if  cityType <= 0 then
		--空地
		local tilePop =  Drequire("game.PVE2023.PVEMapBlankTileBtns"):create(cityIndex,vm)
		if tilePop then
			--弹出tile
			tilePop:onShow()
		end
        return tilePop
	end
	local cityInfo = instance:call("getCityInfoByIndex", cityIndex)
	local luaMap = cityInfo:call("getLuaMap")

	if luaMap.moduleType 
	and cityType >= WorldCityType.PVE_NEW_40 
	and cityType <= WorldCityType.PVE_NEW_109_RANGE then
		local tilePop = Drequire("game.PVE2023.PVEBuild.View.PVEMapBuildCommonTileBtns"):create(cityIndex)
		if tilePop then
			tilePop:onShow()
		end
		
		return tilePop
	end

	--如果是建筑 建筑状态
	if luaMap.buildState then
		local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
		if luaMap.buildState == PVEMapConst.BUILD_STATE.MONSTER and cityType ~= WorldCityType.PVE2023_GOD_TREE then
			local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
			if PVEMapCtl:monsterHasRank(luaMap.monsterId) then
				local tilePop = Drequire("game.PVE2023.PVEMapPoint.PVEMapBossTileBtns"):create(cityIndex)
				if tilePop then
					tilePop:onShow()
				end
				
				return tilePop
			else
				--攻打怪物建筑
				local view = Drequire("game.PVE2023.PVEMapPoint.PVEMonsterPopView"):create({index=cityIndex})
				if view then
					PopupViewController:addPopupView(view)
				end
				return
			end
		end
	end
	
   
	dump(cityType,"createLuaPVETilecityType-------------")
	---非通用的逻辑不要加在这里,在LuaTileTable中添加
	local tf = LuaTileTable[R(cityType)]
    if tf then
		if nil ~= tf.TileCreateFunc then
			local tilePop = tf.TileCreateFunc(cityIndex)
			if tilePop and tilePop.onShow then
				--弹出tile
				tilePop:onShow()
			end
			return tilePop
		end
	end
end

function addLuaPVEUnderNode(cityIndex)
	
	local instance =  PVEMapController:call("getInstance")
	local cityInfo = instance:call("getCityInfoByIndex", cityIndex)
	if cityInfo == nil then
		return nil
	end
    local cityType = cityInfo:getProperty("cityType")
	dump(cityType,"addLuaPVEUnderNode-------------")

	if cityType >= WorldCityType.PVE_NEW_40 
	and cityType <= WorldCityType.PVE_NEW_109_RANGE then
		myRequire("game.PVE2023.PVEBuild.View.PVEMapBuildCommonUnder")
		return addPVEBuildCommonUnder(cityIndex, cityType)
	end
	

	local tf = LuaTileTable[R(cityType)]
	if tf then
		if nil ~= tf.UnderNodeAddFiles then
			for kk, vv in pairs(tf.UnderNodeAddFiles) do
				myRequire(vv)
			end
		end
		if nil ~= tf.AddUnderNodeFunc then
			local arr =  tf.AddUnderNodeFunc(cityIndex)
			local flyData = dictToLuaTable(cityInfo:call("getFlyDict"))
			if not table.isNilOrEmpty(flyData) then
				local parent = instance:call("getMapLayerPlayerPoint")
				local pos = instance:call("getViewPtByIndex",cityIndex)   
				for i,v in ipairs(flyData.flyData) do
					local node = Drequire("game.PVE2023.PVEMapPoint.PVEMarchNode"):create(v)
					parent:addChild(node)
					node:setPosition(ccp(pos.x,pos.y +40))
					arr:addObject(node)
					node:addFlyAni(-40)
					
				end
			end
			return arr
		end
	end
end

function addLuaPVEMarchNode(marchPicData)
	local node = Drequire("game.PVE2023.PVEMapPoint.PVEMarchNode"):create(marchPicData)
    return node
end
