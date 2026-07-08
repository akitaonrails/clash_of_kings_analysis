local VoidBattlefieldTombView =
    class(
    "VoidBattlefieldTombView",
    function()
        return PopupBaseView:create()
    end
)
VoidBattlefieldTombView.__index = VoidBattlefieldTombView

local VoidBattlefieldTombView_INIT = "VoidBattlefieldTombView_INIT"

function VoidBattlefieldTombView:create(param)
    CCLoadSprite:call("loadDynamicResourceByName", "VoidBattleField_face")
    local view = VoidBattlefieldTombView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldTombView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    else
        return nil
    end
end

function VoidBattlefieldTombView:initView(param)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_reviveBtn, getLang("4514087"))
    self:sendCmdGetData()
    return true
end

function VoidBattlefieldTombView:refresh(tbl)
    local dataTbl = {}
    if tbl.reviveInfo ~=nil then
        dataTbl = tbl.reviveInfo
    end
    if tbl.state then
        self.m_state = tonumber(tbl.state)
        if self.m_state == 1 then --可以召回，多久后不能召回
            self.ui.m_reviveBtn:setEnabled(true)
            self.m_endTime = tonumber(tbl.endTime)
            self:update(0)
        else --不能召回了
            self.ui.m_reviveBtn:setEnabled(false)
            self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        end
    end

    if dataTbl and #dataTbl == 0 then
        self.ui.m_reviveBtn:setEnabled(false)
    end
    self.ui:setTableViewDataSource("m_listTableView", dataTbl)
    local offset = nil
    if self.ui.m_listTableView then
        offset = self.ui.m_listTableView:getContentOffset()
    end
    if offset then
        self.ui.m_listTableView:setContentOffset(offset)
    end
end

function VoidBattlefieldTombView:onTouchBegan(x, y)
end

function VoidBattlefieldTombView:onTouchMoved(x, y)
end

function VoidBattlefieldTombView:onTouchEnded(x, y)
end

function VoidBattlefieldTombView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(_lang("4514064"))
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function VoidBattlefieldTombView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function VoidBattlefieldTombView:update(dt)
	if self.m_endTime then
		local now = getTimeStamp() * 1000
		local leftTime = self.m_endTime - now
		if leftTime <= 0 then
			self:sendCmdGetData()
        end
        if self.m_state == 1 then
            self.ui.m_callBackTips:setString(_lang_1("4514126", format_time((leftTime)/1000)))
        end
	end
end

function VoidBattlefieldTombView:sendCmdGetData()
	GameController:call("getInstance"):call("showWaitInterface")
    local cmd = Drequire("game.command.VoidBattlefieldTombInfoCmd"):create(
    function (tbl) -- success
        self:getDataSuccess(tbl)
    end,
    function() -- fail
        self:getDataFail()
    end )
    cmd:sendAndRelease()
end

function VoidBattlefieldTombView:getDataSuccess(tbl)
	GameController:call("getInstance"):call("removeWaitInterface")
	dump(tbl, "VoidBattlefieldTombInfoCmdSuccess", 10)
	self:refresh(tbl)
end

function VoidBattlefieldTombView:getDataFail()
	GameController:call("getInstance"):call("removeWaitInterface")
	dump(tbl, "VoidBattlefieldTombInfoCmdFail", 10)
end

function VoidBattlefieldTombView:onPopupReturnClick()
    PopupViewController:call("removePopupView", self)
end

function VoidBattlefieldTombView:onTipBtnClick()
    YesNoDialog:show(getLang("4514129")) 
end

function VoidBattlefieldTombView:onBtnReviveClick()
    self:sendCmdRevive()
end

function VoidBattlefieldTombView:sendCmdRevive()
	GameController:call("getInstance"):call("showWaitInterface")
    local cmd = Drequire("game.command.VoidBattlefieldTombreviveCmd"):create(
    function (tbl) -- success
        self:reviveSuccess(tbl)
    end,
    function() -- fail
        self:reviveFail()
    end )
    cmd:sendAndRelease()
end

function VoidBattlefieldTombView:reviveSuccess(tbl)
	GameController:call("getInstance"):call("removeWaitInterface")
    dump(tbl, "VoidBattlefieldTombreviveCmdSuccess", 10)
    LuaController:flyHint("", "", _lang("4514066"))
	self:sendCmdGetData()
end

function VoidBattlefieldTombView:reviveFail()
	GameController:call("getInstance"):call("removeWaitInterface")
    dump(tbl, "VoidBattlefieldTombreviveCmdFail", 10)
    LuaController:flyHint("", "", _lang("4514067"))
end

return VoidBattlefieldTombView
