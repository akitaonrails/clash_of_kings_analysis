--[[
    ExploreRoadController
    开拓之路 Controller
]]

local _instance = nil
local ExploreRoadController = class("ExploreRoadController")
ExploreRoadController.__index = ExploreRoadController

function ExploreRoadController.getInstance()
    if not _instance then
        _instance = ExploreRoadController.new()
    end

    return _instance
end

function ExploreRoadController:purge()
    if _instance then
        _instance = nil 
    end
end

function ExploreRoadController:ctor()
    self:loadAllRoadConfig()
end

function ExploreRoadController:loadAllRoadConfig()
    self.m_exploreRoadArr = {}
    self.m_exploreRoadMap = {}

    local xmlData = CCCommonUtilsForLua:getGroupByKey("open_up_way")
    for _, roadInfo in pairs(xmlData) do 
        if roadInfo then
            roadInfo.time = atoi(roadInfo.time) * 3600 -- 配置表time单位：小时
            roadInfo.level = atoi(roadInfo.level)
            if roadInfo.level <= 30 then
                roadInfo.desc = getLang("10200709", roadInfo.level)
            else
                roadInfo.desc = getLang("10200710", roadInfo.level - 30)
            end
            table.insert(self.m_exploreRoadArr, roadInfo)
            self.m_exploreRoadMap[roadInfo.id] = roadInfo
        end
    end

    table.sort(self.m_exploreRoadArr, function (a, b)
        return a.time < b.time
    end)
end

function ExploreRoadController:getAllRoad()
    return self.m_exploreRoadArr or {}
end

function ExploreRoadController:getRoad(roadId)
    if roadId and self.m_exploreRoadMap[roadId] then
        return self.m_exploreRoadMap[roadId]
    end
end

function ExploreRoadController:getCurRoad()
    local passTime = GlobalData:call("getTimeStamp") - GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    if self.m_exploreRoadArr[1] then
        if passTime < self.m_exploreRoadArr[1].time then
            -- 第一条配置之前的阶段需要特殊处理
            return -1
        end
    end

    for _, roadInfo in ipairs(self.m_exploreRoadArr) do
        if passTime >= roadInfo.time then
            return roadInfo -- 最新已解锁的阶段
        end
    end
end

function ExploreRoadController:getNextRoad()
    local passTime = GlobalData:call("getTimeStamp") - GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    for _, roadInfo in ipairs(self.m_exploreRoadArr) do
        if passTime < roadInfo.time then
            return roadInfo -- 最近即将解锁的阶段
        end
    end
end

function ExploreRoadController:getLastRoad()
    if #self.m_exploreRoadArr > 0 then
        return self.m_exploreRoadArr[#self.m_exploreRoadArr]
    end
end

function ExploreRoadController:getExploreRoadLimit(dict)
    -- 主城等级
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv == 30 then
        mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    end

    -- 最近即将解锁的阶段
    local nextRoad = self:getNextRoad()
    if nextRoad then
        if mainCityLv < nextRoad.level - 1 then -- 达到解锁条件
            dict:setObject(CCString:create("true"), "isUnlock")
            local curRoad = self:getCurRoad()
            if curRoad == -1 then -- 第一条配置之前的阶段
                dict:setObject(CCString:create("true"), "isSpecial")
            else
                dict:setObject(CCString:create(curRoad.desc), "desc")
                -- dict:setObject(CCInteger:create(curRoad.time), "time")
            end
        else
            dict:setObject(CCString:create("false"), "isUnlock")
            dict:setObject(CCString:create(nextRoad.desc), "desc")
            dict:setObject(CCString:create(nextRoad.time), "time")
        end
    else
        local lastRoad = self:getLastRoad()
        if lastRoad then
            dict:setObject(CCString:create("true"), "isUnlock")
            dict:setObject(CCString:create(lastRoad.desc), "desc")
            dict:setObject(CCString:create(0), "time")
        else
            -- 没有配置表
            dict:setObject(CCString:create("true"), "noData")
        end
    end
end

return ExploreRoadController
