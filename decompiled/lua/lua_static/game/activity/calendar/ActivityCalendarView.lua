local ActivityCalendarView = class("ActivityCalendarView", PopupBaseView)

local ActivityEnum = 
{
    "57000", --限时活动 --通过old_score开关 和 最强王国 切换
    "57155", --最强王国
    "57002", --黑骑士来袭
    "57102", --多日目标
    "57337", --世界Boss 57084
    "57338", --狂龙之灾 57101
    "57105", --忠诚的流亡者 
    "57091", --幸运日
    "57386",--荣耀之路
}




local Monday = "Mon"
local Tuesday = "Tue"
local Wednesday = "Wed"
local Thursday = "Thu"
local Friday = "Fri"
local Saturday = "Sat"
local Sunday = "Sun"

--const
local secondsPerDay = 86400
-- local showDays = 15
local showDays
--const_ui
local unitWidth
local unitHeight
local enumHeight


local CalendarVersion = 1


local function arrayToMap(tbl)
    local map = {}
    for _, actId in ipairs(tbl) do
        if actId ~= "-1" then
            map[actId] = 1
        end
    end
    return map
end


function ActivityCalendarView:create()

    local size_cfg = ActivityCalendarCtrlInst:getUISize()
    unitWidth = size_cfg.unitWidth
    unitHeight = size_cfg.unitHeight
    enumHeight = size_cfg.enumHeight
    showDays = ActivityCalendarCtrlInst:getShowDays()


    local view = ActivityCalendarView.new()
    view:initView()
    return view
end

function ActivityCalendarView:ctor()
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("doResourceByCommonIndex", 500, true)
    CCLoadSprite:call("loadDynamicResourceByName", "Calendar_face")
    
    Drequire("game.activity.calendar.ActivityCalendarView_ui"):create(self, 1)

    self.m_uid = GlobalData:call("getPlayerInfo"):getProperty("uid")

    self.m_date = 0
    self.m_sIdx = 0
    self.firstDay = {}
    self.enumData = {}
    self.dateData = {}
    self.sourceData = {}
    self.showAni = false
    self.newAct = {}
    self.oldAct = {}
    self.noAct = {}
end

function ActivityCalendarView:initUI()
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_BOTH)                                                                                                                                                                                                                                                                                                                                                                                                   
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll1(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable1(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex1(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView1(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.ui.m_listNode:setLocalZOrder(100)
    
    self.m_enumView = cc.TableView:create(self.ui.m_enumNode:getContentSize())
    -- self.m_enumView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)                                                                                                                                                                                                                                                                                                                                                                                                
	self.m_enumView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)                                                                                                                                                                                                                                                                                                                                                                                                
	self.m_enumView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_enumView:setDelegate()
    self.m_enumView:registerScriptHandler(function(tab) return self:scrollViewDidScroll2(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             
	self.m_enumView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable2(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_enumView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex2(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_enumView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView2(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    -- self.m_enumView:registerScriptHandler(function(tab, cell) return self:tableCellTouched2(tab, cell) end, cc.TABLECELL_TOUCHED)
    self.ui.m_enumNode:addChild(self.m_enumView)
end

function ActivityCalendarView:initView()
    self:initUI()

    local serverOpenTimeForUser = GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    serverOpenTimeForUser = serverOpenTimeForUser - (serverOpenTimeForUser % secondsPerDay) 
    
    local now = GlobalData:call("getTimeStamp")
    now = now - now % secondsPerDay
    local passDays = (now - serverOpenTimeForUser) % secondsPerDay
    local old_score = CCCommonUtilsForLua:isFunOpenByKey("old_score")
    --%a	一星期中天数的简写 
    --%b	月份的简写
    --%d	一个月中的第几天
    --%W	一年中的第几个星期
    local mark = os.date("!%a;%b;%d;%W", now)
    local solts = splitString(mark, ";")
    local processing = true
    if solts[1] == Sunday then processing = false end
    self.whichWeek = atoi(solts[4])

    self.kingdomWarprocessing = true
    local stage = FortressController.getInstance():getCurStage()
    if stage < 3 then self.kingdomWarprocessing = false end

    for index, actId in ipairs(ActivityEnum) do
        if actId == "57000" then
           if old_score == false then table.insert(self.enumData, actId) end
        elseif actId == "57002" then
            --开服大于等于28天显示
            if passDays + showDays >= 28 then table.insert(self.enumData, actId) end
        elseif actId == "57155" then
            if old_score == true and processing then table.insert(self.enumData, actId) end
        elseif actId == "57105" then 
            if CCCommonUtilsForLua:isFunOpenByKey("revive_event") then
                table.insert(self.enumData, actId)
            end
        elseif actId == "57386" then
            --【Awen】去掉日历活动中的荣耀之路入口
            if require("game.activity.HonorRoad.HonorRoadController"):getInstance():isOpen() then
                CCUserDefault:sharedUserDefault():setStringForKey("CalendarMarkToday" .. self.m_uid, "")
                CCUserDefault:sharedUserDefault():flush()
                --table.insert(self.enumData, actId)
            end
        else
            table.insert(self.enumData, actId)
        end
    end


    local record = CCUserDefault:sharedUserDefault():getStringForKey("CalendarMark" .. self.m_uid, "")
    -- if record ~= "" and record ~= mark then self.showAni = true end
    CCUserDefault:sharedUserDefault():setStringForKey("CalendarMark" .. self.m_uid, mark)
    CCUserDefault:sharedUserDefault():flush()

    local function sort(a, b) 
        if a == "-1" and b ~= "-1" then
            return false
        elseif a ~= "-1" and b == "-1" then
            return true
        else
            return a < b
        end
    end

    self.todayAct = self:getActTable(now, 0)
    table.sort(self.todayAct, sort)
    self:sortEnumByNowAct()
   
    self:checkData(now)
    
    local function selectDate(cell)
        if self.m_date == cell:getIdx() then
            return true
        else
            return false
        end
    end

    local function selectAct(cell)
        -- if self.m_date == cell:getDate() then
        --     return true, self.m_sIdx
        -- else
        --     return false, -1
        -- end
    end

    local begin = self.showAni and -1 or 0
    -- begin = -4
    for index = begin, showDays - 1 do
        local time = now + index * secondsPerDay
        local mark = os.date("!%a;%m;%d;%w", time)
        local aTab = self:getActTable(time, index)
        aTab.date = index
        aTab.mark = mark
        aTab.selectCb = selectAct
        table.insert(self.sourceData, aTab)

        table.insert(self.dateData, { date = mark, selectCb = selectDate} )
    end

    self.sourceData = self:transposData(self.sourceData)
    for k,v in ipairs(self.sourceData) do
        self.dateData[k].actId = self:findActId(v)
    end
    
    self.m_enumView:reloadData()
    self.m_tableView:reloadData()
    self.ui:setTableViewDataSource("m_dateView", self.sourceData)
    self.m_enumView:setBounceable(false)
    self.m_tableView:setBounceable(false)
    self.ui.m_dateView:setBounceable(false)
    self.ui.m_dateView:setTouchEnabled(false)

    --it seems that tableView don't support both direction
    local size = self.m_tableView:getContentSize()
    self.m_tableView:setContentSize(cc.size(#self.enumData * unitWidth, size.height))
    self.ui.m_mainTitle:setString(getLang("500093"))

    --过天过渡动画
    -- if self.showAni then self:showTransition(now, selectDate, selectAct) end
end

function ActivityCalendarView:findActId( aTab )
    for k,v in pairs(aTab) do
        if type(k) == "number" and v ~= "-1" then
            return v
        end
    end
    return "-1"
end

function ActivityCalendarView:transposData( tbl )
    local res = {}
    local temps = {}
    for k,v in ipairs(tbl) do
        for k2,v2 in pairs(v) do
            if type(k2) == "number" then
                res[k2] = res[k2] or {}
                table.insert(res[k2],v2)

                if not temps[k2] then
                    temps[k2] = true

                    for k3,v3 in pairs(v) do
                        if type(k3) ~= 'number' then
                            res[k2][k3] = v3
                        end
                    end

                end
            end
        end
    end

    res = ActivityCalendarCtrlInst:handleCalendarData(res)

    return res
end

function ActivityCalendarView:checkData(now)
    if self.showAni then
        self.m_date = -1
        self.m_sIdx = -1

        self.yesteAct = self:getActTable(now - secondsPerDay, -1)
        local map = arrayToMap(self.yesteAct)
        
        for _, actId in ipairs(self.todayAct) do
            if actId ~= "-1" then
                if map[actId] ~= 1 then
                    table.insert(self.newAct, actId)
                else
                    table.insert(self.oldAct, actId)
                end
            else
                table.insert(self.noAct, actId)
            end
        end

        self.finalAct = {}
        local function foreach(t)
            for _, actId in ipairs(t or {}) do
                table.insert(self.finalAct, actId)
            end
        end
        foreach(self.newAct)
        foreach(self.oldAct)
        foreach(self.noAct)

        local newMark = table.concat(self.newAct, ";")
        CCUserDefault:sharedUserDefault():setStringForKey("CalendarMarkNew" .. self.m_uid, newMark)
        CCUserDefault:sharedUserDefault():flush()
    else
        local todayMark = CCUserDefault:sharedUserDefault():getStringForKey("CalendarMarkToday" .. self.m_uid, "")
        if todayMark ~= "" then self.enumData = splitString(todayMark, ";") end

        local newMark = CCUserDefault:sharedUserDefault():getStringForKey("CalendarMarkNew" .. self.m_uid, "")
        if newMark ~= "" then self.newAct = splitString(newMark, ";") end
    end
end

function ActivityCalendarView:sortEnumByNowAct()
    local tmap = arrayToMap(self.todayAct)
    local function sortEnum(before, next)
        local a = tmap[before]
        local b = tmap[next]
        if a and b then
            if a ~= 1 and b == 1 then
                return false
            elseif a == 1 and b ~= 1 then
                return true
            else
                --return before < next
                --按照权重值排序
                local beforeWeight = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", before ,"para13")
                local nextWeight = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", next ,"para13")
                if beforeWeight == "" then
                    beforeWeight = 10000
                end
                if  nextWeight == "" then
                    nextWeight = 10000
                end

                return tonumber(beforeWeight) < tonumber(nextWeight)              
            end
        elseif a then
            return true
        elseif b then
            return false
        else
            return false
        end
    end
    table.sort(self.enumData, sortEnum)
end

function ActivityCalendarView:sortEnumByNewAct()
    local nmap = arrayToMap(self.newAct)
    local function sortEnum(before, next)
        local a = nmap[before]
        local b = nmap[next]
        if a and b then
            if a ~= 1 and b == 1 then
                return false
            elseif a == 1 and b ~= 1 then
                return true
            else
                 --按照权重值排序
                local beforeWeight = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", before ,"para13")
                local nextWeight = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", next ,"para13")
                  if beforeWeight == "" then
                    beforeWeight = 10000
                end
                if  nextWeight == "" then
                    nextWeight = 10000
                end
                return tonumber(beforeWeight) < tonumber(nextWeight)   
                --return before < next
            end
        elseif a then
            return true
        elseif b then
            return false
        else
            return false
        end
    end
    table.sort(self.enumData, sortEnum)
end

function ActivityCalendarView:showTransition(now, selectDate, selectAct)
    local aniNode = cc.Node:create()
    self:addChild(aniNode)
    self.m_tableView:setTouchEnabled(false)
    self.m_enumView:setTouchEnabled(false)
    
    local delay1 = cc.DelayTime:create(0.4)
    local function callback1()
        self.stopMove = true
        local min = self.m_tableView:minContainerOffset()
        self.m_tableView:setContentOffsetInDuration(ccp(0, min.y + unitHeight), 0.8)

        local min = self.ui.m_dateView:minContainerOffset()
        self.ui.m_dateView:setContentOffsetInDuration(ccp(0, min.y + unitHeight), 0.8)

    end
    local fun1 = cc.CallFunc:create(callback1)
    local function callback15()
        self:sortEnumByNewAct()
        self:sortEnumByNowAct()
        
        local tMark = table.concat(self.enumData, ";")
        CCUserDefault:sharedUserDefault():setStringForKey("CalendarMarkToday" .. self.m_uid, tMark)
        CCUserDefault:sharedUserDefault():flush()

        local tmap = {}
        for index, actId in ipairs(self.enumData) do
            tmap[actId] = index - 1
        end
        local param = luaToDict(tmap)
        CCSafeNotificationCenter:postNotification("calendar.runAnimation", param)
    end
    local fun15 = cc.CallFunc:create(callback15)
    local delay15 = cc.DelayTime:create(1)
    local delay2 = cc.DelayTime:create(1.2)
    local function callback2()
        self.sourceData = {}
        self.dateData = {}
        self.firstDay = {}

        for index = 0, showDays do
            local time = now + index * secondsPerDay
            local mark = os.date("!%a;%b;%d", time)
            local aTab = self:getActTable(time, index)
            aTab.date = index
            aTab.mark = mark
            aTab.selectCb = selectAct
            table.insert(self.sourceData, aTab)
            table.insert(self.dateData, { date = mark, selectCb = selectDate})
        end

        self.m_date = 0
        self.m_sIdx = 0
        
        self.m_tableView:setTouchEnabled(true)
        self.m_enumView:setTouchEnabled(true)
        self.m_tableView:reloadData()
        self.m_enumView:reloadData()
        self.ui:setTableViewDataSource("m_dateView", self.dateData)

        local size = self.m_tableView:getContentSize()
        self.m_tableView:setContentSize(cc.size(#self.enumData * unitWidth, size.height))
        self.m_tableView:updateInset()

        self.showAni = false
        self.stopMove = false
        aniNode:removeFromParent()
    end
    local fun2 = cc.CallFunc:create(callback2)
    local seq = cc.Sequence:create(delay1, fun1, delay15, fun15, delay2, fun2)
    aniNode:runAction(seq)
end

function ActivityCalendarView:getActTable(time, whichDay)
    local actTable = {}
    local mark = os.date("!%a;%b;%d;%Y;%W", time)
    local slots = splitString(mark, ";")
    local dayOfWeek = slots[1] --星期几 Thur
    local monthOfYear = slots[2] --几月份 Mar
    local dayOfMonth = slots[3] --第几天 27
    local yearOfCentury = slots[4] -- 完整年份 2027
    local whichWeek = atoi(slots[5]) --第几周 0~52
 
    local serverOpenTimeForUser = GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    serverOpenTimeForUser = serverOpenTimeForUser - serverOpenTimeForUser % secondsPerDay

    local passDays = math.ceil((time - serverOpenTimeForUser) / secondsPerDay)

    --一星期中的第几天	(3)[0 - 6 = 星期天 - 星期六]
    local dayOfWeekOpen = os.date("!%w", serverOpenTimeForUser)
    if dayOfWeekOpen == 0 then dayOfWeekOpen = 7 end
    local specialDayEnd = 15 - dayOfWeekOpen
    local inSpecial = passDays < specialDayEnd

    --限时活动服务器开服3天后开启，首周根据开服时间保证至少3天，倒至周五结束，之后周一开启活动，周日结束，隔周再次开启，依次循环。
    --特殊状态开始以及结束天数
    local speicalBegin = 3
    local speicalEnd = 12 - (dayOfWeekOpen - 1)

    --限时活动开启周
    local workWeek = false
    --限时活动冷却周
    local freeWeek = false

    if not inSpecial then
        local odd = (passDays - specialDayEnd + 1) % 14
        if odd >= 1 and odd <= 7 then
            workWeek = true
            freeWeek = false
        else
            workWeek = false
            freeWeek = true
        end
    end

    for index, actId in ipairs(self.enumData) do 
        local default = "-1"
        if actId == "57000" then
            if workWeek == true  or (speicalBegin <= passDays and speicalEnd > passDays) then
                default = actId
            end
        elseif actId == "57155" then
            if dayOfWeek ~= Sunday then
                if self.kingdomWarprocessing then
                    if (math.abs(self.whichWeek - whichWeek) % 2 == 0) then
                        default = actId
                    end
                else
                    if (math.abs(self.whichWeek - whichWeek) % 2 == 1) then
                        default = actId
                    end
                end
            end
        elseif actId == "57002" then
            if passDays >= 28 and freeWeek == true and (dayOfWeek == Monday or dayOfWeek == Thursday) then
                default = actId
            end
        elseif actId == "57102" then
            if  passDays >= 3 and self:haveActivityThisDay(actId, time) then default = actId end
        elseif actId == "57337" then
            default = actId
        elseif actId == "57338" then
            default = actId
        elseif actId == "57105" then
            default = actId
        elseif actId == "57091" then
            if dayOfWeek ~= Tuesday then default = actId end
        elseif actId == "57386" then            
            default = actId
        end

        if default ~= "-1"  and (not self.firstDay[default]) and whichDay > -1 then self.firstDay[default] = whichDay end
        
        table.insert(actTable, default)
    end

    return actTable
end

function ActivityCalendarView:haveActivityThisDay(actId, time)
    local aobj = ActivityController:call("getActObj", actId)
    if aobj then
        local startTime = aobj:getProperty("startTime")
        local endTime = aobj:getProperty("endTime")

        startTime = startTime - startTime % secondsPerDay
        if endTime %secondsPerDay ~= 0 then
            endTime = endTime + secondsPerDay - endTime % secondsPerDay 
        end
        return startTime <= time and time < endTime
    else
        return false
    end
end

function ActivityCalendarView:onTouchBegan(x, y)
    self.m_offset = self.m_tableView:getContentOffset()
    self.touchPoint = ccp(x, y)
    self.horizontal = false
    self.vertical = false
    return true
end

function ActivityCalendarView:onTouchMoved(x, y)
    local distance = ccpDistance(self.touchPoint, ccp(x,y))
    if distance > 10 then
        if self.horizontal == false and self.vertical == false then
            if math.abs(x - self.touchPoint.x) > math.abs(y - self.touchPoint.y) then
                self.horizontal = true
                self.vertical = false
            else
                self.horizontal = false
                self.vertical = true
            end
        end
    end
end

function ActivityCalendarView:onTouchEnded(x, y)

end

function ActivityCalendarView:scrollViewDidScroll1(tabView)
    if not self.m_offset then return end
    if self.stopMove then return end

    local off = self.m_tableView:getContentOffset()

    if self.vertical then off.x = self.m_offset.x end
    if self.horizontal then off.y = self.m_offset.y end
    
    self.stopMove = true
    self.m_tableView:setContentOffset(off)
    self.stopMove = false

    if self.horizontal and self.m_enumView.getContentOffset  then
        local eOff = self.m_enumView:getContentOffset()
        eOff.x = off.x
        self.stopMove = true
        self.m_enumView:setContentOffset(eOff)
        self.stopMove = false
    end
    
    if self.vertical and self.ui.m_dateView.getContentOffset then
        local dOff = self.ui.m_dateView:getContentOffset()
        dOff.y = off.y
        self.ui.m_dateView:setContentOffset(dOff)
    end
end

function ActivityCalendarView:scrollViewDidScroll2(tabView)
    if self.stopMove then return end

    local off = self.m_enumView:getContentOffset()
    self.m_enumView:getContainer():setPosition(off)

    local cOff = self.m_tableView:getContentOffset()
    cOff.x = off.x
    self.m_tableView:getContainer():setPosition(cOff)
end

function ActivityCalendarView:onEnter()
    UIComponent:call("showPopupView", 1)

    if self.showAni == false then
        self.m_tableView:setTouchEnabled(false)
        self.m_tableView:setTouchEnabled(true)
    end
end

function ActivityCalendarView:onExit()

end

function ActivityCalendarView:cellSizeForTable1(tabView, idx)
    return showDays * unitWidth, unitHeight
end

function ActivityCalendarView:tableCellAtIndex1(tabView, idx)
    if idx >= table.getn(self.sourceData) then return end
    local cell = tabView:dequeueCell()
    if not cell then
        local node = Drequire("game.activity.calendar.ActivityCalendarCell3"):create(#self.dateData * unitWidth, unitHeight)
        node:setTag(666)
        cell = cc.TableViewCell:create()
        cell:addChild(node)
    end

    local node = cell:getChildByTag(666)
    if node then node:refreshCell(self.sourceData[idx + 1], idx) end
    return cell
end

function ActivityCalendarView:numberOfCellsInTableView1(tabView)
    return #self.sourceData
end

function ActivityCalendarView:cellSizeForTable2(tabView, idx)
    return unitWidth, enumHeight
end

function ActivityCalendarView:tableCellAtIndex2(tabView, idx)
    if idx >= #self.dateData then 
        return 
    end

    local cell = tabView:dequeueCell()
    if not cell then
        cell = Drequire("game.activity.calendar.ActivityCalendarCell1"):create()
    end
    
    local function select(cell)
        --wtf 刷新的时候重新赋值 不然拖着拖着会改变 = =
        if self.m_sIdx == cell:getIdx() then
            self.selectCell = cell
            return true
        else
            return false
        end
    end

    local nmap = arrayToMap(self.newAct)
    local function isNewAct(actId) return nmap[actId] == 1 end

    -- local actId = self.enumData[idx + 1]
    -- local data = { ["actId"] = actId, selectCb = select, newCb = isNewAct}

    local dateData = self.dateData[idx + 1]
    -- local data = { ["actId"] = actId, selectCb = select, newCb = isNewAct}

    cell:refreshCell(dateData, idx)
    return cell
end

function ActivityCalendarView:numberOfCellsInTableView2(tabView)
    return #self.dateData
end

function ActivityCalendarView:tableCellTouched2(tabView, cell)
    if self.selectCell then self.selectCell:unSelect() end
    self.m_sIdx = cell:getIdx()
    self.selectCell = cell
    self.selectCell:select()
    self.m_date = self.firstDay[cell:getActId()]
    
    CCSafeNotificationCenter:postNotification("calendar.select")

    if self.m_date then
        local aniNode = cc.Node:create()
        self:addChild(aniNode)
        self.m_tableView:setTouchEnabled(false)
        self.m_enumView:setTouchEnabled(false)
        
        local delay1 = cc.DelayTime:create(0.25)
        local function callback1()
            self.stopMove = true

            local min = self.m_tableView:minContainerOffset()
            local max = self.m_tableView:maxContainerOffset()
            local off = self.m_tableView:getContentOffset()
            local dst = ccp(off.x, min.y + self.m_date * unitHeight)
            if dst.y > max.y then dst.y = max.y end
            self.m_tableView:setContentOffsetInDuration(dst, 0.1)

            local min = self.ui.m_dateView:minContainerOffset()
            local max = self.ui.m_dateView:maxContainerOffset()
            local dst = ccp(0, min.y + self.m_date * unitHeight)
            if dst.y > max.y then dst.y = max.y end
            self.ui.m_dateView:setContentOffsetInDuration(dst, 0.1)
        end
        local fun1 = cc.CallFunc:create(callback1)
        local function callback2()
            self.stopMove = false
            self.m_tableView:setTouchEnabled(true)
            self.m_enumView:setTouchEnabled(true)
            aniNode:removeFromParent()
        end
        local fun2 = cc.CallFunc:create(callback2)
        local seq = cc.Sequence:create(fun1, delay1, fun2)
        aniNode:runAction(seq)

        --弹出 活动奖励
         local actId = cell:getActId()
        if actId ~= "-1" then
            --跳转详情界面
             local view = Drequire("game.activity.calendar.CalendarActivityDetailView"):create(actId)
             PopupViewController:addPopupView(view)
           
        end

    end
end

return ActivityCalendarView
