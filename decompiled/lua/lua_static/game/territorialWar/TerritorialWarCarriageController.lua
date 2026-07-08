--[[********************************************************************************************
 ***                                        COK - 领土战                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                            马车控制器                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local TerritorialWarCarriageController = class("TerritorialWarCarriageController")

 --[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCarriageController:ctor()
    self.infos = {}
end

 --[[********************************************************************************************
 * tryStartSchedule -- 尝试 开始倒计时                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCarriageController:tryStartSchedule()
    if self.entry == nil and table.isNilOrEmpty(self.infos) == false then
        self:schedule()
    end
end

 --[[********************************************************************************************
 * tryStopSchedule -- 尝试 关闭倒计时                                                            *
 *                                                                                             *
 *=============================================================================================]]
function TerritorialWarCarriageController:tryStopSchedule()
    if self.entry ~= nil then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

--[[********************************************************************************************
* schedule -- 开始倒计时                                                                        *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:schedule()
   local function update(dt) self:update(dt) end 
   self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0, false)
end

--[[********************************************************************************************
* getAllStationLists -- 获取所有站点列表信息                                                      *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:getAllStationLists()
    return self.infos
end

--[[********************************************************************************************
* updateInfoWithRouteChange -- 马车线路变更                                                      *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:updateInfoWithRouteChange(data)
    local sceneId = SceneController:call("getCurrentSceneId")
    if sceneId ~= SCENE_ID_WORLD then
        return;
    end
    if data == nil or self.infos == nil then 
        return 
    end
    for _, v in pairs(data.allCarriageInfo) do
        if self.infos[v.uuid] then 
            self.infos[v.uuid].allStationList = v.allStationList
        end
    end

    CCSafeNotificationCenter:postNotification("TerritorialWarInfoWithRouteChange")
    CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_UPDATE_CARR_DATA_FOR_MINIMAP")
end

--[[********************************************************************************************
* rmAllCarriage -- 移除所有的马车                                                                *
*                  将所有马车数据 和 node节点 删除                                                *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:rmAllCarriage()
    if self.carrPool == nil then 
        self.carrPool = {}
    end
    for key, v in pairs(self.carrPool) do
        if tolua.isnull(v) == false and v:getParent() ~= nil then 
            v:removeFromParent()
        end
    end
    self.carrPool = {}
end

--[[********************************************************************************************
* updateInfo -- 更新马车数据                                                                     *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:updateInfo(data)
    local sceneId = SceneController:call("getCurrentSceneId")
    if sceneId ~= SCENE_ID_WORLD then
        return;
    end
    
    if data == nil then return end
    for _, v in pairs(self.infos) do
        if v.marchTag ~= nil then 
            self:rmMarch(v.marchTag)
            self:rmAllCarriage()
        end
    end
    self.infos = {}
    for _, v in pairs(data.allCarriageInfo) do
        if v.status ~= "3" and v.status ~= "0" then 
            local carr           = {}
            carr.uuid            = v.uuid
            carr.goodsNum        = tonumber(v.goodsNum)
            carr.isBig           = v.isBig == "1"
            carr.startTime       = tonumber(v.startTime)/1000
            carr.arrivalTime     = tonumber(v.arrivalTime)/1000
            carr.pointId         = tonumber(v.pointId)
            carr.nextPoint       = tonumber(v.nextPoint)
            carr.status          = tonumber(v.status) --0 初始 1 行进 2 到站停留 3 到终点站
            carr.nextBuildingId  = v.nextBuildingId
            carr.allStationList  = v.allStationList
            self.infos[ v.uuid ] = carr
        else
            self:rmCarriage( tonumber(v.uuid) )
        end
    end
    self:tryStopSchedule()
    self:tryStartSchedule()

    CCSafeNotificationCenter:postNotification("MSG_TERRITORIALWAR_UPDATE_CARR_DATA_FOR_MINIMAP")
end

--[[********************************************************************************************
* update -- update                                                                             *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:update(dt)
    local sceneId = SceneController:call("getCurrentSceneId")
    if sceneId ~= SCENE_ID_WORLD then
        self:clean()
        return;
    end
    
    for _, v in pairs(self.infos) do
        if v.marchTag == nil then 
            v.marchTag = WorldController:call("getMarchTag")
        end
        local srcPoint = WorldController:call("getPointByIndex", v.pointId)
        local src = WorldController:call("getViewPointByTilePoint", srcPoint)
        src.y = src.y + 192 --128*1.5

        local endPoint = WorldController:call("getPointByIndex", v.nextPoint)
        local dst = WorldController:call("getViewPointByTilePoint", endPoint)
        dst.y = dst.y + 192 --128*1.5

        self:refreshMarchLine(src, dst, v.marchTag)

        local carrPos = dst
        if v.status == 1 then 
            if v.curDt == nil then 
                local now = getTimeStamp()
                v.curDt = now - v.startTime
                v.totDt = v.arrivalTime - v.startTime
                if v.curDt > v.totDt then 
                    v.curDt = v.totDt
                end
            end
            if v.curDt > v.totDt then 
                v.curDt = v.totDt
            end
            local s  = v.curDt / v.totDt
            v.curDt  = v.curDt + dt
            local nx = (dst.x - src.x)*s + src.x
            local ny = (dst.y - src.y)*s + src.y
            carrPos  = cc.p(nx, ny)
        end
        
        local dir      = self:getAngle(src.x, src.y, dst.x, dst.y)
        local moveTime = v.arrivalTime-v.startTime
        local srcPos   = src
        local dstPos   = dst

        --判断马车是否刚创建的
        local isNewCreated = false
        local stationIds   = string.split(v.allStationList, ";")
        local timeDiff     = math.abs( getTimeStamp() - v.startTime )
        if stationIds[2] == v.nextBuildingId and timeDiff < 3 then 
            isNewCreated  = true
        end

        self:refreshCarriage(carrPos, v.isBig, v.uuid, dir, moveTime, srcPos, dstPos, v, isNewCreated)
    end
end

--[[********************************************************************************************
* refreshCarriage -- 刷新马车位置                                                                *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:refreshCarriage(pos, isBig, tag, dir, moveTime, srcPos, dstPos, v, isNewCreated)
    if self.carrNode == nil then 
        self.carrPool      = {}
        self.carrDirPool   = {}
        local mapMarchNode =  WorldMapView:call("getMapMarchNode")
        self.carrNode      = cc.Node:create()
        mapMarchNode:addChild(self.carrNode)
    end

    if self.carrPool[tag] == nil then 
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local json     = rootPath .. "twmache.json"
	    local atlas    = rootPath .. "sk_twmache.atlas"
        
        if isBig then 
            json  = rootPath .. "twbigmache.json"
            atlas = rootPath .. "sk_twbigmache.atlas"
        end
        local aniName   = string.format("walk_%d", dir)
        local marchNode = IFAvatarMarchSkNode:call("createWithJsonAndAtlas", json, atlas, aniName, "", "", "")
        if marchNode then
            local scaleValue = CCCommonUtilsForLua:getPropByIdGroup("data_config","territorialWar","k5")
            marchNode:setScale(tonumber(scaleValue))
            self.carrPool[tag] = marchNode
            marchNode:setTag(tag)
            WorldMapView:call("addAvatarMarchNodeToBatch", marchNode)
        end

        self.carrDirPool[tag] = dir

        --如果是新马车，则播放出生特效
        if isNewCreated then 
            local csJson  = "machuansong.json"
            local csAtlas = "sk_machuansong.atlas"
            local _animationObj = utils.createSpineAnimation(csAtlas, csJson)
            if _animationObj then
                self.carrPool[tag]:addChild( _animationObj )
                _animationObj:setAnimation(0, "animation", false)
                local animtime = _animationObj:call("getAnimationDuration", "animation")
                _animationObj:runAction(utils.getDelayAction(animtime, function (  )
                    _animationObj:removeFromParent()
                end))
            end
        end

    end

    if self.carrPool[tag] and tolua.isnull(self.carrPool[tag]) == false then 
        self.carrPool[tag]:setPosition(pos)
        if self.carrDirPool[tag] ~= dir then 
            self.carrDirPool[tag] = dir
            local animationObj    = self.carrPool[tag]:call("getAnimationObj")
            local aniName         = string.format("walk_%d", dir)
            animationObj:setAnimation(0, aniName, true)
        end
    end
end

--[[********************************************************************************************
* rmCarriage -- 删除马车                                                                        *
*                                                                                             *
* PARAM:                                                                                      *
*       tag 马车的tag                                                                          *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:rmCarriage(tag)
    if self.carrNode ~= nil and self.carrPool[tag] ~= nil then 
        local world = WorldMapView:call("instance")
        world:call("eraseAvatarMarchNode", tag)
        self.carrPool[tag] = nil
    end
end

--[[********************************************************************************************
* refreshMarchLine -- 刷新马车的行军线                                                           *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:refreshMarchLine(src, dst, tag)
    local marchLine = WorldMapView:call("getMarchLineByTag", tag)
    if not marchLine then 
        marchLine = CCLineBatchedSprite:call("createForLua", "camel64.png", src, dst, 40, 10)
        marchLine:setColor(cc.c3b(255, 127, 0))
        marchLine:setTag(tag)
        WorldMapView:call("addMarchLine", marchLine)
    else
        marchLine:call("updateStartAndEnd", src, dst)
    end
    return marchLine
end

--[[********************************************************************************************
* rmMarch -- 删除马车的行军线                                                                    *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:rmMarch(tag)
    local world = WorldMapView:call("instance")
    if not world then return end

    local drawRoadNode = world:call("getDrawRoadNode")
    if drawRoadNode then
        drawRoadNode:removeChildByTag( tag )
    end
end

--[[********************************************************************************************
* clean -- 清除，暂停计时器，删除所有马车 和 马车行军线，数据全部清空                                   *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:clean()
    self:tryStopSchedule()
    if self.carrNode ~= nil then 
        if not tolua.isnull(self) then 
            self.carrNode:removeAllChildren()
            self.carrNode:removeFromParent()
        end
        self.carrNode = nil
        self.carrPool = nil
    end
end

--[[********************************************************************************************
* getAngle -- 计算方向值                                                                        *
*                                                                                             *
* PARAM:                                                                                      *
*      xFrom 起点x                                                                             *
*      yFrom 起点y                                                                             *
*      xTo   终点x                                                                             *
*      yTo   终点y                                                                             *
*                                                                                             *
*=============================================================================================]]
function TerritorialWarCarriageController:getAngle( xFrom, yFrom, xTo, yTo )
	local angle        = math.atan2( yTo - yFrom, xTo - xFrom )* 180 / math.pi 
	local direction    = math.mod( angle + 360, 360 )
    local directionStr = 0;
    angle              = 360 / 16;
    if( (direction >= 360 - angle and direction <= 360) or (direction >= 0 and direction <= angle) ) then
        directionStr = 4; -- 向东
    elseif(direction > angle and direction <= 90 - angle) then
        directionStr = 5; -- 向东北
    elseif(direction > 90 - angle and direction <= 90 + angle) then
        directionStr = 6; -- 向北
    elseif(direction > 90 + angle and direction <= 180 - angle) then
        directionStr = 7; -- 向西北
    elseif(direction > 180 - angle and direction <= 180 + angle) then
        directionStr = 0; -- 向西行军
    elseif(direction > 180 + angle and direction <= 270 - angle) then
        directionStr = 1; -- 向西南
    elseif(direction > 270 - angle and direction <= 270 + angle) then
        directionStr = 2; -- 向南
    elseif(direction > 270 + angle and direction <= 360 - angle) then
        directionStr = 3; -- 向东南
    end
    return directionStr; 
end

return TerritorialWarCarriageController