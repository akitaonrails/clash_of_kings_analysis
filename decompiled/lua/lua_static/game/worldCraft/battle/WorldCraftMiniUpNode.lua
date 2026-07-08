local WorldCraftMiniUpNode = class("WorldCraftMiniUpNode", cc.Layer)

function WorldCraftMiniUpNode:create(size)
    local node = WorldCraftMiniUpNode.new()
    Drequire("game.worldCraft.battle.WorldCraftMiniUpNode_ui"):create(node, 0, size)
    if node:initNode() then return node end
end

function WorldCraftMiniUpNode:ctor()
    self.nextDuelTime = 0
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
end

function WorldCraftMiniUpNode:initNode()
    return true
end

function WorldCraftMiniUpNode:refreshNode(param)
    local tbl = dictToLuaTable(param)
    if not tbl.data then return end

    self.ctrl:overlapBaseData(tbl.data)
    
    table.sort(tbl.data, self.ctrl.sortByCamp)
    
    self.nextDuelTime = atoi(tbl.nextDuelTime) / 1000

    local team = GlobalData:call("shared"):getProperty("team")
    local teamUuid = team:getProperty("uuid")

    for index, cData in ipairs(tbl.data) do
        local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(cData.banner)
        local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
        local sf = CCLoadSprite:call("loadResource", banner)
        if sf then
            self.ui["m_bannerIcon" .. index]:setSpriteFrame(sf)
        end

        self.ui["m_kingdomLabel" .. index]:setString(tostring(cData.kingdom))

        if cData.tname and cData.tname ~= "" then
            self.ui["m_nameLabel" .. index]:setString(cData.tname)
        else
            if cData.uuid == teamUuid then
                self.ui["m_nameLabel" .. index]:setString(getLang("45000772"))
            else
                self.ui["m_nameLabel" .. index]:setString(getLang("45000773"))
            end
        end
        -- self.ui["m_nameLabel" .. index]:setString(getLang("45000268", cData.name))
    end

    local campIcon1 = {}
    local campIcon2 = {}

    for _, data in ipairs(tbl.duel or {}) do
        local build = self.ctrl:getBuildConfig(data.pointId)
        for _, wData in ipairs(data.win or {}) do
            for index = 1, atoi(wData.cnt) do
                if atoi(wData.camp) == 1 then
                    table.insert(campIcon1, build.icon_win)
                else
                    table.insert(campIcon2, build.icon_win)
                end
            end
        end
    end

    self:addWinIcon(self.ui.m_dot1Node, campIcon1)
    self:addWinIcon(self.ui.m_dot2Node, campIcon2)

    self:refreshData()
    self:refreshOccupy()
end

local distance = 28
function WorldCraftMiniUpNode:addWinIcon(node, data)
    local originX = 0
    for _, icon in ipairs(data) do
        local icon = CCLoadSprite:call("createSprite", icon .. ".png")
        icon:setPositionX(originX)
        node:addChild(icon)

        originX = originX + distance
    end
end

function WorldCraftMiniUpNode:onEnterFrame(dt)
    local now = GlobalData:call("getTimeStamp")

    if self.nextDuelTime > 0 then
        local remain = self.nextDuelTime - now 
        if remain > 0 then
            self.ui.m_timeText:setVisible(true)
            self.ui.m_timeText:setString(getLang("45000210", format_time(remain)))
        else
            self.ui.m_timeText:setVisible(false)
        end
    end

    local battleRemain = self.ctrl.endTime - now
    if battleRemain > 0 then
        self.ui.m_battleTimeText:setString(getLang("45000722", format_time(battleRemain)))
        self.ui.m_battleTimeText:setColor(cc.c3b(132, 233, 170))
    else
        self.ui.m_battleTimeText:setString(getLang("45000723"))
        self.ui.m_battleTimeText:setColor(cc.c3b(255, 35, 35))
        self.ui.m_timeText:setVisible(false)
    end

    if not CCCommonUtilsForLua:isFunOpenByKey("wcb_duel") then
        self.ui.m_timeText:setVisible(false)
    end
end

function WorldCraftMiniUpNode:refreshData()
    local score = {}
    local sum = 0

    for _, data in ipairs(self.ctrl.baseData or {}) do
        local camp = data.camp
        
        self.ui["m_people" .. camp]:setString(data.memberCnt)

        local front = CC_CMDITOA(atoi(data.score))
        local rear = CC_CMDITOA(atoi(data.totalScore))
        local final = string.join("", front, " / ", rear)
        self.ui["m_score" .. camp]:setString(final)

        sum = sum + atoi(data.point)
        table.insert(score, atoi(data.point))
    end

    if table.getn(score) == 2 then
        local pointStr = string.join("", CC_CMDITOA(score[1]), "/", CC_CMDITOA(score[2]))
        self.ui.m_pointText:setString(pointStr)

        for index, point in ipairs(score) do
            local percent = point / sum * 400
            
            if percent < 21 then percent = 21 end
            if percent > 379 then percent = 379 end

            self.ui["m_campBar" .. index]:setContentSize(cc.size(percent, 19))
        end
    end
end

function WorldCraftMiniUpNode:refreshOccupy()
    local redOccupyCnt = 0
    local blueOccupyCnt = 0

    local redCamp = 1
    local blueCamp = 2

    for _, area in pairs(self.ctrl.areas) do 
        if not area.born then
            if atoi(area.camp) == redCamp then
                redOccupyCnt = redOccupyCnt + 1
            elseif atoi(area.camp) == blueCamp then
                blueOccupyCnt = blueOccupyCnt + 1
            end
        end
    end

    self.ui.m_build1:setString(redOccupyCnt)
    self.ui.m_build2:setString(blueOccupyCnt)
end

function WorldCraftMiniUpNode:onEnter()
    self:onEnterFrame()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    registerScriptObserver(self, self.refreshNode, "msg.craft.miniMapData")
    registerScriptObserver(self, self.refreshData, "msg.craft.data")
    registerScriptObserver(self, self.refreshOccupy, "msg.craft.area")
end

function WorldCraftMiniUpNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "msg.craft.miniMapData")
    unregisterScriptObserver(self, "msg.craft.data")
    unregisterScriptObserver(self, "msg.craft.area")
end

function WorldCraftMiniUpNode:onClickHelp()
    local params = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k6"), "|")
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("45000770", unpack(params)))
    PopupViewController:addPopupView(view)

end

return WorldCraftMiniUpNode
