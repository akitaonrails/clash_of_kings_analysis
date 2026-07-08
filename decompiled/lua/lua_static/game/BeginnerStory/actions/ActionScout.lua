--[[********************************************************************************************
 ***                                      COK - 新手村                                        ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           侦查行为                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]
local ActionScout = class("ActionScout")

--[[********************************************************************************************
 * do -- 执行                                                                                   *
 *                                                                                             *
 * PARMA:                                                                                      *
 *    type = 2, 侦查行为，param 为目标点index                                                     *
 *                                                                                             *
 *=============================================================================================]]
function ActionScout:Do(param)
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
    local move_to = cc.MoveTo:create(5, dst)
    armyList:runAction(cc.Sequence:create(move_to))
    self.army = armyList

    self.sec = 0
    self.entry = scheduleLuaScriptFunc(self, self.updateSec)
end

function ActionScout:updateSec()
    if self.sec >= 5 then 
        unscheduleLuaScriptFunc(self.entry)
        self:doEnd()
    end
    self.sec = self.sec + 1
end

function ActionScout:doEnd()

    local world = WorldMapView:call("instance")
    if not world then return end

    local drawRoadNode = world:call("getDrawRoadNode")
    if drawRoadNode then
        drawRoadNode:removeChildByTag( self.marchTag )
    end
    self.marchTag = nil

    if self.army ~= nil then 
        self.army:stopAllActions()
        self.army:removeFromParent()
        self.army = nil
    end
    
    BeginnerStoryMgr:DoActionComplate(self.buildingId)
end

return ActionScout