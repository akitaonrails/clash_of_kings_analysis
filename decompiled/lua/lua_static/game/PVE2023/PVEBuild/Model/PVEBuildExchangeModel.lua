
local BaseModel = Drequire('game.PVE2023.PVEBuild.Model.PVEBuildBaseModel')
local PVEBuildExchangeModel = class("PVEBuildExchangeModel", BaseModel)
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()

function PVEBuildExchangeModel:getTileBtnFuns()
    return  {"game.PVE2023.PVEBuild.View.PVEBuildCommonView"}
end

function PVEBuildExchangeModel:setAllData(data)
    self.allData = data
    self.buildData = data.buildInfo
    local exchangeInfo = self.buildData.exchangeInfo
    self.exchanges = exchangeInfo.exchanges
    table.sort(self.exchanges, function(a, b)
        return atoi(a.id) < atoi(b.id)
    end)
    self.exchangeInfos = exchangeInfo.exchangeInfos or {}
    self.exchangeConfigId = self.exchanges[1].id
    self.consume = self.exchanges[1].config.consume

    self:setReward()
end

function PVEBuildExchangeModel:setReward()
    self.reward = self.exchanges[1].config.reward
    for i,v in ipairs(self.exchangeInfos or {}) do
        if v.uid == PVEMapBuildCtl:getPuid() then
            for key, value in ipairs (self.exchanges or {}) do
                if value.id == v.exchangeConfigId then
                    self.reward = value.config.reward
                    return
                end
            end
        end
    end
end

function PVEBuildExchangeModel:updateData(index)
    if self.exchanges[index] then
        self.exchangeConfigId = self.exchanges[index].id
        self.consume = self.exchanges[index].config.consume
        self.reward = self.exchanges[index].config.reward
    end
end

function PVEBuildExchangeModel:getConsumeArr()
    return self:getConsumeArrByString(self.consume)
end

function PVEBuildExchangeModel:getConsumeArrByString(consume)
    local items = {}
    local arr = string.splitNSep(consume, "|,")
    for i,v in ipairs(arr) do
        if v[1] == "0" then -- 装备
            local tmp = {itemId=atoi(v[2]), type=5, num=atoi(v[3])}
            table.insert(items, tmp)
        else -- 道具
            local tmp = {itemId=atoi(v[2]), type=0, num=atoi(v[3])}
            table.insert(items, tmp)
        end
	end
    return items
end

function PVEBuildExchangeModel:getRewardArr()
    return self:getConsumeArrByString(self.reward)
end

function PVEBuildExchangeModel:getMemberList()
    local memberList = {}
    local max_user = atoi(self.buildConfig.max_user)
    for k=1, max_user do
        if self.exchangeInfos and self.exchangeInfos[k] then
            local v = self.exchangeInfos[k]
            local info = {uid = v.uid, pic = v.pic, name = v.name, picVer = tonumber(v.picVer), arriveTime = tonumber(v.endTime)/1000 ,text = "52630535"}
            table.insert(memberList,info)
        else
            local info = {}
            table.insert(memberList,info)
        end
    end
    return memberList
end

function PVEBuildExchangeModel:getMultiExchangeData()
    self.multiExchangeData = {}
    if table.isNilOrEmpty(self.multiExchangeData) then
        self.multiExchangeData.getReward = {}
        self.multiExchangeData.needItems = {}
        for k, v in ipairs (self.exchanges) do
            local getTmp = self:getConsumeArrByString(v.config.reward)[1]
            getTmp.curValue = atoi(v.curValue)
            local needTmp = self:getConsumeArrByString(v.config.consume)
            table.insert(self.multiExchangeData.getReward, getTmp)
            table.insert(self.multiExchangeData.needItems, needTmp)
        end
    end
    return  self.multiExchangeData
end

function PVEBuildExchangeModel:getSelfEndTime()
    local selfEndTime = 0
    for i,v in ipairs(self.exchangeInfos or {}) do
        if v.uid == PVEMapBuildCtl:getPuid() then
            selfEndTime = atoi(v.endTime)
        end
    end
    return selfEndTime
end

return PVEBuildExchangeModel