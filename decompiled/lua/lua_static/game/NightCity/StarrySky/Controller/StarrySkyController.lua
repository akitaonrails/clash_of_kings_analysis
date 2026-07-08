StarrySkyController = class("StarrySkyController")

StarrySkyController.faqID = "45343"

StarrySkyController.instance = nil

function StarrySkyController.getInstance()
    if not StarrySkyController.instance then
        StarrySkyController.instance = StarrySkyController.new()
    end
    return StarrySkyController.instance
end

function StarrySkyController:ctor()
    self.starFieldGroupModel = Drequire("game.NightCity.StarrySky.model.StarFieldGroupModel").new()
    self.starFieldModel = Drequire("game.NightCity.StarrySky.model.StarFieldModel").new()
    self.starBaseModel = Drequire("game.NightCity.StarrySky.model.StarBaseModel").new()
    self.starFieldEffectModel = Drequire("game.NightCity.StarrySky.model.StarFieldEffectModel").new()
    self.playerLevelModel = Drequire("game.NightCity.StarrySky.model.PlayerLevelModel").new()
    self.starLevelupModel = Drequire("game.NightCity.StarrySky.model.StarLevelUpModel").new()

    self.playerData = Drequire("game.NightCity.StarrySky.model.PlayerData").new()
end

function StarrySkyController:clearPlayerData()
    self.playerData = Drequire("game.NightCity.StarrySky.model.PlayerData").new()
end

function StarrySkyController:getStarFieldGroupModel()
    return self.starFieldGroupModel
end

function StarrySkyController:getStarFieldModel()
    return self.starFieldModel
end

function StarrySkyController:getStarBaseModel()
    return self.starBaseModel
end

function StarrySkyController:getStarFieldEffectModel()
    return self.starFieldEffectModel
end

function StarrySkyController:getPlayerLevelModel()
    return self.playerLevelModel
end

function StarrySkyController:getStarLevelUpModel()
    return self.starLevelupModel
end

function StarrySkyController:getPlayerData()
    return self.playerData
end

-- 此接口用于玩家购买体力后,客户端自动维护体力
function StarrySkyController:addGazingNum(num)
    self.playerData:addGazingNum(num)
end

-- 从服务器获取玩家数据
function StarrySkyController:reqPlayerData()
    utils.requestServer('starry_sky.data', nil, nil, function (data)
		--dump(data, "starry_sky.data")
        self.playerData:initWithRawData(data)
	end)
end

-- 星星属性升级
function StarrySkyController:reqStarProLevelUp(baseId, proType)
    utils.requestServer('starry_sky.star_pro_level_up', {{"baseId", CCString:create(baseId)}, {"proType", CCInteger:create(proType)}}, nil, function (data)
		--dump(data, "starry_sky.star_pro_level_up")
        self.playerData:updateStarBaseData(data, "star_pro_level_up")
	end)
end

-- 星星升级
function StarrySkyController:reqStarLevelUp(baseId)
    utils.requestServer('starry_sky.star_level_up', {{"baseId", CCString:create(baseId)}}, nil, function (data)
		--dump(data, "starry_sky.star_level_up")
        self.playerData:updateStarBaseData(data, "star_level_up")
	end)
end

-- 星星升级
function StarrySkyController:reqStarLevelUpOneKey(baseId)
    utils.requestServer('starry_sky.star_level_up_one_key', {{"baseId", CCString:create(baseId)}}, nil, function (data)
		--dump(data, "starry_sky.star_level_up_one_key")
        self.playerData:updateStarBaseData(data, "star_level_up_one_key")
	end)
end

-- 一键升级
function StarrySkyController:reqStarLevelUpInstant(idList)
    utils.requestServer('starry_sky.star_level_up_instant', {{"baseIdStr", CCString:create(idList)}}, nil, function (data)
        gNotifierCenter:trigger("starry_sky_star_instant", data)
	end)
end


-- 获取星空的所有属性
function StarrySkyController:reqAllStarFieldData()
    utils.requestServer('starry_sky.star_field_list', nil, nil, function (data)
		--dump(data, "starry_sky.star_field_list")
        data.power = tonumber(data.power)
        for k,v in pairs(data.effect) do
            data.effect[k] = tonumber(v)
        end
        gNotifierCenter:trigger("starry_sky_all_field_data_fetched", data)
	end)
end

-- 获取某个星域的属性
function StarrySkyController:reqStarFieldData(starFieldId)
    utils.requestServer('starry_sky.star_field_info', {{"fieldId", CCString:create(starFieldId)}}, nil, function (data)
		--dump(data, "starry_sky.star_field_info")
        data.power = tonumber(data.power)
        for k,v in pairs(data.effect) do
            data.effect[k] = tonumber(v)
        end
        local stars = {}
        for k,v in pairs(data.starArr) do
            stars[v.baseId] = v
        end
        data.starArr = stars
        gNotifierCenter:trigger("starry_sky_field_data_fetched", data)
	end)
end

-- 获取可以一键升级的所有星信息
function StarrySkyController:getCanInstantLevelUpInfo()
    local baseIdStr = ""
    local itemId = self:getLevelUpCostItemId()
    local count = 0
    local info = ToolController:call("getToolInfoForLua", itemId)
    if info then
        count = info:call("getCNT")
    end

    local itemInfo = {itemId = itemId, needCount = 0, leftCount = count, count = count} -- 道具剩余数量计算
    local playerData = StarrySkyController.getInstance():getPlayerData()
    local starData = playerData:getStarData()
    local function sortByLevel(a, b)
        if a.level == b.level then
            return tonumber(a.baseId) < tonumber(b.baseId)
        else
            return a.level < b.level
        end
    end
    table.sort(starData, sortByLevel) -- 等级小的在前面

    for i, data in ipairs(starData) do
        local starConfig = self.starBaseModel:getStarBaseConfig(data.baseId)
        if self:checkResourceEnough(data, itemInfo) and data.level < starConfig.maxlevel then
            baseIdStr = baseIdStr..data.baseId..","
        end
    end
    if string.sub(baseIdStr, -1) == "," then
        baseIdStr = string.sub(baseIdStr, 1, -2)
    end
    if string.find(baseIdStr, ",") == nil then
        return {} -- 少于两个
    end
    return {baseIdStr = baseIdStr, itemInfo = itemInfo}
end

function StarrySkyController:checkResourceEnough(data, itemInfo)
    local starBaseModel = StarrySkyController.getInstance():getStarBaseModel()
    local starConfig = starBaseModel:getStarBaseConfig(data.baseId)
    local upgradeGroup = {starConfig.upgrade_brightness, starConfig.upgrade_speed, starConfig.upgrade_distance}
    local starLevelUpModel = StarrySkyController.getInstance():getStarLevelUpModel()
    local needCountSum = 0
    for k,v in pairs(upgradeGroup) do
        local levelUpConfig = starLevelUpModel:getStarLevelConfig(data.level + 1, v)
        local remainingChargeTime = levelUpConfig.charge - data.proArr[k].exp
        local needCount = remainingChargeTime * levelUpConfig.item_count
        needCountSum = needCountSum + needCount
    end

    if needCountSum <= itemInfo.leftCount then
        itemInfo.leftCount = itemInfo.leftCount - needCountSum
        itemInfo.needCount = itemInfo.needCount + needCountSum
        return true
    end
    return false
end

function StarrySkyController:getStarDataAttList(data)
    local baseIdStr = data.baseIdStr
    local starDataList = self.playerData:getStarData()
    local starDataAttList = {}
    local effectList = {}

    local fieldAddLevelMap = {}
    local fieldIdMap = {}
    for _, fieldData in ipairs(data.fieldArr) do
        fieldIdMap[fieldData.fieldId] = tonumber(fieldData.fieldLevel)
    end

    local starFieldEffectModel = StarrySkyController.getInstance():getStarFieldEffectModel()
    local starFieldModel = StarrySkyController.getInstance():getStarFieldModel()
    local starLevelUpModel = StarrySkyController.getInstance():getStarLevelUpModel()

    for _, starData in ipairs(starDataList) do
        if string.find(baseIdStr, starData.baseId) then
            local starConfig = self.starBaseModel:getStarBaseConfig(starData.baseId)
            if not fieldAddLevelMap[starData.fieldId] then
                fieldAddLevelMap[starData.fieldId] = 0
            end 
            fieldAddLevelMap[starData.fieldId] = fieldAddLevelMap[starData.fieldId] + 1
        
            local brightness = 0
            local speed = 0
            local distance = 0

            if starData.level > 0 then
                brightness = starLevelUpModel:getTotalEffectValue(starData.level, starData.proArr[1].exp, starConfig.upgrade_brightness)
                speed = starLevelUpModel:getTotalEffectValue(starData.level, starData.proArr[2].exp, starConfig.upgrade_speed)
                distance = starLevelUpModel:getTotalEffectValue(starData.level, starData.proArr[3].exp, starConfig.upgrade_distance)
            end

            local upgradeBrightnessCfg1 = starLevelUpModel:getStarLevelConfig(starData.level + 1, starConfig.upgrade_brightness)
            local upgradeSpeedCfg1 = starLevelUpModel:getStarLevelConfig(starData.level + 1, starConfig.upgrade_speed)
            local upgradeDistanceCfg1 = starLevelUpModel:getStarLevelConfig(starData.level + 1, starConfig.upgrade_distance)
            local brightness1 = starLevelUpModel:getTotalEffectValue(starData.level + 1, starData.proArr[1].exp, starConfig.upgrade_brightness)
            local speed1 = starLevelUpModel:getTotalEffectValue(starData.level + 1, starData.proArr[2].exp, starConfig.upgrade_speed)
            local distance1 = starLevelUpModel:getTotalEffectValue(starData.level + 1, starData.proArr[3].exp, starConfig.upgrade_distance)

            if not effectList[upgradeBrightnessCfg1.effect] then effectList[upgradeBrightnessCfg1.effect] = 0 end
            if not effectList[upgradeSpeedCfg1.effect] then effectList[upgradeSpeedCfg1.effect] = 0 end
            if not effectList[upgradeDistanceCfg1.effect] then effectList[upgradeDistanceCfg1.effect] = 0 end

            effectList[upgradeBrightnessCfg1.effect] = effectList[upgradeBrightnessCfg1.effect] + brightness1 - brightness
            effectList[upgradeSpeedCfg1.effect] = effectList[upgradeSpeedCfg1.effect] + speed1 - speed
            effectList[upgradeDistanceCfg1.effect] = effectList[upgradeDistanceCfg1.effect] + distance1 - distance
        end
    end

    for fieldId, level in pairs(fieldIdMap) do
        local addLevel = fieldAddLevelMap[fieldId]
        if addLevel and addLevel > 0 then
            for i = 0, addLevel - 1 do
                local curLevel = level - i
                local starFieldConfig = starFieldModel:getStarFieldById(fieldId)
                local effectConfig = starFieldEffectModel:getStarEffectForLevel(starFieldConfig.effect_group, curLevel)
                if effectConfig.effect_value then
                    if not effectList[effectConfig.effect] then effectList[effectConfig.effect] = 0 end
                    effectList[effectConfig.effect] = effectList[effectConfig.effect] + effectConfig.effect_value
                end
            end
        end 
    end


    for effect, value in pairs(effectList) do
        local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(effect))
        local valueStr = DataController.LuaEffectController:getEffectFormatStr(effect, value)
        starDataAttList[desc] = valueStr
    end
    return starDataAttList
end

function StarrySkyController:getLevelUpCostItemId()
    return 36013768 -- 先写死了 策划@杨欢
end 

function StarrySkyController:checkIsInstantLevelUpOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("starry_sky_instant")
end

return StarrySkyController