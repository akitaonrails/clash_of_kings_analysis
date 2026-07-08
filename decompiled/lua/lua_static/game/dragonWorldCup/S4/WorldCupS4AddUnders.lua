-- 世界杯S4建筑
local WorldCupS4AddUnders = class("WorldCupS4AddUnders", function (  )
    return cc.Layer:create()
end)

function WorldCupS4AddUnders:ctor(index,luaMap,pos)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
    self.buildConfig = self.dwcs4Ctrl:getBuildConfig()
    self.index = index
    self.pos = pos
    self.luaMap = luaMap
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    
    self.luaType = cityInfo:getProperty("luaType")
    self:addUnders()
    WorldController:call("getInstance"):call("addZhengyingForLua", cityInfo)
end

function WorldCupS4AddUnders:addUnders()
    local pic = self.buildConfig[self.luaType].pic
    local scale = self.buildConfig[self.luaType].scale
    local extPos = self.buildConfig[self.luaType].extPos
    local aniJson = self.buildConfig[self.luaType].aniJson
    local aniAtlas = self.buildConfig[self.luaType].aniAtlas
    local aniConfig = self.buildConfig[self.luaType].aniConfig
    self.spr = CCLoadSprite:call("createSprite", pic)
    if CCLoadSprite:call("loadDynamicResourceByName", "worldCupBuilding_face") then
        self.spr = CCLoadSprite:call("createSprite", pic)
        self.spr:setPosition(ccp(extPos.x,extPos.y))
        self.spr:setScale(scale)
        self.spr:setAnchorPoint(ccp(0.5, 0.5))
        self:addChild(self.spr)
    else
        self.spr = CCLoadSprite:call("createSprite", "1800.png")
        self.spr:setPosition(ccp(0, 140))
        self:addChild(self.spr)
    end
    
    if aniJson ~= "" then
        self:addAni(aniJson,aniAtlas,aniConfig)
    end
    
    self:addLabel()
    self:onAddDragonTowerAniNode()
end

function WorldCupS4AddUnders:addLabel()
    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
        nameBg:setPosition(cc.p(0, -10))
        nameBg:setScale(1)
        self:addChild(nameBg)
        local nameStr = self.dwcs4Ctrl:getBuildNameByType(self.luaType)
        self.nameLabel = cc.Label:createWithSystemFont(getLang(nameStr), "Helvetica", 20, cc.size(0.0,0))
        self.nameLabel:setColor(cc.c3b(242, 237, 222))
        self.nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(self.nameLabel, self.index)
        self.nameLabel:setPosition(self.pos.x, self.pos.y - 10 )
    end
end

function WorldCupS4AddUnders:addAni(aniJson,aniAtlas,aniConfig)
    self.aniNode = cc.Node:create()
    self:addChild(self.aniNode)
    local json = aniJson
    local atlas = aniAtlas
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local jsonFile = rootPath .. json
    local atlasFile = rootPath .. atlas
    if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
        for k=1, self.aniPeopleNum do
            local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
            if animationObj then
                animationObj:setToSetupPose()
                animationObj:setAnimation(0, aniConfig.ani, true)
                animationObj:setPosition(aniConfig.pos)
                animationObj:setScale(aniConfig.scale)
                self.aniNode:addChild(animationObj)
            end
        end
    end 
end

function WorldCupS4AddUnders:onAddDragonTowerAniNode()
    if self.luaType == WorldCityType.world_cup_crystal 
    or self.luaType == WorldCityType.world_cup_armory 
    or self.luaType == WorldCityType.world_cup_training_field  
    or self.luaType == WorldCityType.world_cup_dragon_tower 
    or self.luaType == WorldCityType.world_cup_blessing_tower then
        self.towerNode = cc.Node:create()
        self:addChild(self.towerNode)
        local param = {
            parent = self.towerNode,
            index = self.index,
            hasNpc = self.luaMap.hasNpc,
            cityType = self.luaType,
            isChooseBuff = self.luaMap.isChooseBuff,
        }
        Drequire("game.dragonBattle.S8.DragonTowerAniNode"):create(param)
    end
end

function WorldCupS4AddUnders:onEnter()
       
end

function WorldCupS4AddUnders:onExit()

end

function addWorldCupS4Unders( index )
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    local luaType = cityInfo:getProperty("luaType")
    if luaType ~= WorldCityType.world_cup_crystal 
    and luaType ~= WorldCityType.world_cup_armory
    and luaType ~= WorldCityType.world_cup_training_field 
    and luaType ~= WorldCityType.world_cup_supply_point
    and luaType ~= WorldCityType.world_cup_blessing_tower
    and luaType ~= WorldCityType.world_cup_medical_tower 
    and luaType ~= WorldCityType.world_cup_dragon_tower
    and luaType ~= WorldCityType.world_cup_transferPoint then
        return nil
    end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = WorldCupS4AddUnders.new(index,luaMap, pos)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    return ret

end

return WorldCupS4AddUnders