--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                         设施升级操作                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local FacilityUpgrade = class("FacilityUpgrade")

--[[********************************************************************************************
* setMaxLevel -- 设置 设施的 最大等级                                                            *
*                                                                                             *
*=============================================================================================]]
function FacilityUpgrade:setMaxLevel(level)
    self.curMaxLevel = tonumber(level)
end

--[[********************************************************************************************
 * isMaxLevel -- 判断传入的等级是否是最高等级                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       level : 要判断的等级                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function FacilityUpgrade:isMaxLevel(level)
    return tonumber(level) >= tonumber(self.curMaxLevel)
end

--[[********************************************************************************************
 * getFacilityLevelListConfigById -- 获取制定设施的升级配置列表                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       facilityId : 设施ID                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function FacilityUpgrade:getFacilityLevelListConfigById(facilityId)
    if self.facilityIdToLevelList == nil then 
        self.facilityIdToLevelList = {}
    end

    if self.facilityIdToLevelList[facilityId] ~= nil then 
        return self.facilityIdToLevelList[facilityId]
    end

    local config = ArkhamFactoryController:findFacilityConfigById(facilityId)

    local list = ArkhamFactoryController:findFacilityLevelConfigByGroup(config.upgrade_group)

    self.facilityIdToLevelList[facilityId] = list
    return list
end

--[[********************************************************************************************
 * getLevelConfig -- 获取 指定设施 的 指定等级的 配置                                               *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       facilityId : 设施ID                                                                    *
 *       level : 要查询的等级                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function FacilityUpgrade:getLevelConfig(facilityId, level)
    local levelConfig = self:getFacilityLevelListConfigById(facilityId)
    for _, v in pairs(levelConfig) do
        if tonumber(v.level) == tonumber(level) then 
            return v
        end
    end
    return nil
end

return FacilityUpgrade