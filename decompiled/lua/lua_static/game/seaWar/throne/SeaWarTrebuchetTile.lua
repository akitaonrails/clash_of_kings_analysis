-- 新海域王座周围建筑世界地图点

local SeaWarTrebuchetTile = class("SeaWarTrebuchetTile", function (  )
    return cc.Layer:create()
end)

function SeaWarTrebuchetTile:ctor(index,luaMap,pos)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    self.index = index
    self.pos = pos
    self.luaMap = luaMap
    self.swCtrl:setPointLuaMap(self.index, self.luaMap)
    self.spr = CCLoadSprite:call("createSprite", "1800.png")
    if CCLoadSprite:call("loadDynamicResourceByName", "SeaWar2_face") then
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

    self:addLabel()
end

function SeaWarTrebuchetTile:addLabel()
    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
        nameBg:setPosition(cc.p(0, 0))
        nameBg:setScale(1)
        self:addChild(nameBg)

        local nameStr = getLang("80000059")

        self.nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 20, cc.size(0.0,0))
        self.nameLabel:setColor(cc.c3b(242, 237, 222))
        self.nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(self.nameLabel, self.index)
        self.nameLabel:setPosition(self.pos.x, self.pos.y )
    end
    self:updateInfo()
end

function SeaWarTrebuchetTile:updateInfo()
    local now = GlobalData:call("getTimeStamp")
    self.ocState = -1
    if now < atoi(self.luaMap.st) then
        self.mainState = 0 -- 未开始
    elseif now >= atoi(self.luaMap.et) then
        self.mainState = 2 -- 已结束
    else
        self.mainState = 1 -- 可占领阶段
        if atoi(self.luaMap.saos) > 0 then
            self.ocState = 1
        end
    end
    
    self:setTrebuchetStatus()
end

function SeaWarTrebuchetTile:setTrebuchetStatus()
    if self.mainState ~= 1 then -- 非王座争夺阶段
        if not self.sprProtect then
            if CCCommonUtilsForLua:isFunOpenByKey("rainbow_cover") then
                self.sprProtect = CCLoadSprite:createSprite("protect.png")
            else
                self.sprProtect = CCLoadSprite:createSprite("ek_protect.png")
            end
            if self.sprProtect then
                self:addChild(self.sprProtect)
                self.sprProtect:setPosition(ccp(-20, 240))
            end
        else
            self.sprProtect:setVisible(true)
        end
    else
        if self.sprProtect then
            self.sprProtect:setVisible(false)
        end
    end

    local nameStr = getLang("80000059")
    if self.ocState == 1 then -- 占领中
        self.nameLabel:setColor(cc.c3b(255, 0, 0))
        self.nameLabel:setString(string.format("%s(#%s%s)", nameStr, self.luaMap.saos,getLang("140125")))
    else
        self.nameLabel:setColor(cc.c3b(255, 255, 255))
        self.nameLabel:setString(nameStr)
    end
end

function SeaWarTrebuchetTile:getSprStr()
    return "SeaWar2_21.png"
end

function SeaWarTrebuchetTile:updateView(param)
    local data = dictToLuaTable(param)
    if data.data 
    and atoi(data.data.index) == self.index then 
        if data.data.st then self.luaMap.st = data.data.st end
        if data.data.et then self.luaMap.et = data.data.et end
        if data.data.saost then self.luaMap.saost = data.data.saost end
        if data.data.saos then self.luaMap.saos = data.data.saos end
        self.swCtrl:setPointLuaMap(self.index, self.luaMap)
        self:updateInfo()
    end
end

function SeaWarTrebuchetTile:onEnter()
    registerScriptObserver(self, self.updateView, "SeaWarPointChange")
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateInfo(dt) end, 1, false))   
    
end

function SeaWarTrebuchetTile:onExit()
    unregisterScriptObserver(self, "SeaWarPointChange")
    if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
    if self.nameLabel then
        self.nameLabel:removeFromParent()
    end
end

function addSeaWarTrebuchetTile( index )
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SA_TREBUCHET then
        return nil
    end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SeaWarTrebuchetTile.new(index,luaMap, pos)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    return ret

end

return SeaWarTrebuchetTile