local StatisticsView = class("StatisticsView", PopupBaseView)

function StatisticsView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
    Drequire("game.worldCraft.battle.StatisticsView_ui"):create(self, 1)
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    self.tab = 1
    self:initView()
end

function StatisticsView:initView()
    self.ui.m_dialogNode:removeAllChildren()
    self.ui.m_dialogNode:setVisible(false)

    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_dialogNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_dialogNode:addChild(scrollView)

    local k3 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k3"))
    local k4 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k4"))

    local msgLabel = cc.Label:createWithSystemFont(getLang("45000761", CC_CMDITOA(k3), CC_CMDITOA(k4)), "Helvetica", 20, cc.size(viewSize.width,0)) 
    msgLabel:setColor(cc.c3b(236, 220, 170))
    msgLabel:setAnchorPoint(cc.p(0, 0))
    scrollView:addChild(msgLabel)
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight))
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))

    -- self:refreshView()
    self.ctrl:reqStatistics()
end

local function sort(m1, m2)
    return atoi(m2.allPoint) < atoi(m1.allPoint)
end 

function StatisticsView:refreshView(pObj)
    local data = dictToLuaTable(pObj)
    -- local data = self:getTestData()
    -- dump(data, "refreshView", 5)
    self.endTime = atoi(data.endTime) / 1000
    self.sourceData = data.statistics

    for _, user in ipairs(self.sourceData) do
        user.allPoint = atoi(user.point[1]) + atoi(user.point[2])
    end

    table.sort(self.sourceData, sort)

    self:onClickTab1()
end

function StatisticsView:getShowData()
    local showData = {}

    local function open(uid) self:openUser(uid) end
    local function hide(uid) self:hideUser(uid) end

    if self.tab == 1 then
        for _, user in ipairs(self.sourceData) do
            local data = clone(user)
            data.open = false
            data.openCb = open
            data.hideCb = hide
            data.cellType = 0
            table.insert(showData, data)
        end
    elseif self.tab == 2 then
        for _, user in ipairs(self.sourceData) do
            if atoi(user.camp) == 1 then
                local data = clone(user)
                data.open = false
                data.openCb = open
                data.hideCb = hide
                data.cellType = 0
                table.insert(showData, data)
            end
        end
    else
        for _, user in ipairs(self.sourceData) do
            if atoi(user.camp) == 2 then
                local data = clone(user)
                data.open = false
                data.openCb = open
                data.hideCb = hide
                data.cellType = 0
                table.insert(showData, data)
            end
        end
    end

    return showData
end

function StatisticsView:openUser(uid)
    for index, data in ipairs(self.showData) do
        if data.uid == uid then
            local source = clone(data)
            source.cellType = 1
            source.source1 = atoi(data.point[1])
            source.source2 = atoi(data.point[2])
            table.insert(self.showData, index + 1, source)
            break
        end
    end

    local min = self.ui.m_listView:minContainerOffset()
    local max = self.ui.m_listView:maxContainerOffset()
    local offset = self.ui.m_listView:getContentOffset()
    -- dump(min, "min before")
    -- dump(max, "max before")
    -- dump(offset, "offset before")

    self.ui:setTableViewDataSource("m_listView", self.showData)


    local amin = self.ui.m_listView:minContainerOffset()
    local amax = self.ui.m_listView:maxContainerOffset()
    local aoffset = self.ui.m_listView:getContentOffset()


    -- dump(amin, "amin after")
    -- dump(amax, "amax after")
    -- dump(aoffset, "aoffset after")

    -- if min.y < 0 then
    -- -- if offset.y > 0 then
    -- --     offset.y = offset.y + 70
    -- -- else
      if amin.y > 0 then
        offset = amin
    elseif math.abs(offset.y) < 70 then
        offset = amax
    else
        -- offset = min
        offset.y = offset.y - 70
    end
    -- end
    -- end
    -- if offset.y < amin.y then offset.y = amin.y end
    -- if offset.y > amax.y then offset.y = amax.y end
    self.ui.m_listView:setContentOffset(offset)
end

function StatisticsView:hideUser(uid)
    local rmIdx = 0
    for index, data in ipairs(self.showData) do
        if data.uid == uid and data.cellType > 0 then
            rmIdx = index
            break
        end
    end

    table.remove(self.showData, rmIdx)

    local min = self.ui.m_listView:minContainerOffset()
    local max = self.ui.m_listView:maxContainerOffset()
    local offset = self.ui.m_listView:getContentOffset()
    -- dump(min, "min before")
    -- dump(max, "max before")
    -- dump(offset, "offset before")

    self.ui:setTableViewDataSource("m_listView", self.showData)

    local amin = self.ui.m_listView:minContainerOffset()
    local amax = self.ui.m_listView:maxContainerOffset()
    local aoffset = self.ui.m_listView:getContentOffset()

    -- dump(amin, "amin after")
    -- dump(amax, "amax after")
    -- dump(aoffset, "aoffset after")
        -- offset.y = offset.y + 70

    if amin.y > 0 then
        offset = amin
    elseif math.abs(offset.y) < 70 then
        offset = amax
    else
        -- offset = min
        offset.y = offset.y + 70
    end

    -- if offset.y < amin.y then offset.y = amin.y end
    -- if offset.y > amax.y then offset.y = amax.y end
    self.ui.m_listView:setContentOffset(offset)
end

function StatisticsView:switchPage()
    self.ui.m_listView._saveOriginOffset = false

    if self.tab == 1 or self.tab == 2 or self.tab == 3 then
        self.showData = self:getShowData()
        self.ui:setTableViewDataSource("m_listView", self.showData)
        self.ui.m_dialogNode:setVisible(false)
        self.ui.m_introNode:setVisible(false)
        self.ui.m_bottomNode:setVisible(true)
    else
        self.ui:setTableViewDataSource("m_listView", {})
        self.ui.m_dialogNode:setVisible(true)
        self.ui.m_introNode:setVisible(true)
        self.ui.m_bottomNode:setVisible(false)
    end

    -- self.ui.m_listView._saveOriginOffset = true
end

function StatisticsView:getTestData()
    local data = {}
    data.statistics = {}

    data.endTime = WorldController:call("getTime") + 24 * 60 * 60 * 1000

    for index = 1, 20 do
        local unit = {}
        unit.name = tostring(index) .. "号机器人"
        unit.point = {
            math.random(1, 100),
            math.random(1, 100),
        }
        unit.camp = math.random(1, 2)

        table.insert(data.statistics, unit)
    end

    return data
end

function StatisticsView:onEnterFrame(dt)
    if self.endTime then
        local now = GlobalData:call("getTimeStamp")
        local remain = self.endTime - now
        Dprint("remain", remain)
        if remain > 0 then
            self.ui.m_tipTxt:setString(getLang("140148"))
            self.ui.m_timeTxt:setString(getLang("140060", format_time(remain)))
        else
            self.ui.m_tipTxt:setString("")
            self.ui.m_timeTxt:setString(getLang("45000723"))
        end
    end
end

function StatisticsView:onEnter()
    registerScriptObserver(self, self.refreshView, "msg.craft.statistics")
    

    local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function StatisticsView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)

    unregisterScriptObserver(self, "msg.craft.statistics")
end

function StatisticsView:onClickTab1()
    self.tab = 1
    self:switchPage()
end

function StatisticsView:onClickTab2()
    self.tab = 2
    self:switchPage()
end

function StatisticsView:onClickTab3()
    self.tab = 3
    self:switchPage()
end

function StatisticsView:onClickTab4()
    self.tab = 4
    self:switchPage()
end

function StatisticsView:onClickLeave()
    local function confirm() self.ctrl:leaveBattle() end
    local cdTime = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k2")
    YesNoDialog:call("showYesNoFun", getLang("45000757", cdTime), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

return StatisticsView
