-- @Author: yanwei
-- @Date: 2021-05-14 15:41:02
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-14 15:41:02
-- 处理建筑逻辑
require('game.NightCity.building.NCBuildingConfig')
local NCFunBuildController = class('NCFunBuildController')
local SceneType = {
    MainCity = 1,
    NightCity = 2,
}

local _funBuildControlInst = nil
function NCFunBuildController:getInstance()
    if not _funBuildControlInst then
        _funBuildControlInst = NCFunBuildController.new()
        guiCommonGlobal.controllerAutoPurge(_funBuildControlInst)
    end
    return _funBuildControlInst
end

function NCFunBuildController:purge()
    _funBuildControlInst = nil
end

function NCFunBuildController:ctor()
    -- 永夜城建筑数据
    self.m_ncBuildData = {} --map<buildingKey, FunBuildInfo>
    self.m_ncBuildPosData = {} -- <pos, FunBuildInfo>
end

function NCFunBuildController:createBuild(buildingKey)
    -- 创建建筑 支持自定义类
    local buildId = string.format('%d', tonumber(buildingKey)/1000)
    local buildPath = NCBuildPath[buildId]
    if not buildPath then
        buildPath = NCBuildPath['commonPath']
    end
    return Drequire(buildPath).new(buildingKey)
end

function NCFunBuildController:createSpeBuild(buildingKey)
    -- 特殊建筑
    local buildPath = NCBuildPath[buildingKey]
    if not buildPath then
        buildPath = NCBuildPath['commonPathSpe']
    end
    return Drequire(buildPath).new(buildingKey)
end

function NCFunBuildController:createBuildBtnsConfig(buildingKey)
    -- 创建建筑按钮列表
    local buildId = string.format('%d', tonumber(buildingKey)/1000)
    local path = NCBuildBtnsPath[buildId] or NCBuildBtnsPath['commonPath']
    return Drequire(path).new(buildingKey)
end

function NCFunBuildController:createSpeBuildBtnsConfig(buildingKey)
    -- 创建特殊建筑按钮列表
    buildingKey = tostring(buildingKey)
    local path = NCBuildBtnsPath[buildingKey] or NCBuildBtnsPath['commonPathSpe']
    return Drequire(path).new(buildingKey)
end

function NCFunBuildController:createBuildState(buildingKey, funBuild)
    -- 创建建筑身上的状态
    local buildId = string.format('%d', tonumber(buildingKey)/1000)
    local path = NCBuildStatePath[buildId] or NCBuildStatePath['commonPath']
    local buildState = Drequire(path).new(buildingKey, funBuild)
    return buildState
end

function NCFunBuildController:createSpeBuildState(buildingKey, funBuild)
    -- 创建特殊建筑身上的状态
    local path = NCBuildStatePath[buildingKey] or NCBuildStatePath['commonPathSpe']
    local buildState = Drequire(path).new(buildingKey, funBuild)
    return buildState
end

function NCFunBuildController:getNCBuildData()
    -- 永夜城的建筑数据
    local _biMap = FunBuildController:call("getInstance"):getProperty("curBuildsInfo")
    for k, v in pairs(_biMap or {}) do
        local sceneType = v:getProperty("m_scene")
        if sceneType == SceneType.NightCity then
            self.m_ncBuildData[k] = v
            local pos = v:getProperty('pos')
            self.m_ncBuildPosData[pos] = v
        end
    end
    return self.m_ncBuildData
end

function NCFunBuildController:getNCBuildPosData()
    -- 位置对应建筑数据
    self:getNCBuildData()
    return self.m_ncBuildPosData
end

function NCFunBuildController:getBuildInfoByBuildingkey(buildingKey)
    return FunBuildController:call("getFunbuildForLua", buildingKey)
end

function NCFunBuildController:getBuildLevel(buildingKey, checkStar)
    -- 建筑等级
    local bInfo = self:getBuildInfoByBuildingkey(buildingKey)
    local level = 0
    if not bInfo then
        return level
    end
    level = bInfo:getProperty('level')
    if checkStar then
        level = level + bInfo:getProperty('starNum')
    end
    return level
end

function NCFunBuildController:checkNightCityBuild(buildingType)
    -- 判断是永夜城建筑
    buildingType = tonumber(buildingType)
    return buildingType>=FUN_NC_BUILD_MAIN and buildingType<=FUN_NC_BUILD_DOCK

end

function NCFunBuildController:dealFunBuildDetailNode(dict)
    -- 建筑详情处理
    Drequire('game.NightCity.building.NCBuildingConfig')
    local scrollView = dict:objectForKey("scrollView")
    -- parent
    scrollView = tolua.cast(scrollView, "cc.ScrollView")
    local data = dict:objectForKey("data")
    data = tolua.cast(data, "CCDictionary")
    local tbl = dictToLuaTable(data)
    local curX = tonumber(tbl.curX)
    local curY = tonumber(tbl.curY)
    local buildingKey = tonumber(tbl.buildingKey)
    local info = self:getBuildInfoByBuildingkey(buildingKey)
    local buildType = info:getProperty('type')
    local result = 0
    local func = NCBuildDetailNodePath[tostring(buildType)]
    if func then
        result = 1
        local params = {
            curX = curX, 
            curY = curY,
            buildInfo = info,
            parent = scrollView,
        }
        curX, curY = func(params)
    end

    dict:setObject(CCString:create(tostring(result)), 'result')
    data:setObject(CCString:create(tostring(curX)), 'curX')
    data:setObject(CCString:create(tostring(curY)), 'curY')
end

return NCFunBuildController