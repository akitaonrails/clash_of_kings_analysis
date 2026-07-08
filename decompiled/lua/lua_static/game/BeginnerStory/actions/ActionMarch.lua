--[[********************************************************************************************
 ***                                      COK - 新手村                                        ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           出征行为                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]
local ActionMarch = class("ActionMarch")

--[[********************************************************************************************
 * do -- 执行                                                                                   *
 *                                                                                             *
 * PARMA:                                                                                      *
 *    type = 1, 出征行为，param 为目标点index                                                     *
 *                                                                                             *
 *=============================================================================================]]
function ActionMarch:Do(param)
    if self.marchTag == nil then 
        self.marchTag = WorldController:call("getMarchTag")
    end

    local selfCityIndex = WorldController:call("getInstance"):call("getSelfCityIndex")

    local targetIndexNum = tonumber(param)
    BeginnerStoryMgr:AddMarchQueue(targetIndexNum%57, math.floor(targetIndexNum/57), 5)

    local sPoint = WorldController:call("getPointByIndex", selfCityIndex)
    local dPoint = WorldController:call("getPointByIndex", tonumber(param))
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

    local targetInfo = WorldController:call("getCityInfoByIndex", tonumber(param))
    self.buildingId = targetInfo:getProperty("guideBuildingId")

    local world = WorldMapView:call("instance")
    local layer = world:call("getRoadNode")
    local go_direction, go_flipX = utils.getSoldierDirectionByPos(src, dst)
    local armyList = FictitiousMarchArmy:call("create",false,false,go_direction.."_", go_flipX)         
    tolua.cast(armyList, "cc.Node")
    armyList:setScale(0.75)
    armyList:setPosition(src)
    layer:addChild(armyList)
    self.army = armyList

    local move_to = cc.MoveTo:create(3, dst)
    local callFunc = cc.CallFunc:create(function ( ... )
        tolua.cast(self.army, "FictitiousMarchArmy")
        self.army:call("armyAttackAndDisappear", 2)
    end)
    armyList:runAction(cc.Sequence:create(move_to, callFunc))

    self.sec = 0
    self.entry = scheduleLuaScriptFunc(self, self.updateSec) 
end

function ActionMarch:updateSec()
    if self.sec >= 5 then 
        unscheduleLuaScriptFunc(self.entry)
        self:doEnd()
    end
    self.sec = self.sec + 1
end

function ActionMarch:doEnd()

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

return ActionMarch