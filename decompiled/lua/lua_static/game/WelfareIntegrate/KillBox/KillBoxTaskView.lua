local KillBoxTaskView = class("KillBoxTaskView", PopupBaseView)

function KillBoxTaskView:create(_type) 
    local view = KillBoxTaskView.new()
    Drequire("game.WelfareIntegrate.KillBox.KillBoxTaskView_ui"):create(view, 1)
    if view:initView(_type) == false then
        return nil
    end
    return view
end

function KillBoxTaskView:initView(_type)
    self.ui.m_titleLabel:setString(getLang("52689911"))
    self.thCtrl = require("game.WelfareIntegrate.KillBox.KillBoxController").getInstance()
    self.thCtrl.m_taskView = self
    
    self.m_listData = {}
    if _type == 1 then
        self.m_chestsData = self.thCtrl:getChestsTasks()
        self.m_chestsData.type = 1
        table.insert(self.m_listData, self.m_chestsData)
        self.m_chestsCfg = self.thCtrl:getTaskConfigById(self.m_chestsData.taskId)
        local countStr = self.m_chestsData.cur .."/"..self.m_chestsData.target
        self.ui.m_lbDes:setString(getLang("52689913", self.m_chestsData.targetKillNum, countStr))
    elseif _type == 2 then
        self.ui.m_lbDes:setString(getLang("52689914"))
        local array = self.thCtrl:getPolishTasks()
        for i, v in ipairs(array) do
            if tonumber(v.cur) < tonumber(v.target) then
                table.insert(self.m_listData, v)
            end
        end
    end
    self.ui:setTableViewDataSource("m_listTableView", self.m_listData)
    return true
end

function KillBoxTaskView:onClickCloseBtn()
    self:closeSelf()
end

function KillBoxTaskView:onClickGoto()
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.m_chestsCfg.task_go_type, self.m_chestsCfg.task_go)
end

function KillBoxTaskView:onEnter()
    -- registerScriptObserver(self, self.getRewardDetailBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function KillBoxTaskView:onExit( ... )
    self.thCtrl.m_taskView = nil
    -- unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

return KillBoxTaskView