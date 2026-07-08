--[[********************************************************************************************
 ***                                      COK - 新手村                                        ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           资源田运输                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]
 local ActionTranp = class("ActionTranp")

 --[[********************************************************************************************
  * do -- 执行                                                                                   *
  *                                                                                             *
  * PARMA:                                                                                      *
  *    type = 6, 资源田运输，param.src 为起始点index      param.dst 为目标点index                    *
  *                                                                                             *
  *=============================================================================================]]
 function ActionTranp:Do(param)
     if self.marchTag == nil then 
         self.marchTag = WorldController:call("getMarchTag")
     end
 
    --  local targetIndexNum = tonumber(param)
    --  BeginnerStoryMgr:AddMarchQueue(targetIndexNum%57, math.floor(targetIndexNum/57), 5)

     local sPoint = WorldController:call("getPointByIndex", tonumber(param.src))
     local dPoint = WorldController:call("getPointByIndex", tonumber(param.dst))
     local src = WorldController:call("getViewPointByTilePoint", sPoint)
     local dst = WorldController:call("getViewPointByTilePoint", dPoint)
 
     local marchLine = WorldMapView:call("getMarchLineByTag", self.marchTag)
     if not marchLine then 
         marchLine = CCLineBatchedSprite:call("createForLua", "apm_foot64.png", src, dst, 40, 10)
        --  marchLine:setColor(cc.c3b(255, 255, 255))
         marchLine:setTag(self.marchTag)
         WorldMapView:call("addMarchLine", marchLine)
     else
         marchLine:call("updateStartAndEnd", src, dst)
     end
 
     local targetInfo = WorldController:call("getCityInfoByIndex", tonumber(param))
     self.buildingId = targetInfo:getProperty("guideBuildingId")
 
    --  self.sec = 0
    --  self.entry = scheduleLuaScriptFunc(self, self.updateSec)
    self:doEnd()
 end
 
 function ActionTranp:updateSec()
     if self.sec >= 5 then 
         unscheduleLuaScriptFunc(self.entry)
         self:doEnd()
     end
     self.sec = self.sec + 1
 end
 
 function ActionTranp:doEnd()
 
    --  local world = WorldMapView:call("instance")
    --  if not world then return end
 
    --  local drawRoadNode = world:call("getDrawRoadNode")
    --  if drawRoadNode then
    --      drawRoadNode:removeChildByTag( self.marchTag )
    --  end
    --  self.marchTag = nil
 
     BeginnerStoryMgr:DoActionComplate(self.buildingId)
 end
 
 return ActionTranp