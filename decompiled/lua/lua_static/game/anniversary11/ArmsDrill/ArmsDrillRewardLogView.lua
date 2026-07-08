local ArmsDrillRewardLogView = class("ArmsDrillRewardLogView", PopupBaseView)

function ArmsDrillRewardLogView:create() 
    local view = ArmsDrillRewardLogView.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrillRewardLogView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function ArmsDrillRewardLogView:initView()
    self.ctrl = require("game.anniversary11.ArmsDrill.ArmsDrillController").getInstance()
    self.ui.m_titleLabel:setString(getLang("52666716"))
    registerTouchHandler(self)
    return true
end

function ArmsDrillRewardLogView:onEnter()
    registerScriptObserver(self, self.reqRewardLogDataCallback, "ArmsDrillController_reqRewardLogData_callback")
    self.ctrl:reqRewardLogData()
end

function ArmsDrillRewardLogView:onExit()
    unregisterScriptObserver(self, "ArmsDrillController_reqRewardLogData_callback")
end

function ArmsDrillRewardLogView:reqRewardLogDataCallback()
    self.m_data = self.ctrl.m_rewardLogData
    self.ui.m_lbNoCell:setString(getLang("52630546"))
    self.ui.m_lbNoCell:setVisible(#self.m_data.rewardLogs <= 0)
    self.ui:setTableViewDataSource("m_tableView", self.m_data.rewardLogs)
end

function ArmsDrillRewardLogView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function ArmsDrillRewardLogView:onTouchMoved(x, y)
end

function ArmsDrillRewardLogView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:onClickClose()
    end
end

function ArmsDrillRewardLogView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:call("closeSelf")
end

function ArmsDrillRewardLogView:cellSizeForTable(tab, idx)
    return 560,100
end

return ArmsDrillRewardLogView