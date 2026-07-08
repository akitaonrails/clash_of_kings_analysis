local LocalSelectNode = class("LocalSelectNode", cc.Layer)

function LocalSelectNode:create(size)
    local node = LocalSelectNode.new()
    Drequire("game.worldCraft.match.LocalSelectNode_ui"):create(node, 0, size)
    if node:initNode() then return node end
end

function LocalSelectNode:ctor()
    self.sZones = {}
    self.idx2zone = {}
    self.zone2Idx = {}
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
end

function LocalSelectNode:initNode()
    self:refreshNode()
    for index = 1, 4 do
        self.ui["m_selectSp" .. index]:setVisible(false)
    end
    return true
end

function LocalSelectNode:refreshNode()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wcb_area")

    local matchData = self.ctrl:getDataByKey("local")
    local showResult = (matchData.zone ~= "")
    local statistics = {}
    
    for _, obj in ipairs(matchData.statistics) do
        statistics[obj.zone] = obj
    end

    local index = 1
    for zone, data in ipairs4ScatteredT(xmlData) do
        self.ui["m_timeText" .. index]:setString(data.area_time)
        
        if showResult then
            local rate = atoi(statistics[zone].rate) * 100
            self.ui["m_rateText" .. index]:setString(string.format("%.1f%%", rate))
            self:showHeads(index, statistics[zone].head)
        end

        self.idx2zone[tostring(index)] = data.id
        self.zone2Idx[zone] = index

        index = index + 1
    end

    if showResult then
        self.ui.m_okBtn:setVisible(false)
        self.ui.m_titleText:setString(getLang("45000258"))
        self:hideAllSelectNode()
    else
        self.ui.m_okBtn:setVisible(true)
        self.ui.m_titleText:setString(getLang("45000256"))
    end
end

function LocalSelectNode:hideAllSelectNode()
    for index = 1, 4 do
        self.ui["m_selectNode" .. index]:setVisible(false)
    end
end

function LocalSelectNode:showHeads(index, headData)
    local node = self.ui["m_headNode" .. index]
    local count = table.getn(headData)

    local size = node:getContentSize()
    local interval = size.height / 2
    
    -- if count > 4 then interval = size.height / 2 end

    for index, data in ipairs(headData) do
        local info_pic      = data.pic
        local info_picVer   = atoi(data.picVer)
        local info_uid      = data.uid
        
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, "", info_picVer, interval - 2)				
        headIcon:removeChildByTag(666)
        node:addChild(headIcon) 

        local row = index % 5 - 1
        row = row > 0 and row or 0
        local cow = math.ceil(index / 5) - 1

        local x = interval / 2 + row * interval
        local y = size.height - interval / 2 - cow * interval

        headIcon:setPosition(x, y)
    end
end

function LocalSelectNode:onEnterFrame()
    local matchData = self.ctrl:getDataByKey("local")
    local endTime = atoi(matchData.chooseEt) / 1000
    local now = GlobalData:call("getTimeStamp")
    local remain = endTime - now
    
    if remain < 0 then remain = 0 end
    
    self.ui.m_timeLabel:setString(getLang("45000259", format_time(remain)))
end

function LocalSelectNode:onEnter()
    self:onEnterFrame()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    registerScriptObserver(self, self.refreshNode, "msg.craft.chooseTime")
end

function LocalSelectNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "msg.craft.chooseTime")
end

function LocalSelectNode:onClickOk()
    if table.getn(self.sZones) == 2 then
        table.sort(self.sZones)

        local zone = table.concat(self.sZones, ";")
        self.ctrl:chooseTime(zone)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000256"))
    end
end

function LocalSelectNode:onClickRwd()
    local view = Drequire("game.worldCraft.match.WorldCraftRewardView"):create()
    PopupViewController:addPopupInView(view)
end

function LocalSelectNode:chooseTime(index)
    local czone = self.idx2zone[tostring(index)]

    local rmIdx = 0
    for index, zone in ipairs(self.sZones) do
        if zone == czone then
            rmIdx = index
        end
    end

    if rmIdx == 0 then
        if table.getn(self.sZones) == 2 then
            table.remove(self.sZones, 1)
        end

        table.insert(self.sZones, czone)
    else
        table.remove(self.sZones, rmIdx)
    end

    local function beSelected(zone)
        for _, sZone in ipairs(self.sZones) do
            if zone == sZone then
                return true
            end
        end

        return false
    end

    for index = 1, 4 do
        local zone = self.idx2zone[tostring(index)]
        local beSelect = beSelected(zone)
        self.ui["m_selectSp" .. index]:setVisible(beSelect)
    end
end

function LocalSelectNode:onClickZone1()
    self:chooseTime(1)
end

function LocalSelectNode:onClickZone2()
    self:chooseTime(2)
end

function LocalSelectNode:onClickZone3()
    self:chooseTime(3)
end

function LocalSelectNode:onClickZone4()
    self:chooseTime(4)
end

return LocalSelectNode
