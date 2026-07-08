local SBFEStationAddUnders = class("SBFEStationAddUnders", cc.Layer)

local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

function SBFEStationAddUnders:ctor(cityInfo,luaMap )

    registerNodeEventHandler(self)
    
    self.luaMap =  luaMap
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("sky_taxStation.png")
    if frame then
        local icon = cc.Sprite:createWithSpriteFrame(frame)
        icon:setScale(0.8)
        icon:setPosition(ccp(0,200))
        self:addChild(icon)
    end

  
  --  self:addChild(self.timeNode)
    

    if  tonumber(luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.Occupying then 
        local curTime =  getTimeStamp()
        self.endTime = tonumber(luaMap.skyoet) - curTime
    else 
        self.endTime = 0
    end
    
    if luaMap.sky_can_fight == "0" then 
        local project = SkyBattlefieldController:addProtect(ccp(0,350),9990)
        project:setScale(1.5)
        self:addChild(project)  
    else 
        
        self.mCampId = SkyBattlefieldController:getBuildCampId(luaMap)

        self.mBubble , self.iconArr  = SkyBattlefieldController:getCampBubble(self.mCampId,ccp(0,400),callBack)
        if self.mBubble then 
            self:addChild(self.mBubble)

            self.timeNode,self.m_timeLabel=  SkyBattlefieldController:createCountdownNode()
            self.timeNode:setPosition(ccp(0,100))
            self.timeNode:setVisible(false)
            self.mBubble:addChild(self.timeNode)
            self.mBubble:setVisible(self.mCampId ~= -1)
            
        end 

        
        
    end 

    self.count = 0
end



function addSBFEStationAddUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SKYBATTLEFIELD_TAX_STATION then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")
    -- dump(luaMap, "addSBFEStationAddUnders")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SBFEStationAddUnders.new(cityInfo,luaMap )
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBgPic = "name_bg.png"
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(cc.p(0, -50))
        nameBg:setScaleX(1.2)
        under:addChild(nameBg)

        local index = atoi(luaMap.index)
        local state = SkyBattlefieldController:getBuildState(luaMap)
        local name = getLang("52661124")..state
        -- local nameStr = getLang("650179", luaMap.htname)
        local nameLabel = cc.Label:createWithSystemFont(name, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - 50)
        ret:addObject(nameLabel)
    end

    return ret
end



function SBFEStationAddUnders:onEnter()
    self:closeSchedule()
 --   if not self.v_scheduleId and self.endTime > getTimeStamp() then
    if not self.v_scheduleId and self.endTime > 0 then
        self.timeNode:setVisible(true)
		self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
		self:updateTime()
    end
end 


function SBFEStationAddUnders:updateIcon()
    
    if   (not self.icon1) and (not self.icon2) then 
        self.icon1,self.icon2 =   SkyBattlefieldController:getTmpBuildCampId(self.luaMap)
        self.mBubble:setVisible(true)
    end 
    self.count = self.count  + 1
    if self.endTime > 0 then 
        local  isView = (self.count%2 == 0)

        if self.icon1 ~= "-1" then 
            self.iconArr[tostring(self.icon1)]:setVisible(isView)
        end 
        
        if self.icon2 ~= "-1" then 
            self.iconArr[tostring(self.icon2)]:setVisible(not isView)
        end 
        
    else 
        self.mCampId = SkyBattlefieldController:getBuildCampId(self.luaMap)
        local  faceId = SkyBattlefieldController:getFaceId(self.mCampId)
        if self.icon1 ~= "-1" then 
            self.iconArr[self.icon1]:setVisible(false)
        end 

        if self.icon2 ~= "-1" then 
            self.iconArr[self.icon2]:setVisible(false)
        end 
      
        if self.iconArr[tostring(faceId)] then 
            self.iconArr[tostring(faceId)]:setVisible(true)
        end 
      
    end  
end 
function SBFEStationAddUnders:updateTime()
     
    self.endTime = self.endTime  - 1
    
    if self.endTime > 0 then 
        
        self.m_timeLabel:setString(CC_SECTOA(self.endTime))

        
    else 
        self.timeNode:setVisible(false)
        self:closeSchedule()
       
    end 

    self:updateIcon()
    
end 

function SBFEStationAddUnders:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function SBFEStationAddUnders:onExit()
    self:stopAllActions()
    self:closeSchedule()
end 
return SBFEStationAddUnders