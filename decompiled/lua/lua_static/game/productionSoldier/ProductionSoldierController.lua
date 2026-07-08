ProductionSoldierController = class("ProductionSoldierController")

local ARM_11_ADD_FOOT_SOLDIER_WOOD_COST_REDUCE = 6132--招募钩镰枪兵消耗木材减少
local ARM_11_ADD_FOOT_SOLDIER_FOOD_COST_REDUCE = 6133--招募钩镰枪兵消耗食物减少
local ARM_11_ADD_FOOT_SOLDIER_IRON_COST_REDUCE = 6134--招募钩镰枪兵消耗铁矿减少
local ARM_11_ADD_FOOT_SOLDIER_STONE_COST_REDUCE = 6135--招募钩镰枪兵消耗秘银减少
local ARM_11_ADD_CAVALRY_SOLDIER_WOOD_COST_REDUCE = 6136--招募杀戮骑兵消耗木材减少
local ARM_11_ADD_CAVALRY_SOLDIER_FOOD_COST_REDUCE = 6137--招募杀戮骑兵消耗食物减少
local ARM_11_ADD_CAVALRY_SOLDIER_IRON_COST_REDUCE = 6138--招募杀戮骑兵消耗铁矿减少
local ARM_11_ADD_CAVALRY_SOLDIER_STONE_COST_REDUCE = 6139--招募杀戮骑兵消耗秘银减少
local ARM_11_ADD_ARCHER_SOLDIER_WOOD_COST_REDUCE = 6140--招募狂暴连弩消耗木材减少
local ARM_11_ADD_ARCHER_SOLDIER_FOOD_COST_REDUCE = 6141--招募狂暴连弩消耗食物减少
local ARM_11_ADD_ARCHER_SOLDIER_IRON_COST_REDUCE = 6142--招募狂暴连弩消耗铁矿减少
local ARM_11_ADD_ARCHER_SOLDIER_STONE_COST_REDUCE = 6143--招募狂暴连弩消耗秘银减少
local ARM_11_ADD_CHARIOTS_SOLDIER_WOOD_COST_REDUCE = 6144--招募无畏重炮消耗木材减少
local ARM_11_ADD_CHARIOTS_SOLDIER_FOOD_COST_REDUCE = 6145--招募无畏重炮消耗食物减少
local ARM_11_ADD_CHARIOTS_SOLDIER_IRON_COST_REDUCE = 6146--招募无畏重炮消耗铁矿减少
local ARM_11_ADD_CHARIOTS_SOLDIER_STONE_COST_REDUCE = 6147--招募无畏重炮消耗秘银减少

local _instance = nil

function ProductionSoldierController.getInstance()
    if _instance == nil then
        _instance = ProductionSoldierController.new();
    end
    return _instance;
end

function ProductionSoldierController:openProductionSoldierView(type)

	if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
		local view = Drequire("game.productionSoldier.ProductionSoldierView_v2025"):create(type)
		PopupViewController:call("addPopupInView", view)
	else 
		local view = Drequire("game.productionSoldier.ProductionSoldierView"):create(type)
		PopupViewController:call("addPopupInView", view)
	end 

	-- local view = Drequire("game.productionSoldier.ProductionSoldierView"):create(type)
	-- PopupViewController:call("addPopupView", view)
end

function ProductionSoldierController:setHospitleNeedResMap(NeedRestable)
	self.hospitleNeedResMap = {}
	self.hospitleNeedResMap = NeedRestable
end

function ProductionSoldierController:getHospitleNeedResMap()
	return self.hospitleNeedResMap
end

function ProductionSoldierController:clearHospitleNeedResMap()
	self.hospitleNeedResMap = {}
end
function ProductionSoldierController:getTrainMax(m_buildingKey, m_armyId)

	local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
	--MyPrint("getTrainMax", buildInfo:getProperty("para2"), Glory6Manager.getTrainNumEffectByArmyId(armyId))
	--return buildInfo:getProperty("para2") + Glory6Manager.getTrainNumEffectByArmyId(armyId)
	return 100
end
--获得陷阱作用号
function ProductionSoldierController:getTrapProductionNumber(trapLevel)
	local table = {5415,5414,5413,5412,5411,5410}
   local level = tonumber(trapLevel)
 
   if level > 0 and level <= #table then
   	return table[level]
   end
    dunmp("error----获取作用号  错误---")
    return -1
end

function ProductionSoldierController:getTrainResEffectForARM_11(armyId)
	local effectIds = {}
	local pro = {1, 1, 1, 1}
	armyId = atoi(armyId)
	if armyId == 107011 then --钩镰枪兵
		effectIds = {
			ARM_11_ADD_FOOT_SOLDIER_WOOD_COST_REDUCE,
			ARM_11_ADD_FOOT_SOLDIER_FOOD_COST_REDUCE,
			ARM_11_ADD_FOOT_SOLDIER_STONE_COST_REDUCE,
			ARM_11_ADD_FOOT_SOLDIER_IRON_COST_REDUCE,
		}
	elseif armyId == 107410 then --杀戮骑兵
		effectIds = {
			ARM_11_ADD_CAVALRY_SOLDIER_WOOD_COST_REDUCE,
			ARM_11_ADD_CAVALRY_SOLDIER_FOOD_COST_REDUCE,
			ARM_11_ADD_CAVALRY_SOLDIER_STONE_COST_REDUCE,
			ARM_11_ADD_CAVALRY_SOLDIER_IRON_COST_REDUCE,
		}
	elseif armyId == 107211 then --狂暴连弩
		effectIds = {
			ARM_11_ADD_ARCHER_SOLDIER_WOOD_COST_REDUCE,
			ARM_11_ADD_ARCHER_SOLDIER_FOOD_COST_REDUCE,
			ARM_11_ADD_ARCHER_SOLDIER_STONE_COST_REDUCE,
			ARM_11_ADD_ARCHER_SOLDIER_IRON_COST_REDUCE,
		}
	elseif armyId == 107311 then --无畏重炮
		effectIds = {
			ARM_11_ADD_CHARIOTS_SOLDIER_WOOD_COST_REDUCE,
			ARM_11_ADD_CHARIOTS_SOLDIER_FOOD_COST_REDUCE,
			ARM_11_ADD_CHARIOTS_SOLDIER_STONE_COST_REDUCE,
			ARM_11_ADD_CHARIOTS_SOLDIER_IRON_COST_REDUCE,
		}
	end
	for k, v in ipairs(effectIds) do
		pro[k] = 1/(1 + CCCommonUtilsForLua:call("getEffectValueByNum", v, true, nil) / 100)
	end
	return pro
end

return ProductionSoldierController