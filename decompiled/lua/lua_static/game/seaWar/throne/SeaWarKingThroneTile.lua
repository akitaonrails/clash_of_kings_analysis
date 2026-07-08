-- 新海域海王阶段王座世界地图点

local SeaWarKingThroneTile = class("SeaWarKingThroneTile", function (  )
    return cc.Layer:create()
end)

function SeaWarKingThroneTile:ctor(index,luaMap,pos)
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

    self:addThrone()
    self:addOccupyNode()
    self:addLabel()
end

function SeaWarKingThroneTile:addThrone()
    local json = "sk_wz_lv1.json"
    local atlas = "sk_wz_lv1.atlas"
    local animationName = "animation"
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local jsonFile = rootPath .. json
    local atlasFile = rootPath .. atlas
    if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
        local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
        if animationObj then
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, animationName, true)
            animationObj:setPosition(-30, 50)
            self:addChild(animationObj)
        end
    end
end

function SeaWarKingThroneTile:addLabel()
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

function SeaWarKingThroneTile:addOccupyNode()
    self.occupyNode = cc.Node:create()
    self.occupySpr1 = CCLoadSprite:createSprite("blank.png")
    self.occupySpr2 = CCLoadSprite:createSprite("blank.png")
    self.occupyNode:addChild(self.occupySpr1)
    self.occupyNode:addChild(self.occupySpr2)
    self.occupyNode:setScale(0.5)
    self.occupyNode:setPositionY(50)
    self:addChild(self.occupyNode)
end

function SeaWarKingThroneTile:updateInfo()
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

function SeaWarKingThroneTile:setStatus()
    if self.mainState ~= 1 then 
        if not self.sprProtect then
            if CCCommonUtilsForLua:isFunOpenByKey("rainbow_cover") then
                self.sprProtect = CCLoadSprite:createSprite("protect.png")
            else
                self.sprProtect = CCLoadSprite:createSprite("ek_protect.png")
            end
            if self.sprProtect then
                self:addChild(self.sprProtect)
                self.sprProtect:setPosition(ccp(-20, 280))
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

function SeaWarKingThroneTile:updateView(param)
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

function SeaWarKingThroneTile:onEnter()
    registerScriptObserver(self, self.updateView, "SeaWarPointChange")
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateInfo(dt) end, 1, false))   
    
end

function SeaWarKingThroneTile:onExit()
    unregisterScriptObserver(self, "SeaWarPointChange")
    if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
    if self.nameLabel then
        self.nameLabel:removeFromParent()
    end
end

function addSeaWarKingThroneTile( index )
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SA_KING_THRONE then
        return nil
    end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = SeaWarKingThroneTile.new(index, luaMap, pos)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)
    return ret
end

return SeaWarKingThroneTile
