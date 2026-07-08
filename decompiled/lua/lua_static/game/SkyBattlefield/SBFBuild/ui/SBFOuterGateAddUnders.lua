local SBFOuterGateAddUnders = class("SBFOuterGateAddUnders", cc.Layer)
local skyBattleCtl = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")



function SBFOuterGateAddUnders:create(index, luaMap)
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")	
    local view = SBFOuterGateAddUnders.new()
    utils.getExtendClass( "Template_ui" ):create(view,"SkyBuildUnders.ccbi", 0, nil, true)
    if view:initNode(index, luaMap) then 
        return view 
    end
end

function SBFOuterGateAddUnders:ctor()

end

function SBFOuterGateAddUnders:initNode(index,luaMap)
    registerNodeEventHandler(self)
    self.ui.m_progressNode:setVisible(false)
    
    self.cityIndex = tonumber(index)
    self.luaMap = luaMap
    
 
    local curTime =  getTimeStamp()
    self.sky_shield_t = tonumber(luaMap.sky_shield_t) - curTime
    self.cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == self.cityInfo then
        return false
    end

    local pic =  "skyBattlefield_Gate_top" 

    if tonumber(luaMap.sky_type)  == 2  or  tonumber(luaMap.sky_type)  == 4 then
         pic =  "skyBattlefield_Gate_left" 
    end  
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(pic..".png")
    if frame then
        local icon = cc.Sprite:createWithSpriteFrame(frame)
        
        self.ui.m_nodeCity:removeAllChildren()
       -- icon:setAnchorPoint(ccp(0.5,0))
        if tonumber(luaMap.sky_type)  == 1 then 
            icon:setPosition(ccp(-90,75)) 
            self.ui.m_progressNode:setPosition( ccp(-50,-250))
            self.ui.m_sprBgName:setPosition(ccp(-50,-210))
        elseif  tonumber(luaMap.sky_type)  == 2 then
            icon:setPosition(ccp(-50,150)) 
            
             self.ui.m_progressNode:setPosition( ccp(150,-250))
             self.ui.m_sprBgName:setPosition(ccp(150,-210))

        elseif  tonumber(luaMap.sky_type)  == 3 then
            icon:setPosition(ccp(-90,75)) 
            self.ui.m_pNodeTime:setPosition(ccp(-50,300))
            self.ui.m_progressNode:setPosition( ccp(-50,-250))
            self.ui.m_sprBgName:setPosition(ccp(-50,-210))
        elseif  tonumber(luaMap.sky_type)  == 4 then
           -- icon:setPositionY(25)
           icon:setPosition(ccp(-80,75)) 
        end 
       
        self.ui.m_nodeCity:addChild(icon)
    end
  --  sky_shield_t
    local name = getLang("52661125")
    self.ui.m_lblCityName:setString(name)

    self.ui.m_progress1:setScaleX(0.5)

    if luaMap.sky_can_fight == "0" or self.sky_shield_t > 0 then 
        local project = skyBattleCtl:addProtect(ccp(0,-100),9990)
        project:setScale(1.5)
        self.ui.m_sprProtec:addChild(project)  
    end     
    return true 
end 

function SBFOuterGateAddUnders:refreshDetail(ref)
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

   -- if self.luaMap.sky_can_fight == "1" then 
        self.ui.m_progressNode:setVisible(true)
        
        local scale = tonumber(data.cityDef or 0)  / tonumber(data.cityDefMax or 1) 
        self.ui.m_progress:setScaleX(scale)
        self.ui.m_progressLbl:setString( data.cityDef .." / "..data.cityDefMax)
        if tonumber(data.cityDef) == 0 then
            self.ui.m_progressNode:setVisible(true)
        end
    -- else 
    --     self.ui.m_progressNode:setVisible(false)
    -- end 

 end 


function SBFOuterGateAddUnders:flyHurt(data)

    if tonumber(data.cityIndex)  == self.cityIndex then 
        local pos1 = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
        local pos = WorldController:call("getViewPointByTilePoint", pos1)
        skyBattleCtl.getInstance():flyNumAtBuild(data.num,pos,cc.c3b(255,0,0)) 
    end 
    
end 
function SBFOuterGateAddUnders:onEnter()

	 gNotifierCenter:listen("sky_hurt_fly", self.flyHurt, self)

     registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
     local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
     local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
     cmd:send()
     
     if not self.v_scheduleId and self.sky_shield_t > 0 then
        self:intiTimeNode()
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        self:updateTime()
    end

end 

function SBFOuterGateAddUnders:intiTimeNode()
    
    self.ui.m_pNodeTime:removeAllChildren()
   
    local timeBg = CCLoadSprite:createSprite("frame_02png.png")
    timeBg:setScaleX(1.2)
    --timeBg:setScaleY(0.4)

    self.m_timeLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    self.ui.m_pNodeTime:addChild(timeBg)
    self.ui.m_pNodeTime:addChild(self.m_timeLabel)
    self.ui.m_pNodeTime:setPositionY(400)
end 

function SBFOuterGateAddUnders:updateTime()
     
    self.sky_shield_t = self.sky_shield_t  - 1
    
    if self.sky_shield_t >= 0 then 
        self.m_timeLabel:setString(CC_SECTOA(self.sky_shield_t))
    else 
        self.ui.m_pNodeTime:setVisible(false)
        self.ui.m_sprProtec:setVisible(false)
        self:closeSchedule()
    end 
    
end 

function SBFOuterGateAddUnders:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end


function SBFOuterGateAddUnders:onExit()
    self:stopAllActions()
    gNotifierCenter:ignore("sky_hurt_fly", self.flyHurt, self)
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
    self:closeSchedule()

	-- gNotifierCenter:ignore(ATCtl.ATEventKey.BuildInfo, self.buildCapacityIcon, self)
end 

function addSBFOuterGateAddUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SKYBATTLEFIELD_OUTER_GATE then
        return nil
    end

    
    local luaMap = cityInfo:call("getLuaMap")
    
    if  tonumber(luaMap["sky_build_state"]) ==   skyBattleCtl.BuildState.destroy then 
        return nil 
    end 

    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SBFOuterGateAddUnders:create(index,luaMap )
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under,  index)

    -- -- 添加文本
    -- local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    -- if labelBatch then
    --     local nameBgPic = "name_bg.png"
    --     local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
    --     nameBg:setPosition(cc.p(0, -50))
    --     nameBg:setScaleX(1.2)
    --     under:addChild(nameBg)

    --     local index = atoi(luaMap.index)
    --     local name = getLang("52661125")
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

return SBFOuterGateAddUnders