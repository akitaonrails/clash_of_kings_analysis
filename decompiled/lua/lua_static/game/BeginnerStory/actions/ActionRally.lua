--[[********************************************************************************************
 ***                                      COK - 新手村                                        ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           集结行为                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]
local ActionRally = class("ActionRally")

--[[********************************************************************************************
 * do -- 执行                                                                                   *
 *                                                                                             *
 * PARMA:                                                                                      *
 *    type = 7, 集结行为，param 为目标点index                                                     *
 *                                                                                             *
 *=============================================================================================]]
 function ActionRally:Do(param)
    self.targetIndex = tonumber(param)
    self.marchTags = {}
    
    CCSafeNotificationCenter:postNotification("Msg_Refresh_NewGuide_Queue_rally")

    local selfCityIndex = WorldController:call("getInstance"):call("getSelfCityIndex")
    local dPoint = WorldController:call("getPointByIndex", selfCityIndex)

    local timeConfig = BeginnerStoryMgr:getDataConfigByType("mass")[1]
    self.sec = tonumber(timeConfig.Mass_time)

    self.oneArmys = {}

    local srcIndexs = BeginnerStoryMgr:getDataConfigByType("npc_pos")
    for _, v in pairs(srcIndexs) do
        local marchTag = WorldController:call("getMarchTag")
        table.insert( self.marchTags, marchTag )

        local sPoint = WorldController:call("getPointByIndex", tonumber(v.index))
        local src = WorldController:call("getViewPointByTilePoint", sPoint)
        local dst = WorldController:call("getViewPointByTilePoint", dPoint)
        
        local marchLine = WorldMapView:call("getMarchLineByTag", marchTag)
        if not marchLine then 
            marchLine = CCLineBatchedSprite:call("createForLua", "foot64_ob.png", src, dst, 40, 10)
            marchLine:setColor(cc.c3b(255, 127, 0))
            marchLine:setTag(marchTag)
            WorldMapView:call("addMarchLine", marchLine)
        else
            marchLine:call("updateStartAndEnd", src, dst)
        end

        local world = WorldMapView:call("instance")
        local layer = world:call("getRoadNode")
        local go_direction, go_flipX = utils.getSoldierDirectionByPos(src, dst)
        local armyList = FictitiousMarchArmy:call("create",false,false,go_direction.."_", go_flipX)         
        tolua.cast(armyList, "cc.Node")
        armyList:setScale(0.75)
        armyList:setPosition(src)
        layer:addChild(armyList)
        
        local move_to = cc.MoveTo:create(self.sec, dst)
        -- local callFunc = cc.CallFunc:create(function ( ... )
        --     armyList:stopAllActions()
        --     armyList:removeFromParent()
        -- end)
        armyList:runAction(cc.Sequence:create(move_to))
        table.insert(self.oneArmys, armyList)
    end


    local targetInfo = WorldController:call("getCityInfoByIndex", tonumber(param))
    self.buildingId = targetInfo:getProperty("guideBuildingId")

    self.entry = scheduleLuaScriptFunc(self, self.updateMass)

    LuaScriptGuideController:getInstance():push("Msg_NewGuide_Mass")
end

function ActionRally:updateMass()
    if self.sec < 0 then 
        unscheduleLuaScriptFunc(self.entry)
        for _,v in ipairs(self.oneArmys) do
            v:stopAllActions()
            v:removeFromParent()
        end
        self:doMarchBoss()
    end
    self.sec = self.sec - 1
end

function ActionRally:doMarchBoss()
    local world = WorldMapView:call("instance")
    if not world then return end
    local drawRoadNode = world:call("getDrawRoadNode")
    if drawRoadNode then
        for _, v in pairs(self.marchTags) do
            drawRoadNode:removeChildByTag( v )
        end
    end

    self.marchTag = WorldController:call("getMarchTag")
    local selfCityIndex = WorldController:call("getInstance"):call("getSelfCityIndex")
    local sPoint = WorldController:call("getPointByIndex", selfCityIndex)
    local dPoint = WorldController:call("getPointByIndex", self.targetIndex)
    local src = WorldController:call("getViewPointByTilePoint", sPoint)
    local dst = WorldController:call("getViewPointByTilePoint", dPoint)

    local marchLine = WorldMapView:call("getMarchLineByTag", self.marchTag)
    if not marchLine then 
        marchLine = CCLineBatchedSprite:call("createForLua", "foot64_ob.png", src, dst, 40, 10)
        marchLine:setColor(cc.c3b(255, 127, 0))
        marchLine:setTag(self.marchTag)
        WorldMapView:call("addMarchLine", marchLine)
    else
        marchLine:call("updateStartAndEnd", src, dst)
    end
    local timeConfig = BeginnerStoryMgr:getDataConfigByType("mass")[1]

    local world = WorldMapView:call("instance")
    local layer = world:call("getRoadNode")
    local go_direction, go_flipX = utils.getSoldierDirectionByPos(src, dst)
    local armyList = FictitiousMarchArmy:call("create",false,false,go_direction.."_", go_flipX)         
    tolua.cast(armyList, "cc.Node")
    armyList:setScale(0.75)
    armyList:setPosition(src)
    layer:addChild(armyList)
    self.army = armyList

    local move_to = cc.MoveTo:create(tonumber(timeConfig.Attack_time)-2, dst)
    local callFunc = cc.CallFunc:create(function ( ... )
        tolua.cast(self.army, "FictitiousMarchArmy")
        self.army:call("armyAttackAndDisappear", 2)
    end)
    armyList:runAction(cc.Sequence:create(move_to, callFunc))

    self.sec = tonumber(timeConfig.Attack_time)
    self.entry = scheduleLuaScriptFunc(self, self.updateSec)
    LuaScriptGuideController:getInstance():push("Msg_NewGuide_FinalBattle")
end


function ActionRally:updateSec()
    if self.sec < 0 then 
        unscheduleLuaScriptFunc(self.entry)
        self:doEnd()
    end
    self.sec = self.sec - 1
end

function ActionRally:doEnd()
    local world = WorldMapView:call("instance")
    if not world then return end

    local drawRoadNode = world:call("getDrawRoadNode")
    if drawRoadNode then
        drawRoadNode:removeChildByTag( self.marchTag )
    end
    self.marchTag = nil

    -- if self.army ~= nil then 
    --     self.army:stopAllActions()
    --     self.army:removeFromParent()
    --     self.army = nil
    -- end

    BeginnerStoryMgr:DoActionComplate(self.buildingId)
end

return ActionRally