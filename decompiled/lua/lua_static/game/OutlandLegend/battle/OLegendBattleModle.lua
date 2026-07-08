---- 异界传奇
local OLegendBattleModle = class("OLegendBattleModle")

function OLegendBattleModle:ctor()
end

function OLegendBattleModle:getOLBattleEnemyInfo(masterId) --怪物
    return self:getOBattleEnemyConfig()[masterId] or {}
end

function OLegendBattleModle:getOLBattleEnemyETArr_EffectType(effect_type)
    local enemyEffectEnemy = effect_type or ""

    local data = {}

    local tmp_array = string.split(enemyEffectEnemy, "|")

    if #tmp_array <= 0 then
        return data
    end

    for index = 1, #tmp_array do
        local tmp_arrayp = string.split(tmp_array[index], ";")
        table.insert(data, tmp_arrayp)
    end

    return data
end
function OLegendBattleModle:getOLBattleEnemyETArr(masterId) --怪物
    local enemyEffectEnemy = self:getOLBattleEnemyInfo(masterId).effect_type or ""

    local data = {}

    local tmp_array = string.split(enemyEffectEnemy, "|")

    if #tmp_array <= 0 then
        return data
    end

    for index = 1, #tmp_array do
        local tmp_arrayp = string.split(tmp_array[index], ";")
        table.insert(data, tmp_arrayp)
    end

    return data
end

function OLegendBattleModle:getOLBattleEnemyEffectByData(enemyData, type)
    local sType = tostring(type)
    local arr = self:getOLBattleEnemyETArr_EffectType(enemyData.effect_type)
    for index = 1, #arr do
        for _, v in pairs(arr[index]) do
            if v == sType then
                return index
            end
        end
    end

    return -1
end
function OLegendBattleModle:getOLBattleEnemyEffectType(masterId, type) --怪物
    local sType = tostring(type)
    local arr = self:getOLBattleEnemyETArr(masterId)
    for index = 1, #arr do
        for _, v in pairs(arr[index]) do
            if v == sType then
                return index
            end
        end
    end

    return -1
end
function OLegendBattleModle:getOBattleEnemyConfig() --怪物
    if self.oLegendBattle_enemys then
        return self.oLegendBattle_enemys
    end

    self.oLegendBattle_enemys = {}
    self.oLegendBattle_enemys = luaXmlController:getGroupByKey("luaxml_outland_monster") or {}
    -- for _, v in pairs(subCfg) do

    --     self.outland_settings[v.name] = v
    -- end

    return self.oLegendBattle_enemys
end

function OLegendBattleModle:getOutlandBuffEfect(masterEffectArr, effectData, monsterId)
    local effect_xml = luaXmlController:getGroupByKey("luaxml_outland_effect") or {}
    for k, v in pairs(masterEffectArr) do
        local effectId = v.effect
        local effectValue = v.value
        local targetEnemy = nil
        local xmlData = effect_xml[effectId]
        if xmlData then
            if xmlData.effect_type then
                effectData =
                    self:modifyAttribute(tonumber(xmlData.effect_type),effectValue,effectData,targetEnemy,monsterId)
            elseif xmlData.source_effect then
                targetEnemy = xmlData.para1
                effectData = self:modifyAttribute(tonumber(xmlData.source_effect),effectValue,effectData,targetEnemy,monsterId)
            end
        end
    end
    return effectData
end
-- power, powerBonus, luck, enemyPower, rate
-- 作用号各类型计算
function OLegendBattleModle:modifyAttribute(type, value, effectData, targetEnemy, monsterId)
    if type == 1 then -- 类型1: 增加自身力量
        effectData.power = effectData.power + value
    elseif type == 2 then -- 类型2: 减少自身力量
        effectData.power = effectData.power - value
    elseif type == 3 then -- 类型3: 增加敌人力量
        effectData.enemyPower = effectData.enemyPower + value
    elseif type == 4 then -- 类型4: 减少敌人力量
        effectData.enemyPower = effectData.enemyPower - value
    elseif type == 5 then -- 类型5: 增加自身幸运值
        effectData.luck = effectData.luck + value
    elseif type == 6 then -- 类型6: 减少自身幸运值
        effectData.luck = effectData.luck - value
    elseif type == 7 then -- 类型7: 增加指定敌人的力量
        if targetEnemy then
            local arr = string.split(targetEnemy, ";")
            for key, id in pairs(arr) do
                if id == monsterId then
                    effectData.enemyPower = effectData.enemyPower + value
                end
            end
        end
    elseif type == 8 then -- 类型8: 减少指定敌人的力量
        if targetEnemy then
            local arr = string.split(targetEnemy, ";")
            for key, id in pairs(arr) do
                if id == monsterId then
                    effectData.enemyPower = effectData.enemyPower - value
                end
            end
        end
    elseif type == 9 then -- 类型9: 增加指定敌人的权重
    elseif type == 10 then -- 类型10: 减少指定敌人的权重
    elseif type == 11 then -- 类型11: 增加进度
    elseif type == 12 then -- 类型12: 减少进度
    else
        -- 无效类型
    end
    return effectData
end

return OLegendBattleModle
