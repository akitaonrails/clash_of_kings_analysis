-- 联盟庇护所世界地图点

local TerrioryShelterTile = class("TerrioryShelterTile", function (  )
    return cc.Layer:create()
end)

function TerrioryShelterTile:ctor(index,luaMap,pos)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.index = index
    self.pos = pos
    self.state = atoi(luaMap.state)
    self.spr = CCLoadSprite:call("createSprite", "1800.png")
    if CCLoadSprite:call("loadDynamicResourceByName", "AllianceTerritory_face") then
        self.spr = CCLoadSprite:call("createSprite", self:getSprStr())
        self.spr:setPosition(ccp(-40,140))
        self.spr:setScale(1)
        self.spr:setAnchorPoint(ccp(0.5, 0.5))
        self:addChild(self.spr)
    else
        self.spr = CCLoadSprite:call("createSprite", "1800.png")
        self.spr:setPosition(ccp(0, 140))
        self:addChild(self.spr)
    end

    self.isMyAlliance = false
    self.m_aArea_simpleName = ""
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil ~= cityInfo then
        local areaAid = cityInfo:getProperty("m_aArea_id")
        self.m_aArea_simpleName = cityInfo:getProperty("m_aArea_simpleName")
        local m_allianceId = PlayerInfoController:getAllianceId() 
        if areaAid ~= "" and areaAid == m_allianceId then
            self.isMyAlliance = true
        end
    end

    self:addLabel()
end

function TerrioryShelterTile:addLabel()
    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
        nameBg:setPosition(cc.p(0, 0))
        nameBg:setScale(1)
        self:addChild(nameBg)

        local nameStr = self:getNameStr()

        self.nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 20, cc.size(0.0,0))
        self.nameLabel:setColor(cc.c3b(242, 237, 222))
        self.nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(self.nameLabel, self.index)
        self.nameLabel:setPosition(self.pos.x, self.pos.y )
        if self.isMyAlliance then
            self.nameLabel:setColor(cc.c3b(0, 253, 255))
        end
    end
    self:updateInfo(1)
end

function TerrioryShelterTile:updateInfo()
    local cityInfo = WorldController:call("getCityInfoByIndex", self.index)
    if nil == cityInfo then
        return 
    end
    local luaMap = cityInfo:call("getLuaMap")
    if self.state ~= atoi(luaMap.state) and self.nameLabel then
        self.state = atoi(luaMap.state)
        self.nameLabel:setString(self:getNameStr())
        local sf = CCLoadSprite:call("getSF", self:getSprStr())
        if sf and self.spr then
            self.spr:setSpriteFrame(sf)
        end
    end
end

function TerrioryShelterTile:getSprStr()
    local state = self.state
    local str = "AT_build_shelter.png"
    if state == AAreaState.Astate_Damaged 
        or state == AAreaState.Astate_FixIng 
        or state == AAreaState.Astate_Destroy then
            str = "AT_build_shelter_1.png"
    else
    end
    return str
end

function TerrioryShelterTile:getNameStr()
    local finalStr = ""
    local nameStr = getLang("624832")
    if self.m_aArea_simpleName ~= "" then
        nameStr = string.format("(%s)%s", self.m_aArea_simpleName, getLang("624832"))
    end
    
    local state = self.state

    -- local str_map = {"115305", "115306", "115307", "115308", "115309", "115310", "115311"}
    local str_map = {"115305", "115306"} -- 援护所屏蔽攻击
    if str_map[state+1] then
        finalStr = string.format("%s(%s)", nameStr, getLang(str_map[state+1]))
    else
        finalStr = string.format("%s", nameStr)
    end
    return finalStr
end

function TerrioryShelterTile:onEnter()
    -- if self.entery ~= nil then
    --     self.entery = nil
    -- end      
    -- self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateInfo(dt) end, 1, false))   
    if self.entery then
        unscheduleLuaScriptFunc(self.entery)
        self.entery = nil
    end
    self.entery = scheduleLuaScriptFunc(self, self.updateInfo)
end

function TerrioryShelterTile:onExit()
    unscheduleLuaScriptFunc(self.entery)
    self.entery = nil
    -- if self.entery then
	-- 	self:getScheduler():unscheduleScriptEntry(self.entery)
	-- 	self.entery = nil
    -- end 
    if self.nameLabel then
        self.nameLabel:removeFromParent()
    end
end

function addTerrioryShelterTile( index )
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.tile_shelter then
        return nil
    end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = TerrioryShelterTile.new(index,luaMap, pos)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    return ret

end

return TerrioryShelterTile