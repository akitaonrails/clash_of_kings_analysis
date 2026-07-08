local ExtensionInfo = class("ExtensionInfo")

function ExtensionInfo:ctor(params)
    self.itemId = params.itemId --唯一Id
    self.buildKey = params.buildKey
    self.type = params.type
    self.data = {}
    self.data.completeTime = 0
    self.data.startTime = 0 --建造开始时间
    self.isMaxLv = false
    self.isRenovation = false
    self.renovationInfo = {}
    self:initXMLInfo()
end

--解析xml表配置xcj_building_expansion
function ExtensionInfo:initXMLInfo()
    local tbl = CCCommonUtilsForLua:getPropDictByIdGroup("xcj_building_expansion", self.itemId)
    if next(tbl) then
        self.data = tbl
    end
end

--设置来自服务器数据
function ExtensionInfo:setServerData(data)
    -- dump(data,"hxq data is ")
    local function setCostInfo(key)
        if key and key ~= "" then
            local value = CCCommonUtilsForLua:call("getPropByIdGroup", "xcj_building_expansion", data.next_id, key)
            self.data[key] = value
        end
    end        
    --改造是否已达最大等级
    if not data.next_id then
        self.isMaxLv = true
    else
        --升级需要的消耗配在了下一等级id中
        setCostInfo("food")
        setCostInfo("wood")
        setCostInfo("requireLevel")
        setCostInfo("iron")
        setCostInfo("stone")
        setCostInfo("goods")
        setCostInfo("needTime")
    end
    --添加后台数据
    for k,v in pairs(data) do
        if k ~= "reconstruction" then
            self.data[k] = v
        else
            self:parseRenovation(v)
        end
    end
end

function ExtensionInfo:parseRenovation(info)
    if not info then
        return
    end
    self.isRenovation = true
    if not next(self.renovationInfo) then
        local tbl = CCCommonUtilsForLua:getPropDictByIdGroup("xcj_building_renovation", info.id)
        self.renovationInfo = tbl     
    end
    for k,v in pairs(info) do
        self.renovationInfo[k] = v
    end
end
--是否已达最大等级
function ExtensionInfo:isMaxLevel()
    return self.isMaxLv
end

--是否已达改造阶段
function ExtensionInfo:isRenovationState()
    return self.isRenovation
end

--是否已达隐藏属性需要的改造阶段 tag:1/激活  2/显示
function ExtensionInfo:checkExtraStageOK(tag)
    if (not tag) or (not self.isRenovation) then
        return false
    end
    local currentStage = tonumber(self:getRenovationProp("stage"))
    local buildId = self:getProperty("buildingId")
    local extraTbl = CCCommonUtilsForLua:getGroupByKey("xcj_building_extra_effect")
    for k,v in pairs(extraTbl) do
        if v.buildingId == buildId then            
            if tag == 1 then
                local requireStage = tonumber(v.need_stage)
                local currentProcess = tonumber(self:getRenovationProp("process"))
                local maxProcess = tonumber(self:getRenovationProp("process_max"))
                return currentStage >=requireStage and currentProcess == maxProcess
            elseif tag == 2 then
                return currentStage >= tonumber(v.show_stage)
            end
        end
    end
    return false
end

--扩建字段信息
function ExtensionInfo:getProperty(key)
    if self.data[key] then
        return self.data[key]
    end
end
--改造字段信息
function ExtensionInfo:getRenovationProp(key)
    if self.renovationInfo[key] then
        return self.renovationInfo[key]
    end
end

--获取升级要求数据
function ExtensionInfo:getCondictionInfo()
    local res = {}
    if next(self.data) then
        res.wood = tonumber(self:getProperty("wood")) or 0
        res.food = tonumber(self:getProperty("food")) or 0
        res.iron = tonumber(self:getProperty("iron")) or 0
        res.stone = tonumber(self:getProperty("stone")) or 0
        local goodsTbl = string.split(self:getProperty("goods"),"|")
        local goodsCost = {}
        for _, v in pairs(goodsTbl or {}) do
            local goodsInfo = string.split(v,";")
            if #goodsInfo == 2 then
                goodsCost[goodsInfo[1]] = tonumber(goodsInfo[2])
            end
        end
        res.goods = goodsCost
        res.requireLevel = tonumber(self:getProperty("requireLevel")) or 0
    end
    return res
end

--获取下一等级属性显示
function ExtensionInfo:getNextLvValue()
    if self.data.next_id then
        return CCCommonUtilsForLua:call("getPropByIdGroup", "xcj_building_expansion", self.data.next_id, "values")
    else
        return "max"
    end
end

--获取改造需要消耗数据
function ExtensionInfo:getRenovationCost()
    if not self.isRenovation then
        return
    end
    local res = {}
    res.resource = {}
    if next(self.renovationInfo) then
        local wood = tonumber(self:getRenovationProp("wood")) or 0
        if wood > 0 then
            table.insert( res.resource, {num = wood,type = WorldResourceType.Wood})
        end
        local food = tonumber(self:getRenovationProp("food")) or 0
        if food > 0 then
            table.insert( res.resource, {num = food,type = WorldResourceType.Food})
        end
        local stone = tonumber(self:getRenovationProp("stone")) or 0
        if stone > 0 then
            table.insert( res.resource, {num = stone,type = WorldResourceType.Stone})
        end
        local iron = tonumber(self:getRenovationProp("iron")) or 0
        if iron > 0 then
            table.insert( res.resource, {num = iron,type = WorldResourceType.Iron})
        end
        local goodsInfo = string.split(self:getRenovationProp("goods"),";")
        goodsInfo[2] = tonumber(goodsInfo[2]) or 0
        res.goods = goodsInfo
    end
    return res
end

return ExtensionInfo