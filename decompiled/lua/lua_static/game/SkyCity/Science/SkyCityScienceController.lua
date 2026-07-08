

local SkyCityScienceController = class("SkyCityScienceController")

SkyCityScienceControllerIns =  SkyCityScienceControllerIns or nil
function SkyCityScienceController.getInstance()
	if  SkyCityScienceControllerIns == nil then
        SkyCityScienceControllerIns = SkyCityScienceController.new()
	end
	return SkyCityScienceControllerIns
end

function SkyCityScienceController:getScienceConfig()
    if self.scienceConfig == nil then 
        self.scienceConfig = luaXmlController:getGroupByKey("luaxml_sky_city_science")
    end
    return self.scienceConfig
end

function SkyCityScienceController:getScienceConfigById(id)
    if self.scienceConfig == nil then 
        self.scienceConfig = luaXmlController:getGroupByKey("luaxml_sky_city_science")
    end
    
    for _, v in pairs(self.scienceConfig) do
        if v.id == id then 
            return v
        end
    end

    return nil
end

function SkyCityScienceController:getScienceLevelConfig(scienceId, level)
    if self.scienceLevelConfig == nil then 
        self.scienceLevelConfig = luaXmlController:getGroupByKey("luaxml_sky_city_science_level")

        self.levelObj = {}
        for _, v in pairs(self.scienceLevelConfig) do
            if self.levelObj[v.scienceId] == nil then 
                self.levelObj[v.scienceId] = {}
            end
            if self.levelObj[v.scienceId][v.level] == nil then 
                self.levelObj[v.scienceId][v.level] = v
            end
        end
    end

    if self.levelObj[tostring(scienceId)] ~= nil and self.levelObj[tostring(scienceId)][tostring(level)] ~= nil then 
        return self.levelObj[tostring(scienceId)][tostring(level)]
    end
    -- for _, v in pairs(self.scienceLevelConfig) do
    --     if v.scienceId == scienceId and tonumber(level) == tonumber(v.level) then 
    --         return v
    --     end
    -- end

    return nil
end

function SkyCityScienceController:getScienceMaxLevelById(scienceId)
    if self.scienceLevelConfig == nil then 
        self.scienceLevelConfig = luaXmlController:getGroupByKey("luaxml_sky_city_science_level")
    end

    local level = 1
    for _, v in pairs(self.scienceLevelConfig) do
        if v.scienceId == scienceId then 
            if tonumber(level) < tonumber(v.level) then 
                level = tonumber(v.level)
            end
        end
    end

    return level
end

function SkyCityScienceController:InitSkyCityScience(data)
    self.scienceData = data
end

function SkyCityScienceController:getScienceAllEffect()
    if self.scienceData == nil then return {} end
    local rel = {}
    for _, v in pairs(self.scienceData) do
        if v.state == "1" then 
            local levelconfig = self:getScienceLevelConfig(v.scienceId, v.level)
            local effectids = string.split(levelconfig.effect,";")
            local effectvalues = string.split(levelconfig.effectValue,";")
            for i, effectId in ipairs(effectids) do
                if rel[effectId] == nil then 
                    rel[effectId] = 0
                end
                rel[effectId] = rel[effectId] + tonumber(effectvalues[i])
            end
        end
    end

    local relarr = {}
    for id, v in pairs(rel) do
        local d = {}
        d.id = id
        d.value = v
        table.insert(relarr, d)
    end
    return relarr
end

function SkyCityScienceController:updateNetData(data)
    self.scienceData = data
    local config = self:getScienceConfig()
    for _, v in pairs(data) do
        local d = utils.deepCopy(config[v.scienceId])
        d.state = tonumber(v.state)
        d.level = tonumber(v.level)
        if d.level == 0 then 
            d.level = 1
        end
        d.isMaxLv = tonumber(v.level) >= tonumber(d.maxlv)
        d.levelConfig = self:getScienceLevelConfig(d.id, d.level)
        config[v.scienceId] = d
    end

    local listarr = {}
    for _, v in pairs(config) do
        local d = utils.deepCopy(v)
        d.levelConfig = self:getScienceLevelConfig(d.id, tostring(d.level))
        -- if d.levelConfig == nil then 
        --     -- dump(self:getScienceLevelConfig(d.id, "1"),"插入")
        --     d.levelConfig = self:getScienceLevelConfig(d.id, "1")
        -- end
        
        table.insert(listarr, d)
    end
    
    table.sort(listarr,function ( f,s )
        return tonumber(f.order) < tonumber(s.order)
    end)

    return listarr
end

function SkyCityScienceController:reqData(callback)
    utils.requestServer("skyCityScience.info",nil,nil,function ( tbl )

        -- dump(tbl)
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return true
        end
        -- dump(tbl)
        local arr = self:updateNetData(tbl.scienceArr)
        if callback then 
            callback(arr)
        end
    end)
end

function SkyCityScienceController:reqScienceUpdate(scienceId, callback)
    utils.requestServer("skyCityScience.upgrade", {{"scienceId",CCString:create(scienceId)}}, nil, function ( tbl )
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return true
        end

        local config = self:getScienceConfig()
        if config ~= nil then 
            if config[tbl.scienceId] ~= nil then 
                local d = config[tbl.scienceId]
                d.level = tonumber(tbl.level)
                d.isMaxLv = d.level >= tonumber(d.maxlv)
            end
        end
        if callback then
            callback(tonumber(tbl.level))
        end
    end)
end

function SkyCityScienceController:getScienceDataByLevel(scienceId, curLevel)
    local config = self:getScienceConfig()
    if config == nil then return nil end
    config = config[scienceId]
    if config == nil then return nil end
    
    local d = utils.deepCopy(config) 
    if d.level == nil then 
        d.level = tonumber(curLevel)
    end

    d.levelConfig = self:getScienceLevelConfig(d.id, d.level)
    return d
end

function SkyCityScienceController:openScienceView()
    local view = Drequire("game.SkyCity.Science.SkyCityScienceView"):create()
    PopupViewController:addPopupInView(view)
end

function SkyCityScienceController:openScienceUpdateView(scienceId, curLevel, canUpdate)
    local d = self:getScienceDataByLevel(scienceId, curLevel)
    local nextLevelConfig = nil
    if not d.isMaxLv then 
        nextLevelConfig = self:getScienceLevelConfig(d.id, d.level+1)
    end
    local view = Drequire("game.SkyCity.Science.ScienceUpdateView"):create(d, nextLevelConfig, canUpdate)
    PopupViewController:addPopupView(view)
end

function SkyCityScienceController:getNextLevelConfig(scienceId, curLevel)
    local d = self:getScienceDataByLevel(scienceId, curLevel)
    local nextLevelConfig = nil
    if not d.isMaxLv then 
        nextLevelConfig = self:getScienceLevelConfig(d.id, d.level+1)
    end
    return nextLevelConfig
end

function SkyCityScienceController:getAllInfo()
    local arr = self:updateNetData(self.scienceData)
    local honor = SkyCityEntranceController:getPlayerInfo().skyCityHonor
    local rel = {}
    for _, v in pairs(arr) do
        if tonumber(v.withHonor) <= honor then 
            local effects = string.split(v.levelConfig.effect,";")
            local effectValues = string.split(v.levelConfig.effectValue,";")
            local effect = effects[1]
            local value = effectValues[1]
            if rel[effect] == nil then 
                rel[effect] = tonumber(value)
            else
                rel[effect] = rel[effect] + tonumber(value)
            end
        end
    end

    local arrdata = {}
    for k, v in pairs(rel) do
        local d = {}
        d.effect = k
        d.value  = v
        table.insert(arrdata, d)
    end

    return arrdata
end

function SkyCityScienceController:getAllLevelConfigWithId(scienceId, curLevel)
    if self.scienceLevelConfig == nil then 
        self.scienceLevelConfig = luaXmlController:getGroupByKey("luaxml_sky_city_science_level")
    end

    local rel = {}
    for _, v in pairs(self.scienceLevelConfig) do
        if v.scienceId == scienceId then 
            local effects = string.split(v.effect,";")
            local effectValues = string.split(v.effectValue,";")
            local effect = effects[1]
            local value = effectValues[1]
            if rel[v.level] == nil then 
                rel[v.level] = {}
                rel[v.level].level = v.level
                rel[v.level].effect = effect
                rel[v.level].value = tonumber(value)
            else
                rel[v.level].value = rel[v.level].value + tonumber(value)
            end
        end
    end

    local arrdata = {}
    for k, v in pairs(rel) do
        local d = {}
        d.effect = v.effect
        d.value  = v.value
        d.level  = v.level
        d.curLevel = curLevel
        table.insert(arrdata, d)
    end

    table.sort(arrdata, function (a, b)
        return atoi(a.level) < atoi(b.level)
    end)

    return arrdata
end


function SkyCityScienceController:getUnlockTag(scienceId)
    if self.unlock == nil then 
        self.unlock = {}
    end
    if self.unlock[scienceId] == nil then 
        self.unlock[scienceId] = true
        return false
    end
    return true
end

function SkyCityScienceController:reqCanUpdate(callback)
    utils.requestServer("skyCityScience.info",nil,nil,function ( tbl )

        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            callback(false)
            return true
        end
        
        local arr = self:updateNetData(tbl.scienceArr)
        for _, v in pairs(arr) do
            if v.isMaxLv == false then 
                if tonumber(v.withHonor) <= SkyCityEntranceController:getPlayerInfo().skyCityHonor then 
                    local nextLevelConfig = self:getNextLevelConfig(v.id, v.level)
                    if nextLevelConfig ~= nil then 
                        local strs = string.split(nextLevelConfig.useItem, ";")
                        local toolInfo = ToolController:call("getToolInfoForLua",tonumber(strs[1]))
                        local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
                        local rel = tonumber(cnt) >= tonumber(strs[2])
                        if rel then 
                            callback(true)
                            return
                        end
                    end
                end
            end
        end
        callback(false)
    end)
end

-- 单个天空家园科技战力
function SkyCityScienceController:getSkyCitySkillPower(skillId, level)
	local summary = PowerCtrl:getInstance():getSummary("SingleSkyCityScience")
    local power = summary:summaryPower(skillId, level)
    
	return power
end

return SkyCityScienceController