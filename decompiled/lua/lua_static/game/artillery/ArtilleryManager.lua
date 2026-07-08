local ArtilleryManager = class("ArtilleryManager")

local interval_protect = 60
local startTime_protect = 1522241082 --2018/3/28 20:44:42 北京时间

--生产大炮
local produceCommand = class("produceCommand", LuaCommandBase)

function produceCommand:create(id, num, gold)
    local ret = produceCommand.new()
    ret:initWithName("artillery.produce")
    ret:putParam("id", CCString:create(tostring(id)))
    ret:putParam("num", CCInteger:create(tonumber(num)))
    ret:putParam("gold", CCBool:create(gold))
    ret.id = id
    ret.num = num
    return ret
end

function produceCommand:handleReceive( dict )
    Dprint("produceCommand:handleReceive")
    
    local tbl, params = self:parseMsg(dict, true)
    Dprint("produceCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        if (tbl == true) then
            CCSafeNotificationCenter:postNotification("artillery.remove")
        end
        return tbl
    end

    local param = {
        id = self.id,
        train = self.num,
    }
    ArtilleryManager.updateArtilleryData(param)
    CCSafeNotificationCenter:postNotification("artillery.produce")

    local queue = params:objectForKey("queue")
    if queue then
        QueueController:call("addQueueInfo", queue)
    end

    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    resourceInfo:call("setResourceData", params)

    return true
end

--收集大炮
local collectCommand = class("collectCommand", LuaCommandBase)

function collectCommand:create(id, uuid)
    local ret = collectCommand.new()
    ret:initWithName("artillery.collect")
    ret:putParam("id", CCString:create(tostring(id)))
    ret:putParam("uuid", CCString:create(tostring(uuid)))
    return ret
end

function collectCommand:handleReceive( dict )
    Dprint("collectCommand:handleReceive")
    
    local tbl, params = self:parseMsg(dict, true)
    Dprint("collectCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        -- if (tbl == true) then
        --     CCSafeNotificationCenter:postNotification("artillery.remove")
        -- end
        return tbl
    end

    ArtilleryManager.updateArtilleryData(tbl)
    CCSafeNotificationCenter:postNotification("artillery.collect")

    local vanishTime = atoi(tbl.vanishTime)
    if vanishTime ~= 0 and vanishTime < utils.getTime() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52248235"))
    else   
        CCLoadSprite:call("loadDynamicResourceByName", "artillery_face")
        local name = CCCommonUtilsForLua:call("getNameById", tbl.id)
        local icon = CCCommonUtilsForLua:call("getIcon", tbl.id)
        CCCommonUtilsForLua:call("flyHint", icon, getLang("9490015"), getLang("9490060", name))
    end

    return true
end

--生产大炮
local attackCommand = class("attackCommand", LuaCommandBase)

function attackCommand:create(index, marchType, id, num)
    local ret = attackCommand.new()
    ret:initWithName("world.march")
    ret:putParam("point", CCInteger:create(atoi(index)))
    ret:putParam("type", CCInteger:create(atoi(marchType)))

    local artillery = CCDictionary:create()
    artillery:setObject(CCString:create(id), "id")
    artillery:setObject(CCInteger:create(atoi(num)), "num")
    ret:putParam("artillery", artillery)

    return ret
end

function attackCommand:handleReceive( dict )
    Dprint("attackCommand:handleReceive")
    
    local tbl, params = self:parseMsg(dict, true)
    Dprint("attackCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        if (tbl == true) then
            CCSafeNotificationCenter:postNotification("artillery.remove")
        end
        return tbl
    end
    CCSafeNotificationCenter:postNotification("artillery.attack")

    local map = WorldMapView:call("instance")
    --local shouldChangePos = GlobalData:call("getPlayerInfo"):getProperty("shouldChangePos")
    if map then
        map:call("showViewAfterDeploy", params)
    end

    return true
end

--触发status
local effectCommand = class("effectCommand", LuaCommandBase)

function effectCommand:create(statusId)
    local ret = effectCommand.new()
    ret:initWithName("artillery.status.effect")
    ret:putParam("statusId", CCInteger:create(atoi(statusId)))

    return ret
end

function effectCommand:handleReceive( dict )
    Dprint("effectCommand:handleReceive")
    
    local tbl, params = self:parseMsg(dict, false)
    Dprint("effectCommand:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end
    return true
end


--生产请求
function ArtilleryManager.produce(id, num, gold)
    local cmd = produceCommand:create(id, num, gold)
    cmd:send()
end

--收集请求
function ArtilleryManager.collect(id, uuid)
    local cmd = collectCommand:create(id, uuid)
    cmd:send()
end

--攻击请求
function ArtilleryManager.attack(index, marchType, id, num)
    if index and marchType and id and num then
        local cmd = attackCommand:create(index, marchType, id, num)
        cmd:send()
    end
end

--触发status
function ArtilleryManager.effectStatus(statusId)
    local cmd = effectCommand:create(statusId)
    cmd:send()
end


function ArtilleryManager.operate(param)
    if type(param) == "table" then
        local operation = param.operation
        if operation == "collect" then
            ArtilleryManager.collect(param.id, param.uuid)
        elseif operation == "cancel" then
            ArtilleryManager.cancel()
        end
    else
        local operation = param:valueForKey("operation"):getCString()
        if operation == "getUnlockItem" then
            local unlockItem = ArtilleryManager.getUnlockItem()
            param:setObject(CCString:create(unlockItem), "unlockItem")
        elseif operation == "getNextUnlockInfo" then
            ArtilleryManager.getNextUnlockInfo(param)
        elseif operation == "checkArtilleryCanAttack" then
            ArtilleryManager.checkArtilleryCanAttack(param)
        end
    end
end

function ArtilleryManager.initConfig(params)
    if params ~= nil then
        local artilleryData = params:objectForKey("artillery_info")
        if artilleryData then
            ArtilleryManager.damage =  artilleryData:valueForKey("damage"):intValue()
            
            local status = tolua.cast(artilleryData:objectForKey("status"), "CCArray")
            if status then
                ArtilleryManager.updateStatus(arrayToLuaTable(status))
            end

            artilleryData = tolua.cast(artilleryData:objectForKey("artilleries"), "CCArray")
            if artilleryData then
                artilleryData = arrayToLuaTable(artilleryData)
                ArtilleryManager.artilleryData = {}
                for _, value in ipairs(artilleryData) do
                    ArtilleryManager.artilleryData[value.id] = value
                end
                ArtilleryManager.initDataConfig()
                ArtilleryManager.updateLockData()
                ArtilleryManager.checkArtilleriesOpen()
            end
        end
    end
end

function ArtilleryManager.initDataConfig()
    local tempTable = dictToLuaTable(LocalController:call("DBXMLManager"):call("getGroupByKey", "artillery"))
    for k1, v1 in ipairs4ScatteredT(tempTable) do
        if ArtilleryManager.artilleryData[v1.id] == nil then
            ArtilleryManager.artilleryData[v1.id] = {}
            ArtilleryManager.artilleryData[v1.id].id = v1.id
            ArtilleryManager.artilleryData[v1.id].num = 0
            ArtilleryManager.artilleryData[v1.id].train = 0
            ArtilleryManager.artilleryData[v1.id].timeStamp = 0
        end

        for k2, v2 in pairs(v1) do
            ArtilleryManager.artilleryData[v1.id][k2] = v2
        end
    end
end

function ArtilleryManager.updateLockData()
     --检查大炮是否解锁
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_ARTILLERY)
    if buildId ~= 0 then
        local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
        local lv = buildInfo:getProperty("level")

        for key, value in pairs(ArtilleryManager.artilleryData or {}) do
            if value.build and value.build ~= "" then
                ArtilleryManager.artilleryData[key].buildUnlock = (atoi(value.build) <= lv + FUN_BUILD_ARTILLERY)
            else
                ArtilleryManager.artilleryData[key].buildUnlock = true
            end

            if value.science and value.science ~= "" then
                local needLv = atoi(value.science) % 100
                local realScienceId = atoi(value.science) - needLv
                local slv = ScienceController:call("getScienceLevel", realScienceId)
                ArtilleryManager.artilleryData[key].techUnlock = not (slv < needLv)
            else
                ArtilleryManager.artilleryData[key].techUnlock = true
            end
            
            if value.saga_science and value.saga_science ~= "" then
                local science_id = CCCommonUtilsForLua:call("getPropByIdGroup", "saga_tower_science_up", value.saga_science, "science_id")
                local highTechData = HighTechController.getInstance():getScienceDataById(atoi(science_id))
                --dump(highTechData, "highTechData")
                if highTechData then
                    ArtilleryManager.artilleryData[key].sagaUnlock = not highTechData:isLocked()
                else
                    ArtilleryManager.artilleryData[key].sagaUnlock = false
                end
            else
                ArtilleryManager.artilleryData[key].sagaUnlock = true
            end
        end
    end 

    if CCCommonUtilsForLua:isFunOpenByKey("green_clash_artillery") then
        for key, value in pairs(ArtilleryManager.artilleryData or {}) do
            if atoi(value.attack_type) == WorldCityType.WORLD_CUP_CLASH_CIVILIZATION then
                ArtilleryManager.artilleryData[key].greenUnlock = true
            end
        end
    end
end

function ArtilleryManager.checkArtilleriesOpen()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local serverId = playerInfo:getProperty("selfServerId")

    for artilleryId, data in ipairs4ScatteredT(ArtilleryManager.artilleryData or {}) do
        local checkVersion = false
        local checkServer = false

        if data.version and data.version ~= "" then
            checkVersion = CCCommonUtilsForLua:call("checkVersion", data.version)
        end

        if data.server and data.server ~= "" then
            if data.server == "all" then
                checkServer = true
            elseif data.server == "close" then
                checkServer = false
            else
                checkServer = ArtilleryManager.checkServer(serverId, data.server)
            end
        end

        if checkVersion and checkServer then
            ArtilleryManager.artilleryData[artilleryId].open = true 
        else
            ArtilleryManager.artilleryData[artilleryId].open = false 
        end
    end
end

function ArtilleryManager.getArtilleries()
    ArtilleryManager.updateLockData()

    local artilleries = {}
    for artilleryId, data in ipairs4ScatteredT(ArtilleryManager.artilleryData or {}) do
        if data.open then
            artilleries[#artilleries + 1] = artilleryId
        end
    end

    return artilleries
end

function ArtilleryManager.getArtilleryData(artilleryId)
    return ArtilleryManager.artilleryData[artilleryId] or {}
end

function ArtilleryManager.getNeedItemMap(artilleryId)
    local artilleryData = ArtilleryManager.getArtilleryData(artilleryId)
    local itemMap = {}
    if artilleryData.item then
        local slot = splitString(artilleryData.item, "|")
        for _, value in ipairs(slot) do
            local t = splitString(value, ";")
            if #t == 2 then
                itemMap[#itemMap + 1] = t
            end
        end
    end

    return itemMap
end

function ArtilleryManager.getUnlockItem()
    local unlockItem = {}
    for k, v in ipairs4ScatteredT(ArtilleryManager.artilleryData or {}) do
        local unlockLv = atoi(v.build) - FUN_BUILD_ARTILLERY
        unlockItem[#unlockItem + 1] =  unlockLv .. "," .. k
    end

    return table.concat(unlockItem, "|")
end

function ArtilleryManager.getNextUnlockInfo(param)
    --检查大炮是否解锁
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_ARTILLERY)
    if buildId ~= 0 then
        local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
        local buildLv = buildInfo:getProperty("level")
        for k, v in ipairs4ScatteredT(ArtilleryManager.artilleryData or {}) do
            local unlockLv = atoi(v.build) - FUN_BUILD_ARTILLERY
            if buildLv < unlockLv then
                param:setObject(CCString:create(k), "artilleryId")
                param:setObject(CCString:create(tostring(unlockLv)), "unlockLv")
                break
            end
        end
    end
end

function ArtilleryManager.checkArtilleryCanAttack(param)
    local pointType = param:valueForKey("pointType"):getCString()
    for k, v in ipairs4ScatteredT(ArtilleryManager.artilleryData or {}) do
        if v.open then
            local attack_types = splitString(v.attack_type, ";")
            for _, at in ipairs(attack_types) do
                if tostring(pointType) == at then
                    param:setObject(CCString:create("true"), "canAttack")
                    return
                end
            end
        end
    end

    param:setObject(CCString:create("false"), "canAttack")
end

function ArtilleryManager.getArtilleriesByPointType(pointType)
    ArtilleryManager.updateLockData()

    local artilleries = {}

    for k, v in ipairs4ScatteredT(ArtilleryManager.artilleryData or {}) do
        if v.open then
            local attack_types = splitString(v.attack_type, ";")
            for _, at in ipairs(attack_types) do
                if tostring(pointType) == at then
                    artilleries[#artilleries + 1] = v
                    break
                end
            end
        end
    end

    return artilleries
end

function ArtilleryManager.getArtilleryTrainMax()
    return 1
end

function ArtilleryManager.getArtilleryTrainTime(artilleryId, num)
    local artilleryData = ArtilleryManager.getArtilleryData(artilleryId)
    return atoi(artilleryData.time) * num
end

function ArtilleryManager.getOccupyVolume()
    local volume =  0
    for key, value in pairs(ArtilleryManager.artilleryData or {}) do
        volume = volume + atoi(value.volume) * atoi(value.num)
    end
    return volume
end

function ArtilleryManager.getAllCount()
    local count = 0
    for _, value in pairs(ArtilleryManager.artilleryData or {}) do  
        if value.open then
            count = count + atoi(value.num)
        end
    end
    return count 
end

function ArtilleryManager.getAllVolume()
    local volume = 0
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_ARTILLERY)
    if buildId ~= 0 then
        local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
        volume = atoi(buildInfo:getProperty("para1"))
    end 

    return volume
end

function ArtilleryManager.checkServer(serverId, servers)
    local tbl = splitString(servers, ";")
    for i = 1, #tbl do
        local areaStr = tbl[i]
        local area = splitString(areaStr, "-")
        if #area == 1 then
            if tonumber(area[1]) == serverId then
                return true
            end
        elseif #area == 2 then
            local head = tonumber(area[1])
            local tail = tonumber(area[2])
            if head <= serverId and serverId <= tail then
                return true
            end
        end
    end

    return false
end

function ArtilleryManager.updateArtilleryData(data)
    if table.isNilOrEmpty(data) or not data.id then
        return
    end

    local id = data.id
    if data.num then
        ArtilleryManager.artilleryData[id].num = data.num
    end

    if data.train then
        ArtilleryManager.artilleryData[id].train = data.train
    end

    if data.timeStamp then
        ArtilleryManager.artilleryData[id].timeStamp = data.timeStamp
    end

    if data.addingTime then
        ArtilleryManager.artilleryData[id].addingTime = data.addingTime
    end

    if data.vanishTime then
        ArtilleryManager.artilleryData[id].vanishTime = data.vanishTime
    end
end

function ArtilleryManager.cancel()
    for key, value in pairs(ArtilleryManager.artilleryData or {}) do
        ArtilleryManager.artilleryData[key].train = 0
    end
end

function ArtilleryManager.updateDamage(damage)
    ArtilleryManager.damage = damage or 0
end

function ArtilleryManager.getDamage()
    return ArtilleryManager.damage or 0
end

function ArtilleryManager.getDamageLimit()
    local damageLimit = 0
    local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_ARTILLERY)
    if buildId ~= 0 then
        local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
        damageLimit = atoi(buildInfo:getProperty("para2"))
    end 

    return damageLimit
end

function ArtilleryManager.update(dt)
    local now = GlobalData:call("getTimeStamp")
    for _, slot in pairs(ArtilleryManager.status) do
        local startTime = atoi(slot.startTime) 
        local effect = (atoi(slot.endTime) >= now)
        local interval = math.max(atoi(slot.interval), interval_protect)
        local past = now - startTime
        if effect and past % interval == 0 then
            ArtilleryManager.effectStatus(slot.statusId)
        end
    end

    for k, v in pairs(ArtilleryManager.artilleryData or {}) do
        if v.open then
            local vanishTime = atoi(v.vanishTime)
            if vanishTime ~= 0 and vanishTime < now * 1000 and atoi(v.num) > 0 then
                v.num = 0
            end
        end
    end
end

function ArtilleryManager.updateStatus(status)
    ArtilleryManager.status = {}

    local now = GlobalData:call("getTimeStamp")
    for _, slot in pairs(status or {}) do
        local startTime = atoi(slot.startTime)
        local endTime = atoi(slot.endTime)
        if startTime > startTime_protect and endTime > now then
            ArtilleryManager.status[#ArtilleryManager.status + 1] = slot
        end
    end

    if ArtilleryManager.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(ArtilleryManager.entry)
    end
    ArtilleryManager.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc( ArtilleryManager.update , 1.0, false)
end

function ArtilleryManager.updateCityDefense(cityDefValue)
    if cityDefValue then
        GlobalData:call("shared"):setProperty("cityDefenseVal", tonumber(cityDefValue))
    end 
end

function ArtilleryManager.purge()
    if ArtilleryManager.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(ArtilleryManager.entry)
    end
    ArtilleryManager.artilleryData = nil
    ArtilleryManager.damage = nil
    ArtilleryManager.status = nil
    ArtilleryManager.entry = nil
end

return ArtilleryManager
