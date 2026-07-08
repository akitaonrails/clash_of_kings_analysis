local SBFInnerGateAddUnders = class("SBFInnerGateAddUnders", cc.Layer)

local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

function SBFInnerGateAddUnders:ctor(index,luaMap )
   

    
end

function SBFInnerGateAddUnders:create(index, luaMap)
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")	
    local view = SBFInnerGateAddUnders.new()
    utils.getExtendClass( "Template_ui" ):create(view,"SkyBuildUnders.ccbi", 0, nil, true)
    if view:initNode(index, luaMap) then 
        return view 
    end
end

function SBFInnerGateAddUnders:initNode(index,luaMap)
       
    registerNodeEventHandler(self)
    
    self.ui.m_progressNode:setVisible(false)
    
    self.cityIndex  = tonumber(index)
    self.luaMap = luaMap
     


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
        self.ui.m_nodeCity:removeAllChildren()
        local icon = cc.Sprite:createWithSpriteFrame(frame)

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
            self.ui.m_progressNode:setPosition( ccp(-50,-250))
            self.ui.m_sprBgName:setPosition(ccp(-50,-210))
        elseif  tonumber(luaMap.sky_type)  == 4 then
           -- icon:setPositionY(25)
           icon:setPosition(ccp(-80,75)) 
        end 

        self.ui.m_nodeCity:addChild(icon)
    end 
    local name = getLang("52661129")
    self.ui.m_lblCityName:setString(name)
    self.ui.m_progress1:setScaleX(0.5)
    
    return true 
end 

function addSBFInnerGateAddUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SKYBATTLEFIELD_INNER_GATE then
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")

    if  tonumber(luaMap["sky_build_state"]) ==   skyController .BuildState.destroy then 
        return false 
    end 

    -- dump(luaMap, "addSBFInnerGateAddUnders")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SBFInnerGateAddUnders:create(index,luaMap )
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
    --     local name = getLang("52661129")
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

function SBFInnerGateAddUnders:refreshDetail(ref)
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
        
        local scale = tonumber(data.cityDef)  / tonumber(data.cityDefMax) 
        self.ui.m_progress:setScaleX(scale)
        self.ui.m_progressLbl:setString( data.cityDef .." / "..data.cityDefMax)
        --self.ui.m_progressLbl:setString( 100000 .." / "..100000)
        if tonumber(data.cityDef) == 0 then
            self.ui.m_sprProtec:setVisible(true)
            self.ui.m_progressNode:setVisible(false)
        end
    -- else 
    --     self.ui.m_progressNode:setVisible(false)
    -- end 

 end 


function SBFInnerGateAddUnders:flyHurt(data)

    if tonumber(data.cityIndex)  == self.cityIndex then 
        local pos1 = WorldController:call("getPointByIndex", tonumber(self.cityIndex))
        local pos = WorldController:call("getViewPointByTilePoint", pos1)
        skyController.getInstance():flyNumAtBuild(data.num,pos,cc.c3b(255,0,0)) 
    end 
    
end 
function SBFInnerGateAddUnders:onEnter()

	 gNotifierCenter:listen("sky_hurt_fly", self.flyHurt, self)
     registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
     local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
     local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
     cmd:send()

end 

function SBFInnerGateAddUnders:onExit()

    self:stopAllActions()
    gNotifierCenter:ignore("sky_hurt_fly", self.flyHurt, self)
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")

end 

return SBFInnerGateAddUnders