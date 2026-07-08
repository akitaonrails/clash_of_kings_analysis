local NCTaskView = class("NCTaskView", PopupBaseView)

function NCTaskView:ctor()
    Drequire("game.NightCity.mainCity.NCTaskView_ui"):create(self, 1)
    self.ctrl = require("game.NightCity.control.NCTaskController").getInstance()
    self:initView()
end

function NCTaskView:initView()
    addLoadingAni(self.ui.m_loadingNode)
    self.ctrl:reqData()
    registerTouchHandler(self)
end

local function sortMethod(t1, t2)
    local rec1 = (t1.state == "2")
    local rec2 = (t2.state == "2")
    if rec1 == rec2 then
        if t1.state ~= t2.state then
            return t2.state < t1.state
        else
            local type1 = CCCommonUtilsForLua:call("getPropByIdGroup", "night_city_task", t1.taskId, "type")
            local type2 = CCCommonUtilsForLua:call("getPropByIdGroup", "night_city_task", t2.taskId, "type")
            
            if type1 ~= type2 then
                return type2 < type1
            else
                return t1.taskId < t2.taskId
            end
        end
    else
        return rec2
    end
end

function NCTaskView:refreshView()
    removeLoadingAni(self.ui.m_loadingNode)

    self.showData = self.ctrl:getTaskData()
    -- dump(self.showData, "self.showData")
    if table.getn(self.showData) > 1 then
        table.sort(self.showData, sortMethod)
    end

    self.ui.m_noDataText:setVisible(false)

    if table.getn(self.showData) > 0 then
        self:reqRwdData()
        self.ui:setTableViewDataSource("m_listView", self.showData)
    else
        self.ui.m_noDataText:setVisible(true)
        self.ui:setTableViewDataSource("m_listView", {})
    end

    self.ui.m_arrowSp1:setZOrder(28)
    self.ui.m_arrowSp2:setZOrder(28)
    self.ui.m_bottomSp1:setZOrder(28)
    self.ui.m_bottomSp2:setZOrder(28)
end

function NCTaskView:reqRwdData()
    local rewardArr = {}
    for _, v in pairs(self.showData) do
        table.insert(rewardArr, v.taskReward)
    end
    GlobalData:call("requestMultiRewardData", rewardArr) 
end

function NCTaskView:refreshRwd()
    for index = 1, 8 do
        local cell = self.ui.m_listView:cellAtIndex(index - 1)
        if cell then
            cell:showReward()
        end
    end
end

function NCTaskView:onEnter()
    registerScriptObserver(self, self.refreshView, "msg.nightCity.task")
    registerScriptObserver(self, self.refreshRwd, MSG_GET_REWARD_DETAIL_BACK)
end

function NCTaskView:onExit()
    unregisterScriptObserver(self, "msg.nightCity.task")
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function NCTaskView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
		return true
	end
end

function NCTaskView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self:call("closeSelf")
end

function NCTaskView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end

return NCTaskView