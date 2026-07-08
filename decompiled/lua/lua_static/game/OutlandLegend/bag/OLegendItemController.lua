---- 异界传奇
local OLegendItemController = class("OLegendItemController")
local _OLegendItemInstance = nil

local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

--1.体力 2.情报 3.材料 4.消耗品 5.主武器 6.防具 7.副武器
OLegendItemController.BagType = {
    PhysicalStrength = 1,   --体力
    Intelligence = 2,       --情报
    Material = 3,           --材料
    Consumables = 4,        --消耗品
    Weapon = 5,             --主武器
    Armor = 6,              --防具
    SecondaryWeapon = 7,    --副武器
 }

 
 
function OLegendItemController.getInstance()
    if not _OLegendItemInstance then
        _OLegendItemInstance = OLegendItemController.new()
        _OLegendItemInstance:init()
    end

    return _OLegendItemInstance
end

function OLegendItemController:ctor()
 
    --监听消息 
end
function OLegendItemController:init()
    -- model
    self.mItemModule = require('game.OutlandLegend.bag.OLegendItemModle'):create()
    self.mItemCmd = require('game.OutlandLegend.bag.OLegendItemCmd'):create()

end

function OLegendItemController:getItemModle()
    return self.mItemModule
end  

function OLegendItemController:getItemCmd()
    return self.mItemCmd
end  

function OLegendItemController:resetTool(data)

end

function OLegendItemController:getItemTypeName(type)
    local tbl = {"52902759","52902753","52902754","52902755","52902690","52902691","52902692"}
    return tbl[atoi(type)] or ""
end 

-- 获取装备特性
function OLegendItemController:getEffectList(target, effectData)
    local effectConfig = self.mItemModule:getItemConfig(target)
    if table.isNilOrEmpty(effectConfig) then
        return {}
    end
    local tbl = {}
    local index = 1
    local powerType = effectData and effectData.power_type or effectConfig.power_type
	if powerType then 
        -- local main_weapon = self.mItemModule:getItemById(effectConfig.id)
        local weaponTypeData = OL_Controller:getOutlandLegendModle():getOutlandLegendTypeConfig()
		local weaponData = weaponTypeData[powerType]--main_weapon.config.power_type
        if weaponData then
            local effectType = {type = 0,name = "52902749",value = getLang(weaponData.name),icon = weaponData.icon, effectType = "weapon" }
            tbl[index] = effectType
            index = index + 1
        end
	end
    local power = effectData and effectData.power or effectConfig.power
	if power then
		tbl[index] = {type = 1,name = "52902746",value = power,icon ="ui_oLegend_zhanli",effectType = "power"}
        index = index + 1
	end
    local powerBonus = effectData and effectData.powerBonus or effectConfig.power_bonus
	if powerBonus then
		tbl[index] = {type = 1,name = "52902747",value = powerBonus,icon = "ui_oLegend_zanlizhengxiao",is_percent=true,effectType = "power_bonus"}
		index = index + 1
	end
    local luck = effectData and effectData.luck or effectConfig.luck
	if luck then
		tbl[index] = {type = 1,name = "52902748",value = luck,icon = "ui_oLegend_xingyun",effectType = "luck"}
	end
    return tbl
end

function OLegendItemController:checkItemCanUse(cfg)
    if not cfg then return false end

    local itemType = tonumber(cfg.type)
	if itemType == OLegendItemController.BagType.PhysicalStrength then
		-- local energyData = OL_Controller:getOutlandLegendModle():getSetings_energy()
        -- local use = OL_BattleController.mEnergy < energyData.max
		return true
    elseif itemType == OLegendItemController.BagType.Weapon or itemType == OLegendItemController.BagType.Armor or itemType == OLegendItemController.BagType.SecondaryWeapon then
        local equipedId = OL_BattleController:getEquipedItemId(itemType)
        return equipedId ~= cfg.id
	end

    return true
end

return OLegendItemController
