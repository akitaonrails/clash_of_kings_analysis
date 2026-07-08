local SBFStrongPointAddUnders = class("SBFStrongPointAddUnders", cc.Layer)

local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

function SBFStrongPointAddUnders:create(index, luaMap)
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")	
    local view = SBFStrongPointAddUnders.new()
    utils.getExtendClass( "Template_ui" ):create(view,"SkyBuildUnders.ccbi", 0, nil, true)
    if view:initNode(index, luaMap) then 
        return view 
    end
end

function SBFStrongPointAddUnders:ctor()
    registerNodeEventHandler(self)
end
function SBFStrongPointAddUnders:initNode(index,luaMap)
       
    local pic = "sky_tower.png"
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(pic)
    if frame then
        self.ui.m_nodeCity:removeAllChildren()
        local icon = cc.Sprite:createWithSpriteFrame(frame)
        icon:setScale(0.8)
        icon:setPosition(ccp(0,160))
        self.ui.m_nodeCity:addChild(icon)
    end
    
    self.ui.m_progressNode:setVisible(false)
    
    self.cityIndex = index
    self.luaMap = luaMap
    
    self.cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == self.cityInfo then
        return false
    end

    local state = SkyBattlefieldController:getBuildState(luaMap)
    local name = getLang("52661126")..state
    self.ui.m_lblCityName:setString(name)
    
    self.ui.m_progressNode:setPosition( ccp(0,-195))
    self.ui.m_sprBgName:setPosition(ccp(0,-236))
    
    if self.luaMap.sky_can_fight == "0" or tonumber(self.luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.destroy then 
        local project = SkyBattlefieldController:addProtect(ccp(0,220),9990)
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
        end 
    end 
   

 
    
    self.count = 0
    
    if  tonumber(self.luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.Occupying then 
        local curTime =  getTimeStamp()
        self.endTime = tonumber(luaMap.skyoet) - curTime
    else 
        self.endTime = 0
    end 

    return true 
end 

function SBFStrongPointAddUnders:updateIcon()
    
    if   (not self.icon1) and (not self.icon2) then 
        self.icon1,self.icon2 =   SkyBattlefieldController:getTmpBuildCampId(self.luaMap)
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

function SBFStrongPointAddUnders:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end
    
    local isInWorld = WorldController:call("getInstance"):getProperty("isInWorld")
    if not isInWorld then 
        return 
    end
   
    if self.cityIndex ~= tonumber(data.point) then 
        return 
    end 

    if self.luaMap.sky_can_fight == "1" then 
        self.ui.m_progressNode:setVisible(true)
        local scale = tonumber(data.cityDef)  / tonumber(data.cityDefMax) 
        self.ui.m_progress:setScaleX(scale)
        self.ui.m_progressLbl:setString( data.cityDef .." / "..data.cityDefMax)
        if tonumber(data.cityDef) == 0 then
            self.ui.m_sprProtec:setVisible(true)
        end
    end 

 end 


function SBFStrongPointAddUnders:onEnter()

    self:closeSchedule()
   
    if not self.v_scheduleId and self.endTime > 0 then
        self.timeNode:setVisible(true)
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        self:updateTime()
    end

    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function SBFStrongPointAddUnders:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    self:stopAllActions()
    self:closeSchedule()
end

function addSBFStrongPointAddUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SKYBATTLEFIELD_STRONGPOINT then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")
    -- dump(luaMap, "addSBFStrongPointAddUnders")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SBFStrongPointAddUnders:create(index,luaMap )
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)


    return ret
end


function SBFStrongPointAddUnders:updateTime()
     
    self.endTime = self.endTime  - 1
    
    if self.endTime >= 0 then 
        self.m_timeLabel:setString(CC_SECTOA(self.endTime))
    else 
        
        self.timeNode:setVisible(false)
        self:closeSchedule()
    end 
    
    self:updateIcon()
end 

function SBFStrongPointAddUnders:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end


return SBFStrongPointAddUnders