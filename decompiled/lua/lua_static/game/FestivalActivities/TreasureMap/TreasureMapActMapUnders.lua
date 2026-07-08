local TreasureMapActMapUnders = class("TreasureMapActMapUnders", function (  )
    return cc.Layer:create()
end)

function TreasureMapActMapUnders:ctor(cityInfo)
    dump("TreasureMapActMapUnders--ctor-----")
      local dataMap = cityInfo:call("getLuaMap")
      if dataMap == nil then
              --dump("dataMap----- nil-----")
          return nil
       end
    dump(dataMap,"dataMap-----")


    CCLoadSprite:call("loadDynamicResourceByName", "TreasureMap_face")
    local node = cc.Node:create()
    self:addChild(node)
    local isPicture = true
    local  animationData = {}
    local pointType = cityInfo:getProperty("luaType")
     dump(pointType,"pointType-----")
    if pointType == WorldCityType.treasureMap_special then
          local monsterStr = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "treasure_monster", "k1") ,"|")
          if #monsterStr > 0 then
              for i,v in ipairs(monsterStr) do
                 local data = string.split(v,";")
                 if #data > 5 then
                    if data[1] == dataMap.monster then
                      animationData = data
                      break
                    end
                 end
              end
          end

          if next(animationData) then

               local dpath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
               local json = dpath .. animationData[2]
               local atlas = dpath .. animationData[3]

             
              if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
                  local animationObj = IFSkeletonAnimation:call("create", json, atlas)
                  if animationObj then 
                      --animationObj:setToSetupPose()
                      animationObj:setAnimation(0, animationData[4], true)   
                      local pos = string.split(animationData[5],",") 
                      if #pos > 1 then
                         animationObj:setPosition(cc.p(tonumber(pos[1]),tonumber(pos[2])))
                      end
                      if animationData[6] then
                        animationObj:setScale(tonumber(animationData[6]))
                      end
                     
                      node:addChild(animationObj)
                      isPicture = false
                  end          

              end

          end

       
   
   end
   if isPicture == true then
        local spr = CCLoadSprite:createSprite("927.png")
        node:addChild(spr)
        
        local build = AAreaBuildCCB:call("create")
        build:call("setCCBName", "WordBuild_treasure")
        --build:setPosition(cc.p(-20, 30))
        build:setTag(952)
        build:setScaleY(0.9)
        node:addChild(build)
       
   end

    

    self.lbTime = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    self.lbTime:setColor(cc.c3b(242, 237, 222))
    self.lbTime:setAnchorPoint(cc.p(0.5, 0.5))
    node:addChild(self.lbTime)
    self.lbTime:setPosition(0, -50)

    self.leftTime = math.max(tonumber(dataMap.endTime)/1000 - getTimeStamp(),0)
   -- dump( self.leftTime,"self.leftTime ------")

    self.tiameDesc = tonumber(dataMap.state) ==  0 and getLang("670079") or getLang("670114")

   self.controller =  require("game.FestivalActivities.TreasureMap.TreasureMapActCtr").getInstance()

    --self:refreshState()
end


function TreasureMapActMapUnders:refreshState()

    

     if self.entry1 then
      self:getScheduler():unscheduleScriptEntry(self.entry1)
      self.entry1 = nil
     end

    if  self.leftTime >0 then
        
        
         self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
                self:onUpdateTime(dt)
           end, 1, false))
          self:onUpdateTime(0)
    end
   
end



function TreasureMapActMapUnders:onUpdateTime(dt)
    if    self.leftTime> 0 then
          self.leftTime =    self.leftTime - dt
          
          self.lbTime:setString( self.tiameDesc .. ":"..CC_SECTOA(self.leftTime))       
        
         
    else
          self.leftTime = 0
         self:getScheduler():unscheduleScriptEntry(self.entry1)
         self.entry1 = nil

          self.lbTime:setString("")         
        

    end
end

function TreasureMapActMapUnders:onEnter()
 
    --registerScriptObserver(self, self.refreshState, "FestivalActBalloonWarNode_refresh")
end
function TreasureMapActMapUnders:onExit( ... )
   
     
    --unregisterScriptObserver(self, "FestivalActBalloonWarNode_refresh")
     if self.entry1 then
        
       self:getScheduler():unscheduleScriptEntry(self.entry1)
       self.entry1 = nil
     end
    
end


function addTreasureMapActMapUnders( index )

    if not CCCommonUtilsForLua:isFunOpenByKey("night_market") then
          return nil
    end
    
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end


    local dataMap = cityInfo:call("getLuaMap")
      if dataMap == nil then
              --dump("dataMap----- nil-----")
          return nil
       end
    local pointType = cityInfo:getProperty("luaType")

    if pointType ~= WorldCityType.treasureMap and pointType ~= WorldCityType.treasureMap_special then 
        dump(cityInfo:getProperty("luaType"),"addTreasureMapActMapUnders is ")       
        return nil
    end
    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
    local under = TreasureMapActMapUnders.new(cityInfo )
    under:setTag(index)
   -- Dprint("pos------",pos.x,pos.y)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)   

     -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBgPic = "name_bg.png"
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(cc.p(0, -100))
        nameBg:setScaleX(1.2)
        under:addChild(nameBg)

        local nameStr = dataMap.name..getLang("670485")
        local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - 100)
        ret:addObject(nameLabel)
    end 
    return ret
end

return TreasureMapActMapUnders
