local ThroneNode = class("ThroneNode", cc.Node)

function ThroneNode:ctor(index)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.wcbo = 0
    self.index = index
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = string.join("", rootPath, "sk_wcb_angel.json")
	local atlasFile = string.join("", rootPath, "sk_wcb_angel.atlas")
    
    if cc.FileUtils:getInstance():isFileExist(jsonFile)
        and cc.FileUtils:getInstance():isFileExist(atlasFile) then
        local throneObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
        throneObj:setToSetupPose()
        throneObj:setAnimation(0, "animation", true)
        throneObj:setPosition(0, - _tile_height / 2)
        self:addChild(throneObj)
    else
        CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_building")
        local throne = CCLoadSprite:call("createSprite", "craft_throne_pic.png")
        throne:setPosition(0, _tile_height)
        self:addChild(throne)
    end

    local pFile = string.join("", rootPath, "skinparticle/", "wcb_angel.plist")
    local particle = ParticleController:call("createParticleForLua", pFile)
    if particle then
        particle:setPosition(0, - _tile_height / 2)
        self:addChild(particle)
    end

    self.occupyLabel = {}
    self.occupyNode1 = cc.Node:create()
    self.occupyNode2 = cc.Node:create()
    self:addChild(self.occupyNode1)
    self:addChild(self.occupyNode2)
    self:addOccupyNode(1, self.occupyNode1)
    self:addOccupyNode(2, self.occupyNode2)
    self:update(1)
end

function ThroneNode:addOccupyNode(index, node)
    local labelColor = {cc.c3b(0,191,255), cc.c3b(220,20,60)} -- 蓝色，红色
    local labelStr = {"690096", "690095"}
    local posArr = {ccp(-120, 250),  ccp(120, 250)}
    node:setPosition(posArr[index])
    local bg = CCLoadSprite:call("createScale9Sprite", "prompt.png")
    bg:setAnchorPoint(ccp(0.5, 0.5))
    bg:setPosition(0, 0)
    node:addChild(bg)

    local title = cc.Label:create()
    title:setString(getLang(labelStr[index]))
    title:setSystemFontSize(22)
    title:setColor(labelColor[index])
    title:setAnchorPoint(ccp(0.5, 0.5))
    title:setPosition(0, 35)
    node:addChild(title)

    local timeStr = cc.Label:create()
    timeStr:setString("")
    timeStr:setSystemFontSize(24)
    timeStr:setAnchorPoint(ccp(0.5, 0.5))
    timeStr:setPosition(0, -10)
    self.occupyLabel[index] = timeStr
    node:addChild(timeStr)

    return node 
end

function ThroneNode:onEnter()
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false))    
end

function ThroneNode:onExit() 
    if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function ThroneNode:getData()
    self.cityInfo = WorldController:call("getCityInfoByIndex", self.index)
    local wcbo = self.cityInfo:call("getKingBuildInfo"):getProperty("wcbo")
    if self.wcbo ~= wcbo then
        self.wcbo = wcbo
        self.wcbtt1 = self.cityInfo:call("getKingBuildInfo"):getProperty("wcbtt1")
        self.wcbtt2 = self.cityInfo:call("getKingBuildInfo"):getProperty("wcbtt2")
        self.wcbst = self.cityInfo:call("getKingBuildInfo"):getProperty("wcbst")
    end
end

function ThroneNode:update(dt)
    self:getData()
    if self.wcbo > 0 then
        self.occupyNode1:setVisible(true)
        self.occupyNode2:setVisible(true)
        local now = WorldController:call("getInstance"):call("getTime")
        local leftTime1 = self.wcbtt2 -- 蓝色
        local leftTime2 = self.wcbtt1
        if self.wcbo == 2 then -- 蓝色
            leftTime1 = leftTime1 + (now - self.wcbst)
        else
            leftTime2 = leftTime2 + (now - self.wcbst)
        end
        self.occupyLabel[1]:setString(CC_SECTOA(leftTime1/1000))
        self.occupyLabel[2]:setString(CC_SECTOA(leftTime2/1000))
    else
        self.occupyNode1:setVisible(false)
        self.occupyNode2:setVisible(false)
    end
end

return ThroneNode