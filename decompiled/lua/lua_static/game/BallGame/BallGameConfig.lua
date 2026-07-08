local BallGameConfig = class('BallGameConfig')
local BallGameFunc = require("game.BallGame.BallGameFunc")
local BallGameConst = require("game.BallGame.BallGameConst")
function BallGameConfig:ctor(xmlNameParam)
    self.xmlNameParam = xmlNameParam or {}
end
function BallGameConfig:create(xmlNameParam)
	local config = BallGameConfig.new(xmlNameParam)
	return  config
end

--格子的唯一标识
function BallGameConfig:getPIDByPos(tilePT)
    local PID = (tilePT.x-1) * BallGameConst.COLUMN + tilePT.y
    return PID
end
function BallGameConfig:getMapConfig(lv)
    if not lv then return end
    if not self.mapConfig then
        self.mapConfig = {}
    end
    if not self.mapConfig[lv] then
        self.mapConfig[lv] = {}
        local levelConfig = self:getLevelConfigByLv(lv)
        local xml_name = self.xmlNameParam.ball_game_level or "luaxml_ball_game_level"
        local xmlData = luaXmlController:getGroupByKey(xml_name)
        local beginID = tonumber(levelConfig.spot1)
        local endID = tonumber(levelConfig.spot2)
        for i=beginID,endID do
            local tileConfigR = xmlData[tostring(i)]
            local tileConfig = {type = tileConfigR.type,id = tileConfigR.id,pos = tileConfigR.pos,collision = tileConfigR.collision}
            if tileConfigR.res then
                tileConfig.res = tileConfigR.res
            end
            local temp = string.split(tileConfig.pos,",")
            local tileX = tonumber(temp[1])
            local tileY = tonumber(temp[2])
            local PID = self:getPIDByPos(ccp(tileX,tileY))
            tileConfig.tilePos = ccp(tileX,tileY)
            if tileConfig.type == BallGameConst.TILE.TYPE_1 then
                --地砖
                local random = math.random(1,6)
                tileConfig.tilePic = levelConfig.tilePic and table.concat(levelConfig.tilePic,"_",random) or "ball_game_di_"..random
            end
            
            self.mapConfig[lv][PID] = tileConfig
        end

    end
    return self.mapConfig[lv]
end
function BallGameConfig:getMapResConfigById(id)
    if not id then return end
    if not self.mapResConfig then
       self.mapResConfig = {}
    end
    if not self.mapResConfig[id] then
       local xml_name = self.xmlNameParam.ball_res or "ball_res"
       local xmlData = CCCommonUtilsForLua:getGroupByKey(xml_name)
       for k,v in pairs(xmlData) do
            self.mapResConfig[k] = v
       end
    end
    return self.mapResConfig[id]
end
--行为配置
function BallGameConfig:getActionConfigById(id)
    if not id then return end
    if not self.actionConfig then
        local xml_name = self.xmlNameParam.ball_action or "ball_action"
        self.actionConfig = CCCommonUtilsForLua:getGroupByKey(xml_name)
    end
    return  self.actionConfig[id]
end
function BallGameConfig:getLevelConfigByLv(lv)
    if not lv then return end
    if not self.mapLevelConfig then
       self.mapLevelConfig = {}
    end
    if not self.mapLevelConfig[lv] then
       local xml_name = self.xmlNameParam.ball_main or "ball_main"
       local xmlData = CCCommonUtilsForLua:getGroupByKey(xml_name)
       for k,v in pairs(xmlData) do
            self.mapLevelConfig[v.id] = v
       end
    end
    return self.mapLevelConfig[lv]
end
function BallGameConfig:getNextLevelConfig(levelConfig)
    local nextLv = levelConfig.unlockid
    if nextLv and nextLv ~= "" then
       return self:getLevelConfigByLv(nextLv)
    end
end
--获得关卡解锁描述
function BallGameConfig:getLvUnlockDesc(levelConfig)
    local isUnlock,unlockData = self:getIsLevelUnlock(levelConfig)
    local unlockDesc = ""
    for i,v in ipairs(unlockData) do
        local format = i == #unlockData and "" or "\n"
        unlockDesc= unlockDesc .. v.desc.."\n"
    end
    return unlockDesc
end
--------------------------------------
--关卡解锁-
--------------------------------------
--关卡是否解锁
function BallGameConfig:getIsLevelUnlock(levelConfig)
    local unlockData = {}
    if not levelConfig.unlocktype  then
        return true,unlockData
    end
    local unlockTypes = string.split(levelConfig.unlocktype,"|")
    local paras = string.split(levelConfig.para1,"|") 
    
    local unlockCount = 0
    for i,type in ipairs(unlockTypes) do
        if BallGameFunc["unlockType"..type] then
            local isUnlock,desc =  BallGameFunc["unlockType"..type](self,paras[i])
            table.insert(unlockData,{isUnlock = isUnlock,desc = desc})
            if isUnlock then
                unlockCount = unlockCount + 1
            end
        end
    end
    return unlockCount == #unlockTypes,unlockData
end
--游戏获胜条件
function BallGameConfig:getIsLevelWin(levelConfig)
    if not levelConfig.wintype  then
        return
    end
    local winTypes = string.split(levelConfig.wintype,"|")
    local paras = string.split(levelConfig.para2,"|")
    local winCount = 0
    local winData = {}
    local mapConfig = self:getMapConfig(levelConfig.id)
    for i,type in ipairs(winTypes) do
        if BallGameFunc["winType"..type] then
            local isWin,desc = BallGameFunc["winType"..type](self,mapConfig,paras[i])
            winData[type]= {isWin = isWin,desc = desc,type = type}
            if isWin then
                winCount = winCount + 1
            end
        end
    end
    return winCount == #winTypes,winData
end
--游戏失败条件
function BallGameConfig:getIsLevelFailed(levelConfig,otherPara)
    if not levelConfig.failtype then
        return
    end
    local failedTypes = string.split(levelConfig.failtype,"|")
    local paras = string.split(levelConfig.para3,"|")
    local failedData = {}
    local failedCount = 0
    local mapConfig = self:getMapConfig(levelConfig.id)
    for i,type in ipairs(failedTypes) do
        if BallGameFunc["failedType"..type] then
            local other = otherPara and otherPara[type] or 0
            local isFailed,desc =  BallGameFunc["failedType"..type](self,mapConfig,paras[i],other) 
           
            failedData[type] = {isFailed = isFailed,desc = desc,type = type,para = paras[i]}
            if isFailed then
                failedCount = failedCount + 1
            end
        end
    end
    return failedCount == #failedTypes,failedData
end
function BallGameConfig:getPlayerBegin(lv)
    local levelConfig = self:getLevelConfigByLv(lv)
    local begin = string.split(levelConfig.begin,",")
    local tileX = tonumber(begin[1])
    local tileY = tonumber(begin[2])
    local direct = tonumber(begin[3])
    return ccp(tileX,tileY),direct
end
--重置地图数据
function BallGameConfig:resetMapConfigByLv(lv)
   if  self.mapConfig and  self.mapConfig[lv] then
    self.mapConfig[lv] = nil
   end
end
function BallGameConfig:setMapValue( config,key,value)
    if  value ~= config[key] then
        config[key] = value
    end
end
return BallGameConfig
