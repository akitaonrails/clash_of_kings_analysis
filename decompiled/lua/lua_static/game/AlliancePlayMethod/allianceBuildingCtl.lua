--联盟玩法控制类 主要用于联盟玩法建筑相关的 地图显示，建筑数据处理等
local allianceBuildingCtl = class('allianceBuildingCtl')
local instance

local R = tostring
local resTypeNameMap1 = {
    [R(AllianceResourceType.SAND_STONE)]  = {resName = "164038"},
    [R(AllianceResourceType.DIAMOND_STONE)]  = {resName = "164039"},
    [R(AllianceResourceType.MARBLE)]  = {resName = "164040"},
    [R(AllianceResourceType.GRANITE)]  = {resName = "164041"},
    [R(AllianceResourceType.LIMESTONE)]  = {resName = "164042"},
	
    [R(AllianceResourceType.RANGER_SETTLEMENT)]  = {resName = "672223"},
    [R(AllianceResourceType.FORGE_SETTLEMENT)]  = {resName = "672224"},
    [R(AllianceResourceType.TAMER_SETTLEMENT)]  = {resName = "672225"},
    [R(AllianceResourceType.SAVANT_SETTLEMENT)]  = {resName = "672226"},
    [R(AllianceResourceType.DISCIPLE_SETTLEMENT)]  = {resName = "672227"},
    [R(AllianceResourceType.EVANGEL_SETTLEMENT)]  = {resName = "672228"},
    [R(AllianceResourceType.ALCHEMY_SETTLEMENT)]  = {resName = "672229"},
}

function allianceBuildingCtl.getInstance()
    if not instance then 
        instance = allianceBuildingCtl.new() 
    end
    return instance
end

function allianceBuildingCtl:ctor() -- 这里需要读取表
 
end

function allianceBuildingCtl:createResBuilding(cityInfo,cityIndex) -- 这里需要根据不同的建筑类型做相应加载，暂时用base 以后可以做基类
	return Drequire("game.AlliancePlayMethod.tiledBuilding.territoryWorldResBuild"):create(cityInfo,cityIndex) 
end

function allianceBuildingCtl:createVillage(cityInfo,cityIndex) -- 这里需要根据不同的建筑类型做相应加载，暂时用base 以后可以做基类
	return Drequire("game.AlliancePlayMethod.tiledBuilding.allianceVillageBuild"):create(cityInfo,cityIndex) 
end

function allianceBuildingCtl:createStrone(cityInfo,cityIndex) -- 这里需要根据不同的建筑类型做相应加载，暂时用base 以后可以做基类
	return Drequire("game.AlliancePlayMethod.tiledBuilding.allianceStoneBuild"):create(cityInfo,cityIndex) 
end


function allianceBuildingCtl:createNeverlaRanch(cityInfo,cityIndex) -- 梦幻庄园
	return Drequire("game.AlliancePlayMethod.tiledBuilding.allianceNeverlaRanchBuild"):create(cityInfo,cityIndex) 
end
 
function allianceBuildingCtl:createNewAllianceBossBuild(cityInfo,cityIndex) --新联盟boss
	return Drequire("game.allianceBossNew.NewAllianceBossBuild"):create(cityInfo,cityIndex) 
end

function allianceBuildingCtl:getBuildingConfig(cityId)
	local config = {}
	config.skinName = "guide_shuijingkuangshi"
	config.offsetX = 0
	config.offsetY = 0
	config.scaleX = 1
	config.name = ""

	return config
end 

function allianceBuildingCtl:getMap()

	if not self.allianceIconMap  then
		--村庄
		self.allianceIconMap = {} 
		local capacityIcon= CCCommonUtilsForLua:getPropByIdGroup("data_config", "build_capacity_icon_view","k1")
		local tbl = string.split(capacityIcon, ";")
		local capacityVillage
		local temp
        if #tbl > 0 then
            for i, num in pairs(tbl) do
				if i==1 then
					temp = num
				end
                if i==2 then
                    capacityVillage = string.split(num, "|")
                end
            end
        end
		self.allianceIconMap[temp] = {capacityVillage[1],capacityVillage[2],capacityVillage[3]}

		-- 石料厂
		local capacityIcon= CCCommonUtilsForLua:getPropByIdGroup("data_config", "build_capacity_icon_view","k2")
		local tbl = string.split(capacityIcon, ";")
		self.allianceIconMap[tbl[1]]={tbl[2]}

		-- 梦幻庄园
		local capacityIcon= CCCommonUtilsForLua:getPropByIdGroup("data_config", "build_capacity_icon_view","k3")
		local tbl = string.split(capacityIcon, ";")
		self.allianceIconMap[tbl[1]]={tbl[2]}
	end
	return self.allianceIconMap
end

function allianceBuildingCtl:getCapacity(type)
	--local type =1
	local map = self:getMap()
	return map[type]
end

function allianceBuildingCtl:getResNameByType(resType, cityInfo)
    if resType == nil then
        local m_allianceResInfo = cityInfo:getProperty("m_allianceResourceTileInfo")  
        resType = m_allianceResInfo:getProperty("type")
    end
    resType = tostring(resType)
    local resName = ""
    if resTypeNameMap1[resType] then
        resName = getLang(resTypeNameMap1[resType].resName)
    end
    return resName
end

return allianceBuildingCtl