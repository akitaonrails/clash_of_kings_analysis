--[[
Description: 剑身部件
Author: HanXiaoQiang
Date: 2020-08-13 15:37:53
LastEditTime: 2020-08-13 15:51:40
LastEditors: HanXiaoQiang
--]]
local ConstData = Drequire('game.swordOfKnight.models.SwordOfKnightConstData')
local SwordOfKnightModel = class("SwordOfKnightModel")

function SwordOfKnightModel:ctor()
    local SwordOfKnightController = require('game.swordOfKnight.SwordOfKnightController')
    self.control = SwordOfKnightController.getInstance()
    self:initDataConfig()

    self.dataWearListInfoS = {}--石中剑列表信息
    self.dataServerConfig = {}--服务器配置
end

function SwordOfKnightModel:initDataConfig(  )
    self.dataPosLevelConfig = {} --本地位置等级配置
    self.dataPosLevelConfig2 = {}--石中剑战斗力信息 pos  level 二维数组
    local xmlData = CCCommonUtilsForLua:getGroupByKey('sword_heart_in_stone')
    for k,v in pairs(xmlData) do
        local key = v.pos..'_'..v.level
        self.dataPosLevelConfig[key] = v
        --二维数组的记录
        local pos = tonumber(v.pos)
        local level = tonumber(v.level)
        self.dataPosLevelConfig2[pos] = self.dataPosLevelConfig2[pos] or {}
        table.insert(self.dataPosLevelConfig2[pos], v)
    end

    self.dataEffectConfig = {} --作用号配置
    xmlData = CCCommonUtilsForLua:getGroupByKey('sword_heart_in_stone_effect')
    for k,v in pairs(xmlData) do
        local key = v.effect
        self.dataEffectConfig[key] = v
    end
end

function SwordOfKnightModel:getPowerInfo( tpe, pos )
    -- 根据tpe 1石中剑  pos 位置 返回当前位置的等级战斗力数组
    if tpe == 1 then
        return self.dataPosLevelConfig2[tonumber(pos)] or {}
    end
end

function SwordOfKnightModel:getPosLevelConfig(  )
    return self.dataPosLevelConfig
end

function SwordOfKnightModel:getPosLevelConfigByKey( key )
    --获取等级位置配置  key   pos_level
    return self.dataPosLevelConfig[key]
end

function SwordOfKnightModel:getEffectConfig(  )
    return self.dataEffectConfig
end

function SwordOfKnightModel:parseEffect( effect )
    -- 解析作用号 1100;10|1101;20
    local arr = string.split(effect, '|')
    local res = {}
    for i,v in ipairs(arr) do
        local arr2 = string.split(v, ';')
        if #arr2>=2 then
            local effectKey = arr2[1]
            res[effectKey] = {effect = effectKey, value = arr2[2], config = self.dataEffectConfig[effectKey] or {}}
        end
    end
    return res
end

function SwordOfKnightModel:getSortEffect( effect )
    -- 得到排序之后的作用号
    local res = self:parseEffect(effect)
    local arr = {}
    for k,v in pairs(res) do
        table.insert(arr, v)
    end
    table.sort(arr, function ( a,b )
        -- 按照id排序
        return tonumber(a.config.id or 0)<tonumber(b.config.id or 0)
    end)
    return arr
end

function SwordOfKnightModel:parseBaseCost( config, purifyCount )
    -- 解析消耗 base_cost="item1;num1|item2;num2" 净化次数
    -- step="num1;num2"
    local res = {}
    local base_cost = config.base_cost
    local step = config.step
    step = string.split(step, ';')
    local items = string.split(base_cost, '|')
    for i,v in ipairs(items) do
        local item = string.split(v, ';')
        table.insert(res, {itemId = item[1], num = tonumber(item[2])+tonumber(step[i])*purifyCount})
    end
    return res
end
-- <ItemSpec id="sword_heart_in_stone" k1="1;1;100|2;2;100" k2="2;2"/>
-- k1石中剑等级；激活条目；加成（百分比）
-- k2 入口骑士等级（大等级，小等级）
function SwordOfKnightModel:parseServerConfig( tbl )
    -- 处理服务器配置
    self.dataServerConfig = tbl or {
        k1="10;1;100|20;2;100",
        k2="2;2",
    }
    dump(tbl, 'dataServerConfig--')
end

function SwordOfKnightModel:getActiveInfoByLevel( level )
    -- 根据石中剑等级获取激活加成  10;1;100|20;2;100|...
    local strConfig = self.dataServerConfig.k1 or '1;1;100|2;2;100'
    if not self._activeInfos then
        self._activeInfos = {}
        local items = string.split(strConfig, '|')
        for i, v in ipairs(items) do
            local arr = string.split(v, ';')
            self._activeInfos[tonumber(arr[1])] = {level = tonumber(arr[1]), num = tonumber(arr[2]), value = tonumber(arr[3])}
        end
    end
    return self._activeInfos[tonumber(level)] or {level = level, num = 0, value = 0}
end

function SwordOfKnightModel:getOpenKnightLevel(  )
    -- 入口开放的骑士等级
    local strLevel = self.dataServerConfig.k2 or "2;2"
    local arr = string.split(strLevel, ';')
    return tonumber(arr[1]), tonumber(arr[2])
end

function SwordOfKnightModel:getValueByValueType( value, valuetype, sign)
    -- 根据值类型返回值的表现字符串
    local sign = tonumber(sign or -1) 
    local font = ''
    if sign == 1 then
        font = '+'
    elseif sign == 2 then
        font = '-'
    end

    local num = tonumber(value)
    valuetype = tonumber(valuetype)
    local extra = ''
    if valuetype == 1 then
        extra = '%'
    elseif valuetype == 2 then
        extra = '%'
        num = num/10
    end
    return table.concat({font, num, extra}, '')
end

function SwordOfKnightModel:mergeData( oldData, newData )
    -- 合并数据
    for k,v in pairs(newData) do
        oldData[k] = v
    end
end

function SwordOfKnightModel:isInitWearListS( ... )
    -- 是否初始化石中剑数据
    if next(self.dataWearListInfoS) == nil then
        return false
    end
    return true
end

function SwordOfKnightModel:parseWearListS( tbl )
    -- 处理石中剑列表信息
    self.dataWearListInfoS = tbl or {}
    for i,v in ipairs(self:getWearListS()) do
        local key = v.pos..'_'..v.level
        v.config = self:getPosLevelConfigByKey(key)
    end
end

function SwordOfKnightModel:getWearListS(  )
    -- 获取石中剑列表
    return self.dataWearListInfoS.infos or {}
end

function SwordOfKnightModel:getSKnightLevel(  )
    -- 石中剑等级
    local MAX_VALUE = math.pow(2, 31)-1
    local level = MAX_VALUE
    for i,v in ipairs(self:getWearListS()) do
        level = math.min(level, tonumber(v.level))
    end
    return level
end

function SwordOfKnightModel:checkActiveMax(  )
    -- 检查激活条目是否达到上限
    -- 石中剑等级
    local MAX_VALUE = math.pow(2, 31)-1
    local level = MAX_VALUE
    local activeNum = 0
    for i,v in ipairs(self:getWearListS()) do
        level = math.min(level, tonumber(v.level))
        if v.active == '1' then
            activeNum = activeNum+1
        end
    end
    local activeInfo = self:getActiveInfoByLevel(level)
    return activeNum>=activeInfo.num
end

function SwordOfKnightModel:getSKnightActiveInfo( )
    -- 获取石中剑激活信息
    local level = self:getSKnightLevel()
    return self:getActiveInfoByLevel(level)
end

function SwordOfKnightModel:getDefineSknightPros(  )
    -- 防守英雄的石中剑属性
    local res = {}
    local FUN_BUILD_WALL_ID = '419000001'
    local heroId = getHeroIdByBuildingKey(FUN_BUILD_WALL_ID)
    if heroId == '' then
        return res
    end
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    if not heroInfo then
        return res
    end
    local pos = heroInfo:getShisPos()
    if pos<0 then
        return res
    end
    return self:getPartSKnightPros(pos)
end

function SwordOfKnightModel:getAllSKnightPros(  )
    -- 获取石中剑属性
    local res = {}
    local sKnightLevel = self:getSKnightLevel()
    for i,v in ipairs(self:getWearListS()) do
        local key = v.pos..'_'..v.level
        local config = self:getPosLevelConfigByKey(key)
        if config then
            local effects = self:parseEffect(config.effect)
            for k2,v2 in pairs(effects) do
                local item = res[k2] or {}
                res[k2] = item
                item.config = v2.config --作用号配置
                item.value = item.value or 0
                item.value = item.value + tonumber(v2.value)
                --激活属性
                item.add = item.add or 0
                local activeInfo = self:getActiveInfoByLevel(sKnightLevel)
                if v.active == '1' and activeInfo then
                    local add = tonumber(v2.value)*activeInfo.value/100
                    item.add = item.add+add
                end
            end
        end
    end
    --排序
    local arr = {}
    for k,v in pairs(res) do
        table.insert(arr, v)
    end
    table.sort(arr, function ( v1, v2 )
        return tonumber(v1.config.id or 0)<tonumber(v2.config.id or 0)
    end)
    return arr, res
end

function SwordOfKnightModel:getPartSKnightPros( pos, level )
    -- 石中剑某一位置的属性
    local res = {}
    local sKnightLevel = self:getSKnightLevel()
    pos = tonumber(pos)
    local v = self:getWearListS()[pos]
    if not v then
        return res
    end
    local key = v.pos..'_'..(level or v.level)
    local config = self:getPosLevelConfigByKey(key)
    if config then
        local effects = self:parseEffect(config.effect)
        for k2,v2 in pairs(effects) do
            local item = res[k2] or {}
            res[k2] = item
            item.config = v2.config --作用号配置
            item.value = item.value or 0
            item.value = item.value + tonumber(v2.value)
            --激活属性
            item.add = item.add or 0
            local activeInfo = self:getActiveInfoByLevel(sKnightLevel)
            if v.active == '1' and activeInfo then
                local add = tonumber(v2.value)*activeInfo.value/100
                item.add = item.add+add
            end
        end
    end
    --排序
    local arr = {}
    for k,v in pairs(res) do
        table.insert(arr, v)
    end
    table.sort(arr, function ( v1, v2 )
        return tonumber(v1.config.id or 0)<tonumber(v2.config.id or 0)
    end)
    return arr, res
end

function SwordOfKnightModel:dealItemArray( itemArray )
    --itemArray 本地更新道具
    for i, v in ipairs(itemArray) do
        local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(v.itemId))
        if toolInfo then
            toolInfo:call("setCNT", tonumber(v.count))
        end
    end
    CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
end

function SwordOfKnightModel:dealLevelUpS( tbl )
    -- 石中剑升级
    local info = tbl or {}
    for i,v in ipairs(self:getWearListS()) do
        if info.pos == v.pos then
            self:mergeData(v, info)
            local key = v.pos..'_'..v.level
            v.config = self:getPosLevelConfigByKey(key)
            break
        end
    end
    
    self:dealItemArray(tbl.itemArray) --加资源
    -- 改变战斗力
    local swordPower = tbl.swordPower
    if swordPower then
        swordPower = tonumber(swordPower)
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        -- local armyPower = playerInfo:getProperty("swordPower")
        playerInfo:setProperty("swordPower", swordPower)
        CCSafeNotificationCenter:postNotification(MSG_COLLECT_SOLDIER_ADD_POWER)
    end
end

function SwordOfKnightModel:dealActiveS( tbl )
    -- 石中剑激活/取消激活
    for i,v in ipairs(self:getWearListS()) do
        if v.pos == tbl.pos then
            v.active = tbl.active
            break
        end
    end
end

return SwordOfKnightModel