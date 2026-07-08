local NationalWarThroneView = class("NationalWarThroneView", function ()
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

function NationalWarThroneView:create(dict)
    local node = NationalWarThroneView.new()
    node:initView(dict)  
end

function NationalWarThroneView:initView(dict)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.timeConfig = ActivityController:call("getInstance"):getProperty("ek_throne_occupy") /1000
    self.occupyServer = 0
    self.index = 0
    self.state = warState.PeaceTime
    if dict:objectForKey("index") then
        self.index = tonumber(dict:objectForKey("index"):getValue())
    end
    local batchNode = nil
    if dict:objectForKey("parentNode") then
        batchNode = dict:objectForKey("parentNode")
    end
    if batchNode then
        batchNode:addChild(self)
        self:setTag(100)
    end
    self.pos = ccp(0, 0)
    if dict:objectForKey("x") and dict:objectForKey("y") then
        self.pos = ccp(tonumber(dict:objectForKey("x"):getValue()), tonumber(dict:objectForKey("y"):getValue()))
    end

    self:getData()
end

function NationalWarThroneView:onEnter()
    if self.entery1 ~= nil then
        self.entery1 = nil
    end      
    self.entery1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:update1(dt) end, 1, false))   
    
    if self.entery2 ~= nil then
        self.entery2 = nil
    end      
    self.entery2 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:update2(dt) end, 1, false))  
end

function NationalWarThroneView:onExit() 
    if self.entery1 then
		self:getScheduler():unscheduleScriptEntry(self.entery1)
		self.entery1 = nil
    end 

    if self.entery2 then
		self:getScheduler():unscheduleScriptEntry(self.entery2)
		self.entery2 = nil
    end
end

function NationalWarThroneView:update1(dt)
    if self.endTime and self.startOccupyTime and self.occupyLabel and self.state == warState.WarTime and self.occupyServer > 0 then
        local now = WorldController:call("getInstance"):call("getTime") / 1000
        if now < self.endTime and self.startOccupyTime > 0 then
            local occupyTime = now - self.startOccupyTime / 1000
            occupyTime = math.min(occupyTime, self.timeConfig)
            if occupyTime >= self.timeConfig then
                self.world:call("addBatchItem", BatchTagType.ProtectTag, self.index)
                self.occupyLabel:setString(getLang("9200858", "#" .. tostring(self.occupyServer)))
            else
                self.world:call("delBatchItem", BatchTagType.ProtectTag, self.index)
                self.occupyLabel:setString(getLang("9200856", "#" .. tostring(self.occupyServer), CC_SECTOA(occupyTime), CC_SECTOA(self.timeConfig)))
            end
            
        end
	end
end

function NationalWarThroneView:update2(dt)
    if self.timeLabel and self.startTime and self.endTime then
        self:changeLabelByState()
	end
end

function NationalWarThroneView:getData() 
    self.world = WorldMapView:call("instance")
    if nil == self.world then
        return nil
    end
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.index)
    if nil == self.cityInfo then
        return nil
    end

    self:addThrone()
    self:addItems()
end

function NationalWarThroneView:addThrone()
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
            animationObj:setPosition(0, 0)
            self:addChild(animationObj)
        end
    end
end

function NationalWarThroneView:addItems()
    self.occupyServer = self.cityInfo:call("getKingBuildInfo"):getProperty("ekos")
    self.startTime = self.cityInfo:call("getKingBuildInfo"):getProperty("startTime")
    self.startOccupyTime = self.cityInfo:call("getKingBuildInfo"):getProperty("ekost")
    self.endOccupyTime = self.cityInfo:call("getKingBuildInfo"):getProperty("ekoet")
    self.endTime = self.cityInfo:call("getKingBuildInfo"):getProperty("endTime")

    local addX = 10
    local addY = 100
    self.stateBg = CCLoadSprite:call("createSprite", "prompt.png")
    self.stateBg:setPositionY(-40)
    self.stateBg:setPosition(_tile_width / 2 + addX, _tile_height * 2 + addY)
    self:addChild(self.stateBg)

    self.stateLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.stateLabel:setDimensions(200, 0)
    self.stateLabel:setColor(colorRed)
    self:addChild(self.stateLabel)
    self.stateLabel:setPosition(_tile_width / 2 + 10 + addX, _tile_height * 2 + 32 + addY)

    self.timeLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.timeLabel:setColor(colorWhite)
    self:addChild(self.timeLabel)
    self.timeLabel:setPosition(_tile_width / 2 + addX, _tile_height * 2 -11 + addY)

    self:update2(0)

    local buildName = "9200786"
    local nameBgPic = "name_bg.png"
    local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
    nameBg:setPositionY(-60)
    self:addChild(nameBg)

    local buildName = getLang(buildName)
    local nameLabel = cc.Label:createWithSystemFont(buildName, "Helvetica", 20, cc.size(0.0,0))
    nameLabel:setColor(colorRed)
    self:addChild(nameLabel)
    nameLabel:setPosition(0, -60)

    local addY = -78
    self.occupyBg = CCLoadSprite:call("createSprite", nameBgPic)
    self.occupyBg:setAnchorPoint(ccp(0.5,1))
    self.occupyBg:setScaleY(1)
    self.occupyBg:setPositionY(addY)
    self:addChild(self.occupyBg)

    self.occupyLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
    self.occupyLabel:setColor(colorYellow)
    self.occupyLabel:setAnchorPoint(ccp(0.5,1))
    self.occupyLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    self:addChild(self.occupyLabel)
    self.occupyLabel:setPosition(0, addY -10)

    self:update1(0)
end

function NationalWarThroneView:changeLabelByState()
    local now = WorldController:call("getTime")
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
                self.occupyBg:setVisible(true)
                self.occupyBg:setScaleY(1.6)
            end
        else
            occupyStr = ""
            if self.occupyBg then
                self.occupyBg:setVisible(false)
            end
        end
    elseif now >= self.startTime and now < self.endTime then
        self.state = warState.WarTime
        stateDialogId = "9200861"
        leftTime = math.max(0, self.endTime - now)
        if self.occupyBg then
            self.occupyBg:setVisible(true)
        end
        if self.occupyServer and self.occupyServer > 0 then
            if self.occupyBg then
                self.occupyBg:setScaleY(1.6)
            end
            self:update1(0)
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
                self.occupyBg:setVisible(true)
                self.occupyBg:setScaleY(1.6)
            end
        else
            occupyStr = getLang("9200857")
            if self.occupyBg then
                self.occupyBg:setVisible(true)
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

    self.timeLabel:setString(CC_SECTOA(leftTime/1000))
end

return NationalWarThroneView