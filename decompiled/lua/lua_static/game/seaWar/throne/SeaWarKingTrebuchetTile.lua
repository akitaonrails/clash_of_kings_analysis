--  新海域海王阶段投石机地图点
local SeaWarKingTrebuchetTile = class("SeaWarKingTrebuchetTile", function (  )
    return cc.Layer:create()
end)

function SeaWarKingTrebuchetTile:ctor(index,luaMap,pos)
    CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar2_face")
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
    self.name = CCCommonUtilsForLua:call("getPropByIdGroup", "sa_king_building", tostring(self.luaMap.sa_build_id), "building_dialog")
    local building = self:createTrebuchetTile()
    self:addChild(building)
    self:addOccupyNode()
    self:addLabel()
end

function SeaWarKingTrebuchetTile:createTrebuchetTile()
    local sprArr = {"0023.png", "0024.png", "0025.png", "0026.png", "dj_0.png"}
    local posArr = {ccp(0, 0), ccp(-128, 65), ccp(6, 121), ccp(135, 63), ccp(5, 180)}
    local node = cc.Node:create()
    for k, v in ipairs(sprArr) do
        local part = CCLoadSprite:call("createSprite", v)
        part:setPosition(posArr[k])
        if k == 5 then
            self.waitSpr = part
            self:showAniByType(1)
        end
        node:addChild(part)
    end
    return node
end

function SeaWarKingTrebuchetTile:showAniByType(type)
    local dt = 0.3
    local frameTable = {}
    local aniStr = type == 1 and "dj_" or "gj_1_"
    for i=0,7 do
        local frame = CCLoadSprite:call("loadResource", aniStr .. tostring(i) .. ".png")
        frameTable[i] = frame
    end
	
    local frameAnimation = cc.Animation:createWithSpriteFrames(frameTable, dt)
	local frameAnimate = cc.Animate:create(frameAnimation)
	local seq = cc.RepeatForever:create(cc.Sequence:create(frameAnimate, frameAnimate))
    self.waitSpr:stopAllActions()
	self.waitSpr:runAction(seq)
end

function SeaWarKingTrebuchetTile:startAni(dict)
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType ~= ServerType.SERVER_SEA_WAR_KING then
        return
    end

    local tbl = dictToLuaTable(dict)
    if atoi(tbl.pointId) ~= atoi(self.index) then
        return
    end
    self:showAniByType(2)
    local centerPt = WorldController:call("getViewPointByTilePoint", ccp(600, 600))
    local rockAttackPt = centerPt
    local addX = 20
    local addY = 0
    local direction = self:getDirection()
    if direction == 1 then
        addY = 260
        rockAttackPt = ccp(rockAttackPt.x - 30, rockAttackPt.y - _tile_height/4)
    elseif direction == 2 then
        rockAttackPt = ccp(rockAttackPt.x - _tile_width+_tile_width/4, rockAttackPt.y + _tile_height/4)
        addX = -100
        addY = 260
    elseif direction == 3 then
        addY = 260
        rockAttackPt = ccp(rockAttackPt.x, rockAttackPt.y + _tile_height)
    elseif direction == 4 then
        rockAttackPt = ccp(rockAttackPt.x+_tile_width-_tile_width/4, rockAttackPt.y + _tile_height/4)
        addX = 80
        addY = 240
    end
    local startPt =  ccp(self.pos.x + addX, self.pos.y + addY)
    local timeTotal = 4.0

    local mapMarchNode =  WorldMapView:call("getMapMarchNode")
    CCCommonUtilsForLua:call("createRockAttackAni", mapMarchNode, startPt, rockAttackPt, self.index, 4, direction)
    local deadsoldiers = atoi(tbl.deadSoldiers)
    if deadsoldiers > 0 then
        CCCommonUtilsForLua:call("createDeadsoldierAni", mapMarchNode, startPt, rockAttackPt, deadsoldiers, 3.8)
    end

    local function callBack() 
        self:showAniByType(1)
    end
    local delayTime = cc.DelayTime:create(timeTotal + 1.0)
    local callFunc = cc.CallFunc:create(callBack) 
    local seq = cc.Sequence:create(delayTime, callFunc)
    self:runAction(seq)
end

function SeaWarKingTrebuchetTile:getDirection()
    local direction = 0
    local centerPt = ccp(600, 600)
    local cityTilePoint = WorldController:call("getPointByIndex", tonumber(self.index))
    if  centerPt.x > cityTilePoint.x then
        if centerPt.y > cityTilePoint.y then
            direction = 3
        else
            direction = 2
        end
    else
        if centerPt.y > cityTilePoint.y then
            direction = 4
        else
            direction = 1
        end
    end
    return direction
end

function SeaWarKingTrebuchetTile:addLabel()
    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        local nameBg = CCLoadSprite:call("createSprite", "name_bg.png")
        nameBg:setPosition(cc.p(0, 0))
        nameBg:setScale(1)
        self:addChild(nameBg)

        local nameStr = getLang(self.name)

        self.nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 20, cc.size(0.0,0))
        self.nameLabel:setColor(cc.c3b(242, 237, 222))
        self.nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(self.nameLabel, self.index)
        self.nameLabel:setPosition(self.pos.x, self.pos.y )
    end
    self:updateInfo()
end

function SeaWarKingTrebuchetTile:addOccupyNode()
    self.occupyNode = cc.Node:create()
    self.occupySpr1 = CCLoadSprite:createSprite("blank.png")
    self.occupySpr2 = CCLoadSprite:createSprite("blank.png")
    self.occupyNode:addChild(self.occupySpr1)
    self.occupyNode:addChild(self.occupySpr2)
    self.occupyNode:setScale(0.5)
    self.occupyNode:setPositionY(50)
    self:addChild(self.occupyNode)
end

function SeaWarKingTrebuchetTile:updateInfo()
    local now = GlobalData:call("getTimeStamp")
    self.ocState = -1
    self.mainState = 0
    if now < atoi(self.luaMap.st) then
        self.mainState = 0 -- 未开始
    elseif now >= atoi(self.luaMap.et) then
        self.mainState = 2 -- 已结束
        if not string.isNilOrEmpty(self.luaMap.sa_camp_id) then
            self.ocState = 1
        end
    else
        self.mainState = 1 -- 可占领阶段
		if not string.isNilOrEmpty(self.luaMap.sa_camp_id) then
			self.ocState = 1
		end
    end
    
    self:setStatus()
end

function SeaWarKingTrebuchetTile:setStatus()
    if self.mainState ~= 1 then 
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

    local nameStr = getLang(self.name)
    if self.ocState == 1 then -- 占领中
        local name = self.swCtrl:getCampNameById(self.luaMap.sa_camp_id)
        self.nameLabel:setString(string.format("%s(%s%s)", nameStr, name,getLang("140125")))
        self.occupyNode:setVisible(true)
        self.swCtrl:updateCampOccupyNode(self.luaMap.sa_camp_id, self.luaMap.sa_union_id, self.occupySpr1, self.occupySpr2, self.nameLabel)
    else
        self.nameLabel:setColor(cc.c3b(255, 255, 255))
        self.nameLabel:setString(nameStr)
        self.occupyNode:setVisible(false)
    end
end

function SeaWarKingTrebuchetTile:updateView(param)
    local data = dictToLuaTable(param)
    if data.data 
    and atoi(data.data.index) == self.index then 
        if data.data.st then self.luaMap.st = data.data.st end
        if data.data.et then self.luaMap.et = data.data.et end
        if data.data.saost then self.luaMap.saost = data.data.saost end
        if data.data.sa_camp_id then self.luaMap.sa_camp_id = data.data.sa_camp_id end
        if data.data.sa_union_id then self.luaMap.sa_union_id = data.data.sa_union_id end
        self.swCtrl:setPointLuaMap(self.index, self.luaMap)
        self:updateInfo()
    end
end

function SeaWarKingTrebuchetTile:onEnter()
    registerScriptObserver(self, self.updateView, "SeaWarPointChange")
    registerScriptObserver(self, self.startAni, "TrebuchetAttact")
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateInfo(dt) end, 1, false))
end

function SeaWarKingTrebuchetTile:onExit()
    unregisterScriptObserver(self, "SeaWarPointChange")
    unregisterScriptObserver(self, "TrebuchetAttact")
    if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
    if self.nameLabel then
        self.nameLabel:removeFromParent()
    end
end

function addSeaWarKingTrebuchetTile( index )
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SA_KING_TREBUCHET then
        return nil
    end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SeaWarKingTrebuchetTile.new(index, luaMap, pos)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)
    return ret
end

return SeaWarKingTrebuchetTile
