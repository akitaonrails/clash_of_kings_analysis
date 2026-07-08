local ExpeditionSuperMineView = class("ExpeditionSuperMineView", PopupBaseView)

function ExpeditionSuperMineView:create(cityIndex, tileData)
    local view = ExpeditionSuperMineView.new(cityIndex, tileData)
    if view:initView() then return view end
end

function ExpeditionSuperMineView:ctor(cityIndex, tileData)
    Drequire("game.fortress.superMine.ExpeditionSuperMineView_ui"):create(self, 1)
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.cityIndex = cityIndex
    self.tileData = tileData
    self.cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self.luaMap = self.cityInfo:call("getLuaMap")
    self.luaType = self.cityInfo:getProperty("luaType")

    self.troopMax = atoi(self.tileData.q)
    self.occupySpeed = atoi(self.tileData.spd)
    self.occupyStartTime = atoi(self.tileData.sdt)
    self.occupyEndTime = atoi(self.tileData.occupyEndTime)
    self.resSum = atoi(self.tileData.tq)
    self.pointSpd = atoi(self.tileData.psdt)
    self.pointStartTime = atoi(self.tileData.pst)
    self.pointBase = atoi(self.tileData.psbs)
    self.configSum = atoi(self.tileData.cq)
    self.parentOccupy = (self.tileData.occupy == "1")
    --初始采集的资源
    self.collect = atoi(self.tileData.col)

    self:initBase()
end

function ExpeditionSuperMineView:initBase()
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then self.ui.nodeccb:setScale(2.0) end

    self.ui.m_troopTxt:setString(getLang("600074"))
    self.ui.m_troopNum:setString(CC_CMDITOA(atoi(self.tileData.qp)))
    self.ui.m_resTxt:setString(getLang("600075"))
    self.ui.m_collectPowerNum:setString(CC_CMDITOA(atoi(self.tileData.aqp)))
    self.ui.m_pointSpdTxt:setString(getLang("600078"))
    self.ui.m_pointTxt:setString(getLang("600079"))
    self.ui.m_pointDescTxt:setString(getLang("600080"))

    local x, y = self.ui.m_pointSpdNum:getPosition()
    local parent = self.ui.m_pointSpdNum:getParent()
    local anchor = self.ui.m_pointSpdNum:getAnchorPoint()
    local dimensions = self.ui.m_pointSpdNum:getDimensions()

    local pointSpd = self.pointSpd .. "/m "
    local pointReduce = self.tileData.psdr and atoi(self.tileData.psdr) * 100 .. "%" or "" 
    if pointReduce ~= "" then pointReduce =  "(" .. pointReduce .. ")" end
    local info = "<s 18><c 978461ff>" .. pointSpd .. "<c ff2323ff> " .. pointReduce
    local richText = IFHyperlinkText:call("create", info, dimensions, false, true)
    richText:setAnchorPoint(anchor)
    richText:setPosition(x, y)
    richText:ignoreAnchorPointForPosition(false)
    parent:addChild(richText)

    if self.luaType == WorldCityType.expedition_super_mine then
        self.ui.m_mainTxt:setString(getLang("600067"))
        self.ui.m_collectPowerTxt:setString(getLang("600076"))
        self.ui.m_collectPointTxt:setString(getLang("600077"))
    else
        self.ui.m_mainTxt:setString(getLang("600068"))
        self.ui.m_collectPowerTxt:setString(getLang("600084"))
        self.ui.m_collectPointTxt:setString(getLang("600085"))
    end

    local collectPointRate = math.floor(atoi(self.tileData.aqr) * 100) .. "%"
    self.ui.m_collectPointNum:setString(collectPointRate)

    local buildPath = "fortress_mine.png"
    local defaultPath = "1800.png"

    if self.luaType == WorldCityType.expedition_super_mine then
        buildPath = "fortress_mine.png"
    elseif self.luaType == WorldCityType.expedition_super_mine_sub then
        buildPath = "fortress_submine.png"
        defaultPath = "1700.png"
    end

    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(buildPath)
    if frame then
        local icon = cc.Sprite:createWithSpriteFrame(frame)
        icon:setAnchorPoint(ccp(0.5, 0.1))
        self.ui.m_iconNode:addChild(icon)
    else
        local icon = CCLoadSprite:call("createSprite", defaultPath)
        icon:setAnchorPoint(ccp(0.5, 0))
        self.ui.m_iconNode:addChild(icon)
    end
end

function ExpeditionSuperMineView:initView()
    dump("override me")
    return true
end

function ExpeditionSuperMineView:onEnterFrame()
    local now = WorldController:call("getTime")
    local duration = now - self.occupyStartTime + 500
    local currentLoad = math.floor(self.occupySpeed * duration / 1000)

    local load = math.min(self.troopMax, self.resSum)
    if currentLoad >= load and self.resSum ~= 0 then
        self:call("closeSelf")
    end

    self.ui.m_resNum:setString(CC_CMDITOA(currentLoad + self.collect) .. "/" .. CC_CMDITOA(load + self.collect))

    local remain = self.resSum - currentLoad
    local percent = self.configSum ~= 0 and remain / self.configSum or 0
    percent = percent > 1 and 1 or percent
    percent = percent < 0 and 0 or percent
    self.ui.m_resProgressTxt:setString(getLang("600083", CC_CMDITOA(remain), CC_CMDITOA(self.configSum)))
    self.ui.m_resProgressBar:setScaleX(percent)

    local duration = now - self.pointStartTime + 500
    local durationMin = math.floor(duration / (1000 * 60)) 
    local currentLoad = self.pointSpd * durationMin
    local total = self.pointBase + currentLoad
    self.ui.m_pointNum:setString(CC_CMDITOA(total))
end

function ExpeditionSuperMineView:onEnter()
    self.entryId = self:getScheduler():scheduleScriptFunc(function(dt)  self:onEnterFrame(dt) end, 1, false)
    self:onEnterFrame()
end

function ExpeditionSuperMineView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entryId)
end

function ExpeditionSuperMineView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function ExpeditionSuperMineView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

return ExpeditionSuperMineView