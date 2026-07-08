local DragonFireAllianceSupportView = class("DragonFireAllianceSupportView", PopupBaseView)

function DragonFireAllianceSupportView:create()
    local view = DragonFireAllianceSupportView.new()
    Drequire("game.anniversary11.DragonFire.DragonFireAllianceSupportView_ui"):create(view, 1)
    if view:initView() == false then
        return nil
    end
    return view
end

function DragonFireAllianceSupportView:initView(id)
    self.ctrl = require("game.anniversary11.DragonFire.DragonFireController").getInstance()

    self.ui.m_titleLabel:setString(getLang("53119846"))
    self.ui.m_lbNoCell:setString(getLang("53119943"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn1Cell, getLang("164205"))
    self.ui.m_buyBtn1Cell:setEnabled(false)

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then

        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    return true
end

function DragonFireAllianceSupportView:onEnter()
    registerScriptObserver(self, self.reqAllianceSupportCallback, "DragonFireController_reqAllianceSupport_callback")
    registerScriptObserver(self, self.reqAllianceSupportCallback, "DragonFireController_reqGetAllianceSupport_callback")
    self.ctrl:reqAllianceSupport()
end

function DragonFireAllianceSupportView:onExit()
    unregisterScriptObserver(self, "DragonFireController_reqAllianceSupport_callback")
    unregisterScriptObserver(self, "DragonFireController_reqGetAllianceSupport_callback")

    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function DragonFireAllianceSupportView:reqAllianceSupportCallback()
    self.m_data = self.ctrl.m_allianceSupportData
    if not self.m_data then
        return
    end

    self.ui.m_lbLimit:setString(getLang("53119848") .. self.m_data.getTimes .. "/" .. self.m_data.limitTimes)
    self.ui.m_buyBtn1Cell:setEnabled(#self.m_data.userList > 0)
    if self.ui.m_buyBtn1Cell:isEnabled() then
        self.ui.m_buyBtn1Cell:setEnabled(tonumber(self.m_data.getTimes) < tonumber(self.m_data.limitTimes))
    end
    table.sort(self.m_data.userList, function(data1, data2)
        return data1.isReceive == "0" and data2.isReceive ~= "0"
    end)
    self.ui:setTableViewDataSource("m_tableView", self.m_data.userList)
    self.ui.m_lbNoCell:setVisible(#self.m_data.userList <= 0)
    self:updateView()

    local canGetAll = false
    for index, value in ipairs(self.m_data.userList) do
        if value.isReceive == "0" then
            canGetAll = true
            break
        end
    end
    self.ui.m_buyBtn1Cell:setEnabled(canGetAll and self.ui.m_buyBtn1Cell:isEnabled())
end

function DragonFireAllianceSupportView:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function DragonFireAllianceSupportView:onTouchEnded(x, y)
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onCloseBtnClick()
end

function DragonFireAllianceSupportView:onCloseBtnClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:call("closeSelf")
end

function DragonFireAllianceSupportView:updateView()
    if not self.updateStamp then
        return
    end
    self.v_endTime = (tonumber(self.m_data.refreshTime) or 2199990000000) / 1000
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp()
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        local view = self
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) view:updateStamp() end, 1, false)
    end
end

function DragonFireAllianceSupportView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        self.ui.m_labelStamp:setString(getLang("53119847", format_time(_time)))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function DragonFireAllianceSupportView:onGetAllClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ctrl:reqGetAllianceSupport()
end

return DragonFireAllianceSupportView
