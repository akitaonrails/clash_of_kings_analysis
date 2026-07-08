local PlayerData = class("PlayerData")

function PlayerData:ctor()
    self.starData = {}
    self.ownedStarBaseId = {}
end

function PlayerData:initWithRawData(data)
    self:initPlayerData(data.userData)
    self:initStarData(data.starData.starArr)
end

function PlayerData:initPlayerData(userData)
    self.exp = tonumber(userData.exp)
    self.gazingLimitNum = tonumber(userData.gazingLimitNum)
    self.gazingNum = tonumber(userData.gazingNum)
    self.lastRecoverTime = tonumber(userData.lastRecoverTime)
    self.nextRecoverTime = tonumber(userData.nextRecoverTime)
    self.level = tonumber(userData.level)
    gNotifierCenter:trigger("starry_sky_player_data_updated")
end

function PlayerData:initStarData(starData)
    local newlyAdded = {}
    local starBaseIds = {}
    for k,v in pairs(starData) do
        self:adjustStarDataType(v)
        if not self.ownedStarBaseId[v.baseId] then
            newlyAdded[v.baseId] = true
        end
        starBaseIds[v.baseId] = true
    end
    self.ownedStarBaseId = starBaseIds
    
    self.starData = starData
    gNotifierCenter:trigger("starry_sky_star_datas_updated", {newlyAdded=newlyAdded, allOwnedStars=starBaseIds})
end

function PlayerData:updateStarBaseData(data, from)
    if data.fieldId and data.fieldLevel then
        gNotifierCenter:trigger("starry_sky_star_field_updated", {fieldId=data.fieldId, fieldLevel=tonumber(data.fieldLevel), from=from})
    end

    for k,v in pairs(self.starData) do
        if v.baseId == data.baseId then
            self:adjustStarDataType(data)
            self.starData[k] = data
            gNotifierCenter:trigger("starry_sky_star_base_updated", {data=data, from=from})
            return
        end
    end
end

function PlayerData:adjustStarDataType(data)
    data.level = tonumber(data.level)
    data.refreshTime = tonumber(data.refreshTime)
    data.nextRefreshTime = tonumber(data.nextRefreshTime)
    data.createTime = tonumber(data.createTime)
    if string.isNilOrEmpty(data.position) then
        data.position = ccp(0, 0)
    else
        local vec = string.split(data.position, ",")
        data.position = ccp(tonumber(vec[1]), tonumber(vec[2]))
    end

    for k,v in pairs(data.proArr) do
        v.proType = tonumber(v.proType)
        v.exp = tonumber(v.exp)
        v.level = tonumber(v.level)
    end
end

function PlayerData:getLevel()
    return self.level
end

function PlayerData:getExp()
    return self.exp
end

function PlayerData:getGazingNum()
    return self.gazingNum
end

function PlayerData:addGazingNum(num)
    self.gazingNum = self.gazingNum - num
    gNotifierCenter:trigger("starry_sky_player_data_updated")
end

function PlayerData:getGazingLimitNum()
    return self.gazingLimitNum
end

function PlayerData:getNextRecoverTime()
    return self.nextRecoverTime
end

function PlayerData:getStarData()
    return self.starData
end

return PlayerData