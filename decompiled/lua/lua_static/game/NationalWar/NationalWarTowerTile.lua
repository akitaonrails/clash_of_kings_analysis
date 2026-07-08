local NationalWarTowerTile = class("NationalWarTowerTile", function ()
    return cc.Node:create()
end)

local warState = {
    PeaceTime = 0,
	WarTime = 1,
	WarWaiting = 2,
}

local colorWhite = cc.c3b(220,225,224)
local colorRed = cc.c3b(255,53,53)
local colorYellow = cc.c3b(255, 206, 132)

local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

function NationalWarTowerTile:onEnter()
    if self.entery1 ~= nil then
        self.entery1 = nil
    end      
    self.entery1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:update1(dt) end, 1, false))   
    
    if self.entery2 ~= nil then
        self.entery2 = nil
    end      
    self.entery2 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:update2(dt) end, 1, false))  
end

function NationalWarTowerTile:onExit()
    self:cleanTime()
end

function NationalWarTowerTile:cleanTime()
    if self.entery1 then
		self:getScheduler():unscheduleScriptEntry(self.entery1)
		self.entery1 = nil
    end 

    if self.entery2 then
		self:getScheduler():unscheduleScriptEntry(self.entery2)
		self.entery2 = nil
    end 
end

function NationalWarTowerTile:update1(dt)
    if self.endTime and self.startOccupyTime and self.occupyLabel and self.state == warState.WarTime and self.occupyServer > 0 and self.type ~= "3" then
        local now = WorldController:call("getInstance"):call("getTime") / 1000
        if now < self.endTime and self.startOccupyTime > 0 then
            local occupyTime = now - self.startOccupyTime
            occupyTime = math.min(occupyTime, self.timeConfig)
            if occupyTime >= self.timeConfig then
                self.world:call("addBatchItem", BatchTagType.ProtectTag, self.index)
                self.occupyLabel:setString(getLang("9200858", "#" .. tostring(self.occupyServer)))
                -- 国战优化
                -- if nwCtl:isNewTowerOpen() == true then
                --     self.occupyLabel:setString(getLang("5200280", "#" .. tostring(self.occupyServer)))
                -- end
            else
                self.world:call("delBatchItem", BatchTagType.ProtectTag, self.index)
                self.occupyLabel:setString(getLang("9200856", "#" .. tostring(self.occupyServer), CC_SECTOA(occupyTime), CC_SECTOA(self.timeConfig)))
            end
        end
	end
end

function NationalWarTowerTile:update2(dt)
    if self.timeLabel and self.startTime and self.endTime then
        -- 国战优化
        if nwCtl:isNewTowerOpen() == true and self.type and self.type ~= "3" then 
            self:changeLabelByStateNew()
        else
            self:changeLabelByState()
        end
	end
end

function NationalWarTowerTile:ctor(index, cityInfo,luaMap, world)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.timeConfig = 240
    self.occupyServer = 0
    self.index = index
    self.state = warState.PeaceTime
    self.world = world
    dump(luaMap.configId, "luaMap.configId")
    CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NationalWar_2_face")
	local buildingPic = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(luaMap.configId), "building_pic")
	local building = CCLoadSprite:call("createSprite", buildingPic)
    self:addChild(building)

    local type = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(luaMap.configId), "type")
    if type == "3" then  -- 祝福塔有动画，圣坛暂时无动画
        building:setPosition(-10, 160)
        local json = "sk_blessingTower.json"
        local atlas = "sk_blessingTower.atlas"
        local animationName = "animation"
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local jsonFile = rootPath .. json
        local atlasFile = rootPath .. atlas
        if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
            local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
            if animationObj then
                animationObj:setToSetupPose()
                animationObj:setAnimation(0, animationName, true)
                animationObj:setPosition(-10, 160)
                self:addChild(animationObj)
            end
        end
        self.timeConfig = ActivityController:call("getInstance"):getProperty("ek_tower_occupy_4") /1000
    else --圣坛
        building:setPosition(-10, 110)
        self.timeConfig = ActivityController:call("getInstance"):getProperty("ek_tower_occupy_5") /1000
    end
    self.type = type

    self:addItems(luaMap)

end

function NationalWarTowerTile:addItems(luaMap)
    self.startTime = tonumber(luaMap.st)
    self.endTime = tonumber(luaMap.et)
    self.startOccupyTime = tonumber(luaMap.ost)
    self.endOccupyTime = tonumber(luaMap.oet)
    self.occupyServer = tonumber(luaMap.ekos)
    self.originServer = tonumber(luaMap.ekServer or "0") -- 原属国

    self.stateBg = CCLoadSprite:call("createSprite", "prompt.png")
    self.stateBg:setPositionY(-40)
    self.stateBg:setPosition(_tile_width / 2, _tile_height * 2 )
    self:addChild(self.stateBg)

    self.stateLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.stateLabel:setDimensions(200, 0)
    self.stateLabel:setColor(colorRed)
    self:addChild(self.stateLabel)
    self.stateLabel:setPosition(_tile_width / 2 + 10, _tile_height * 2 + 32)

    self.timeLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.timeLabel:setColor(colorWhite)
    self:addChild(self.timeLabel)
    self.timeLabel:setPosition(_tile_width / 2, _tile_height * 2 -11)

    self:update2(0)

    local addY = -20
    local buildName = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(luaMap.configId), "building_dialog")
    local nameBgPic = "name_bg.png"
    local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
    nameBg:setPositionY(addY)
    self:addChild(nameBg)

    
    local buildName = getLang(buildName)
    -- 国战优化
    if nwCtl:isNewTowerOpen() and self.originServer > 0 then
        buildName = buildName .. "(#" .. self.originServer .. ")"
    end
    local nameLabel = cc.Label:createWithSystemFont(buildName, "Helvetica", 20, cc.size(0.0,0))
    nameLabel:setColor(colorRed)
    self:addChild(nameLabel)
    nameLabel:setPosition(0, addY)

    self.occupyBg = CCLoadSprite:call("createSprite", nameBgPic)
    self.occupyBg:setAnchorPoint(ccp(0.5,1))
    self.occupyBg:setScaleY(1)
    self.occupyBg:setPositionY(addY-18)
    self:addChild(self.occupyBg)

    self.occupyLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.occupyLabel:setColor(colorYellow)
    self.occupyLabel:setAnchorPoint(ccp(0.5,1))
    self.occupyLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    self:addChild(self.occupyLabel)
    self.occupyLabel:setPosition(0, addY -33)

    self:update1(0)
end

-- 国战优化
function NationalWarTowerTile:changeLabelByStateNew()
    local now = WorldController:call("getTime") / 1000
    local stateDialogId = "110086"
    local leftTime = 0
    local occupyStr = ""
    self.world:call("addBatchItem", BatchTagType.ProtectTag, self.index)
    if now < self.startTime then
        self.state = warState.PeaceTime
        stateDialogId = "110086"
        leftTime = math.max(0, self.startTime - now)

        -- if self.originServer and self.originServer > 0 then
        --     occupyStr = getLang("9200918", "#" .. tostring(self.originServer))
        -- else
        --     occupyStr = getLang("110090")
        -- end
        occupyStr = getLang("165081") --保护状态
        
        if self.occupyBg then
            self.occupyBg:setScaleY(1.0)
        end
    elseif now >= self.startTime and now < self.endTime then
        self.state = warState.WarTime
        stateDialogId = "9200861"
        leftTime = math.max(0, self.endTime - now)
    
        if self.occupyServer and self.occupyServer > 0 then
            if self.occupyBg then
                self.occupyBg:setScaleY(1.6)
            end
            self:update1(0)
        else
            self.world:call("delBatchItem", BatchTagType.ProtectTag, self.index)
            occupyStr = getLang("9200918", "#" .. tostring(self.originServer))
        end
    else
        self.state = warState.WarWaiting
        stateDialogId = "4249604"
        leftTime = math.max(0, self.endTime - now)

        if self.occupyServer and self.occupyServer > 0 and self.occupyServer ~= self.originServer then
            occupyStr = getLang("5200280", "#" .. tostring(self.occupyServer))
        else
            occupyStr = getLang("5200281", "#" .. tostring(self.originServer))
        end

        if self.occupyBg then
            self.occupyBg:setScaleY(1.0)
        end

        if self.stateBg then
            self.stateBg:setVisible(false)
        end
        if self.stateLabel then
            self.stateLabel:setVisible(false)
        end
        self.timeLabel:setVisible(false)
    end
    if self.stateLabel then
        self.stateLabel:setString(getLang(stateDialogId))
    end

    if self.occupyLabel then
        self.occupyLabel:setString(occupyStr)
    end

    self.timeLabel:setString(CC_SECTOA(leftTime))
end

function NationalWarTowerTile:changeLabelByState()
    local now = WorldController:call("getTime") / 1000
    local stateDialogId = "110086"
    local leftTime = 0
    local occupyStr = ""
    self.world:call("addBatchItem", BatchTagType.ProtectTag, self.index)
    if now < self.startTime then
        self.state = warState.PeaceTime
        stateDialogId = "110086"
        leftTime = math.max(0, self.startTime - now)

        if self.occupyServer and self.occupyServer > 0 then
            occupyStr = getLang("9200858", "#" .. tostring(self.occupyServer))
            if self.occupyBg then
                self.occupyBg:setScaleY(1.6)
            end
        else
            occupyStr = getLang("110090")
            if self.occupyBg then
                self.occupyBg:setScaleY(1.0)
            end
        end
    elseif now >= self.startTime and now < self.endTime then
        self.state = warState.WarTime
        stateDialogId = "9200861"
        leftTime = math.max(0, self.endTime - now)
    
        if self.occupyServer and self.occupyServer > 0 then
            if self.type == "3" then -- 祝福塔没有倒计时
                self.world:call("delBatchItem", BatchTagType.ProtectTag, self.index)
                occupyStr = getLang("114338") .. ":#" .. tostring(self.occupyServer)
            else --圣坛有倒计时
                if self.occupyBg then
                    self.occupyBg:setScaleY(1.6)
                end
                self:update1(0)
            end
        else
            self.world:call("delBatchItem", BatchTagType.ProtectTag, self.index)
            occupyStr = getLang("165176")
        end
    else
        self.state = warState.WarWaiting
        stateDialogId = "4249604"
        leftTime = math.max(0, self.endTime - now)

        if self.occupyServer and self.occupyServer > 0 then
            occupyStr = getLang("9200858", "#" .. tostring(self.occupyServer))
            if self.occupyBg then
                self.occupyBg:setScaleY(1.6)
            end
        else
            occupyStr = getLang("9200857")
            if self.occupyBg then
                self.occupyBg:setScaleY(1.0)
            end
        end

        if self.stateBg then
            self.stateBg:setVisible(false)
        end
        if self.stateLabel then
            self.stateLabel:setVisible(false)
        end
        self.timeLabel:setVisible(false)
    end
    if self.stateLabel then
        self.stateLabel:setString(getLang(stateDialogId))
    end

    if self.occupyLabel then
        self.occupyLabel:setString(occupyStr)
    end

    self.timeLabel:setString(CC_SECTOA(leftTime))
end

function createNationalWarTowerTileCity( index )
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.nationalwar_buff_building and cityInfo:getProperty("luaType") ~= WorldCityType.nationalwar_buff_building then
        return nil
    end

    local luaMap = cityInfo:call("getLuaMap")
    local pos = cityInfo:call("GetPositionInMap")
    local ret = CCArray:create()
    local under = NationalWarTowerTile.new(index, cityInfo, luaMap, world)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)

    dump(luaMap, "NationalWarTowerTile luaMap")

    return ret
end

return NationalWarTowerTile