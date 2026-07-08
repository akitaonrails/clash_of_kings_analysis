local CheckApplyView = class("CheckApplyView", PopupBaseView)

function CheckApplyView:create()
    return CheckApplyView.new()
end

function CheckApplyView:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
    self.nowCnt = 0
    self.maxCnt = 0
    self.applys = {}

    Drequire("game.worldCraft.match.CheckApplyView_ui"):create(self, 1)
    self:initView()
end

function CheckApplyView:reqData()
    self.ctrl:reqApplyList()
end

function CheckApplyView:initView()
    self:reqData()  
    registerTouchHandler(self)
    return true
end

local function sort(a1, a2)
    return atoi(a2.power) < atoi(a1.power)
end

function CheckApplyView:refreshView(param)
    local data = dictToLuaTable(param)
    if data.max then self.maxCnt = atoi(data.max) end
    if data.now then self.nowCnt = atoi(data.now) end

    if data.applys and table.getn(data.applys) > 0 then
        self.applys = data.applys
        table.sort(self.applys, sort)

        local function agreeCallback(uuid) self:agreeApply(uuid) end
        local function refuseCallback(uuid) self:refuseApply(uuid) end

        for _, apply in ipairs(self.applys) do
            apply.agreeCb = agreeCallback
            apply.refuseCb = refuseCallback
        end

        self.ui:setTableViewDataSource("m_listView", data.applys)
    else
        self.ui.m_noDataLabel:setString(getLang("45000333"))
    end

    self.ui.m_memberCntLabel:setString(getLang("45000322", self.nowCnt, self.maxCnt))
end

function CheckApplyView:agreeApplyHandler(param)
    local data = dictToLuaTable(param)
    
    local agreeUuid = data.infoDic.uuid
    if data.now then self.nowCnt = atoi(data.now) end

    local rmIdx = 0
    for index, apply in ipairs(self.applys) do
        if apply.uuid == agreeUuid then
            rmIdx = index
            break
        end
    end

    table.remove(self.applys, rmIdx)

    if self.applys then
        self.ui:setTableViewDataSource("m_listView", self.applys)
    end

    if table.getn(self.applys) == 0 then
        self.ui.m_noDataLabel:setString(getLang("45000333"))
    end

    self.ui.m_memberCntLabel:setString(getLang("45000322", self.nowCnt, self.maxCnt))
end

function CheckApplyView:refuseApplyHandler(param)
    local data = dictToLuaTable(param)

    local refuseUuid = data.infoDic.uuid
    local refuseAll = (data.infoDic.all == "1" or data.infoDic.all == true)

    if refuseAll then
        self.applys = {}
    else
        local rmIdx = 0
        for index, apply in ipairs(self.applys) do
            if apply.uuid == refuseUuid then
                rmIdx = index
                break
            end
        end

        table.remove(self.applys, rmIdx)
    end

    if self.applys then
        self.ui:setTableViewDataSource("m_listView", self.applys)
    end

    if table.getn(self.applys) == 0 then
        self.ui.m_noDataLabel:setString(getLang("45000333"))
    end
end

function CheckApplyView:onEnter()
    registerScriptObserver(self, self.refreshView, "msg.craft.applyList")
    registerScriptObserver(self, self.agreeApplyHandler, "msg.craft.agreeApply")
    registerScriptObserver(self, self.refuseApplyHandler, "msg.craft.refuseApply")
end

function CheckApplyView:onExit()
    unregisterScriptObserver(self, "msg.craft.applyList")
    unregisterScriptObserver(self, "msg.craft.agreeApply")
    unregisterScriptObserver(self, "msg.craft.refuseApply")

    CCSafeNotificationCenter:postNotification("msg.craft.checkApplyExit")
end

function CheckApplyView:agreeApply(uuid)
    if self.nowCnt < self.maxCnt then
        self:doAgreeApply(uuid)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000335"))
    end
end

function CheckApplyView:doAgreeApply(uuid)
    self.ctrl:agreeApply(uuid)
end

function CheckApplyView:refuseApply(uuid)
    self.ctrl:refuseApply(uuid, false)
end

function CheckApplyView:onClickRefuseAll()
    self.ctrl:refuseApply("", true)
end

function CheckApplyView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    
    return false
end

function CheckApplyView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self:call("closeSelf")
end

return CheckApplyView