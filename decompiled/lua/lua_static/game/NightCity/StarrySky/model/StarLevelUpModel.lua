local StarLevelUpModel = class("StarLevelUpModel")

function StarLevelUpModel:ctor()
    self.levels = {}
    local xmlData = luaXmlController:getGroupByKey("luaxml_star_levelup")
    for k,v in pairs(xmlData) do
        local nt = deepcopy(v)
        nt.level = tonumber(nt.level)
        nt.upgrade_group = tonumber(nt.upgrade_group)
        nt.charge = tonumber(nt.charge)
        nt.effect_value = tonumber(nt.effect_value)
        local itemInfo = string.split(nt.item, ";")
        nt.item = tonumber(itemInfo[1])
        nt.item_count = tonumber(itemInfo[2])
        if not self.levels[nt.level] then
            self.levels[nt.level] = {}
        end
        self.levels[nt.level][nt.upgrade_group] = nt
    end
end

function StarLevelUpModel:getStarLevelConfig(level, upgrade_group)
    if not self.levels[level] then
        print("dgeger")
    end
    return self.levels[level][upgrade_group]
end

function StarLevelUpModel:getTotalEffectValue(level, curr_charge_time, upgrade_group)
    local totalValue = 0
    for i=1,level-1 do
        local levelConfig = self.levels[i][upgrade_group]
        totalValue = totalValue + levelConfig.charge * levelConfig.effect_value
    end
    local levelConfig = self.levels[level][upgrade_group]
    totalValue = totalValue + curr_charge_time * levelConfig.effect_value
    return totalValue
end

return StarLevelUpModel