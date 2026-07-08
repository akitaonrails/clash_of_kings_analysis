local SBFMechanicalCampUnders = class("SBFMechanicalCampUnders", cc.Layer)

local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

function SBFMechanicalCampUnders:create(index, luaMap)

    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build1_face")	
    local view = SBFMechanicalCampUnders.new()
    utils.getExtendClass( "Template_ui" ):create(view,"SkyBuildUnders.ccbi", 0, nil, true)
    if view:initNode(index, luaMap) then 
        return view 
    end
end

function SBFMechanicalCampUnders:ctor()
    registerNodeEventHandler(self)
end
function SBFMechanicalCampUnders:initNode(index,luaMap)
       
    -- if luaMap.sky_option_build_id =="" then 
    --     luaMap.sky_option_build_id = SkyBattlefieldController:getSkySelecttableBuildId(WorldCityType.SKY_MECHANICAL_CAMP)
    -- end 

    local pic = SkyBattlefieldController: getNewBuildPic(luaMap)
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
    local nameTmp = SkyBattlefieldController:getNewBuildName(luaMap)
    local name = nameTmp..state


     local isView = SkyBattlefieldController:isCampView(luaMap)

    self.ui.m_lblCityName:setVisible(isView)
   -- self.ui.m_progressNode:setVisible(isView)
    self.ui.m_sprBgName:setVisible(isView)

     
    self.ui.m_lblCityName:setString(name)
   
    self.ui.m_progressNode:setPosition( ccp(0,-175))
    self.ui.m_sprBgName:setPosition(ccp(0,-210))

    if self.luaMap.sky_can_fight == "0"  
    or tonumber(self.luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.destroy 
    or tonumber(self.luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.Ruins then 
        local project = SkyBattlefieldController:addProtect(ccp(0,220),9990)
        project:setScale(1.5)
        self:addChild(project)  
    else 
        self.mCampId = SkyBattlefieldController:getBuildCampId(luaMap)
        self.mBubble , self.iconArr  = SkyBattlefieldController:getNewCampBubble(self.mCampId,ccp(0,-10),callBack)
        if self.mBubble then 
            self.ui.m_pNodeBubble:addChild(self.mBubble)
            self.timeNode,self.m_timeLabel=  SkyBattlefieldController:createCountdownNode()
            self.timeNode:setPosition(ccp(0,100))
            self.timeNode:setVisible(false)
            self.mBubble:addChild(self.timeNode)
        end 
    end 
     
    
    self:setEffectNode()
    
    if  tonumber(self.luaMap.sky_build_state)  == SkyBattlefieldController.BuildState.Occupying then 
        local curTime =  getTimeStamp()
        self.endTime = tonumber(luaMap.skyoet) - curTime
    else 
        self.endTime = 0
    end 
    
    self.count = 0
    return true 
end 

function SBFMechanicalCampUnders:setEffectNode()
    
    if self.luaMap.sky_option_build_id == "" then 
        return 
    end 

    local  effectIconName  =  SkyBattlefieldController:getBuildEffectIcon(self.luaMap)

    if effectIconName == "" then 
        return 
    end 

    local  tn =   cc.Node:create()
    local bg = CCLoadSprite:createSprite("db_icon_jinengkuang.png")
    tn:setPositionY(50)
    tn:addChild(bg)

    local effectIcon = CCLoadSprite:createSprite(effectIconName..".png")
    effectIcon:setPosition(ccp(0,10))
    tn:addChild(effectIcon)
    self.m_effectNode = tn
    self.m_effectBg = bg
    self.m_effectIcon = effectIcon

    local isDestroy = tonumber(self.luaMap.sky_build_state) == SkyBattlefieldController.BuildState.destroy
    self:updateEffectGray(isDestroy)

    self.ui.m_pNodeEffect:addChild(tn)

end 

function SBFMechanicalCampUnders:updateEffectGray(isGray)
    if self.m_effectNode then
        self.m_effectNode:stopAllActions()
        local px = self.m_effectNode:getPositionX()
        local py = 50
        self.m_effectNode:setPositionY(py)
        if not isGray then
            self.m_effectNode:runAction(utils.getUpDownAction(px, py + 25, py, 1))
        end
    end

    if self.m_effectBg then
        CCCommonUtilsForLua:call("setSpriteGray", self.m_effectBg, isGray)
    end

    if self.m_effectIcon then
        CCCommonUtilsForLua:call("setSpriteGray", self.m_effectIcon, isGray)
    end
end

function SBFMechanicalCampUnders:refreshDetail(ref)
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
    
    
    if self.luaMap.sky_can_fight == "1" 
    and tonumber(self.luaMap.sky_build_state)  ~= SkyBattlefieldController.BuildState.Ruins then 
        self.ui.m_progressNode:setVisible(true)
    
        local scale = tonumber(data.cityDef)  / tonumber(data.cityDefMax) 
        self.ui.m_progress:setScaleX(scale)
        self.ui.m_progressLbl:setString( data.cityDef .." / "..data.cityDefMax)
        if tonumber(data.cityDef) == 0 then
            self.ui.m_sprProtec:setVisible(true)
            self:updateEffectGray(true)
        end
    end 
   

 end 


function SBFMechanicalCampUnders:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")

      self:closeSchedule()
    --   if not self.v_scheduleId and self.endTime > getTimeStamp() then
       if not self.v_scheduleId and self.endTime > 0 then
           self.timeNode:setVisible(true)
           self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
           self:updateTime()
       end

    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function SBFMechanicalCampUnders:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    self:stopAllActions()
    self:closeSchedule()
end

function addSBFMechanicalCampUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SKY_MECHANICAL_CAMP then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")
    -- dump(luaMap, "addSBFMechanicalCampUnders")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SBFMechanicalCampUnders:create(index,luaMap )
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    -- --添加文本
    -- local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    -- if labelBatch then
    --     local nameBgPic = "name_bg.png"
    --     local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
    --     nameBg:setPosition(cc.p(0, -50))
    --     nameBg:setScaleX(1.2)
    --     under:addChild(nameBg)

    --     local index = atoi(luaMap.index)
    --     local name = getLang("52661126")
    --     -- local nameStr = getLang("650179", luaMap.htname)
    --     local nameLabel = cc.Label:createWithSystemFont(name, "Helvetica", 18, cc.size(0.0,0))
    --     nameLabel:setColor(cc.c3b(242, 237, 222))
    --     nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
    --     labelBatch:addChild(nameLabel, index)
    --     nameLabel:setPosition(pos.x, pos.y - 50)
    --     ret:addObject(nameLabel)
    -- end

    return ret
end

function SBFMechanicalCampUnders:updateIcon()
    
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

function SBFMechanicalCampUnders:updateTime()
     
    self.endTime = self.endTime  - 1
    
    if self.endTime > 0 then 
        self.m_timeLabel:setString(CC_SECTOA(self.endTime))
    else 
        self.timeNode:setVisible(false)
        self:closeSchedule()
    end 
    
    self:updateIcon()
end 

function SBFMechanicalCampUnders:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end


return SBFMechanicalCampUnders
