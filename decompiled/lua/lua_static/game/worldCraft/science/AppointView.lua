local AppointView = class("AppointView", PopupBaseView)

function AppointView:ctor()
    Drequire("game.worldCraft.science.AppointView_ui"):create(self, 1)
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    self.appointUid = ""
    
    self:initView()
end

function AppointView:initView()
    registerTouchHandler(self)
    self.ctrl:reqMemberData()
    addLoadingAni(self.ui.m_loadingNode)
end

local function sort(m1, m2)
    return atoi(m2.power) < atoi(m1.power)
end

function AppointView:refreshView(param)
    removeLoadingAni(self.ui.m_loadingNode)
    
    local data = dictToLuaTable(param)
    -- dump(data, "refreshView")

    local function selectCb(uid) return self.appointUid == uid end

    if data.player and table.getn(data.player) > 0 then
        table.sort(data.player, sort)

        for _, user in ipairs(data.player) do
            user.scb = selectCb
        end

        self.ui:setTableViewDataSource("m_listView", data.player)
    else
        self.ui.m_noDataText:setString(getLang("45000847"))
    end
end

function AppointView:onEnterFrame()
    local curTime = getWorldTime()
    local protectTime = ActivityController:call("getInstance"):getProperty("ckfProtectTime")

    local remain = protectTime - curTime
    if remain > 0 then
        self.ui.m_timeLabel:setString(getLang("45000818", format_time(remain)))
    else
        self:call("closeSelf")
    end
end

function AppointView:onEnter()
	local function update(dt) self:onEnterFrame(dt) end
	self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
   
    registerScriptObserver(self, self.refreshView, "msg.craft.member")

    self:onEnterFrame(0)
end

function AppointView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "msg.craft.member")
end

function AppointView:tableCellTouched(tab, cell)
    if cell and cell.info and cell.info.uid then
        self.appointUid = cell.info.uid
        CCSafeNotificationCenter:postNotification("msg.craft.select")
    end
end

function AppointView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function AppointView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self:call("closeSelf")
end

function AppointView:onClickAppoint()
    self.ctrl:appointSciMan(self.appointUid)
    self:call("closeSelf")
end

function AppointView:onClickLater()
    self:call("closeSelf")
end

return AppointView