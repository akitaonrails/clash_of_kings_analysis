local GroupSelectNode = class("GroupSelectNode", cc.Layer)

function GroupSelectNode:create(size)
    local node = GroupSelectNode.new()
    Drequire("game.worldCraft.match.GroupSelectNode_ui"):create(node, 0, size)
    if node:initNode() then return node end
end

function GroupSelectNode:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
    self.idx2zone = {}
    self.idx2time = {}
end

function GroupSelectNode:initNode()
    self:refreshNode()
    return true
end

function GroupSelectNode:refreshNode()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wcb_area")

    local groupData = self.ctrl:getDataByKey("group")
    local showResult = (groupData.zone ~= "")
    
    local zoneData = {}
    local timeData = {}

    for _, obj in ipairs(groupData.zones) do
        zoneData[obj.zone] = obj.left
        timeData[obj.zone] = atoi(obj.time) / 1000
    end

    local index = 1
    for zone, data in ipairs4ScatteredT(xmlData) do
        self.ui["m_nameText" .. index]:setString(getLang(data.name))
        self.ui["m_timeText" .. index]:setString(data.area_time)
        
        local icon = CCLoadSprite:call("createSprite", data.icon .. ".png")
        self.ui["m_iconNode" .. index]:removeAllChildren()
        self.ui["m_iconNode" .. index]:addChild(icon)

        CCCommonUtilsForLua:setSpriteMaxSize(icon, 58)

        local left = atoi(zoneData[zone])
        self.ui["m_leftText" .. index]:setString(getLang("45000288", tostring(left)))

        if showResult then
            if zone == groupData.zone then
                self.ui["m_applyBtn" .. index]:setEnabled(false)
                CCCommonUtilsForLua:setButtonTitle(self.ui["m_applyBtn" .. index], getLang("45000290"))
            else
                self.ui["m_applyBtn" .. index]:setEnabled(false)
            end
        else
            self.ui["m_applyBtn" .. index]:setEnabled(left > 0)
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_applyBtn" .. index], getLang("45000289"))   
        end

        self.idx2zone[tostring(index)] = zone
        self.idx2time[index] = timeData[zone]
        
        index = index + 1
    end

    if showResult then
        self.ui.m_titleText:setString(getLang("45000258"))
    else
        self.ui.m_titleText:setString(getLang("45000283"))
    end
end

function GroupSelectNode:onEnterFrame()
    local matchData = self.ctrl:getDataByKey("group")
    local endTime = atoi(matchData.chooseEt) / 1000
    local now = GlobalData:call("getTimeStamp")
    local remain = endTime - now
    
    if remain < 0 then remain = 0 end
    
    self.ui.m_timeLabel:setString(getLang("45000259", format_time(remain)))

    for index, time in ipairs(self.idx2time) do
        if now > time then
            self.ui["m_applyBtn" .. index]:setVisible(true)
            self.ui["m_timeLabel" .. index]:setVisible(false)
        else
            self.ui["m_applyBtn" .. index]:setVisible(false)
            self.ui["m_timeLabel" .. index]:setVisible(true)
            self.ui["m_timeLabel" .. index]:setString(format_time(time - now))
        end
    end
end

function GroupSelectNode:onEnter()
    self:onEnterFrame()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    registerScriptObserver(self, self.refreshNode, "msg.craft.chooseZone")
end

function GroupSelectNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "msg.craft.chooseZone")
end

function GroupSelectNode:onClickRwd()
    local view = Drequire("game.worldCraft.match.WorldCraftRewardView"):create()
    PopupViewController:addPopupInView(view)
end

function GroupSelectNode:applyZone(index)
    local czone = self.idx2zone[tostring(index)]
    self.ctrl:chooseZone(czone)
end

function GroupSelectNode:onClickApply1()
    self:applyZone(1)
end

function GroupSelectNode:onClickApply2()
    self:applyZone(2)
end

function GroupSelectNode:onClickApply3()
    self:applyZone(3)
end

function GroupSelectNode:onClickApply4()
    self:applyZone(4)
end

return GroupSelectNode
