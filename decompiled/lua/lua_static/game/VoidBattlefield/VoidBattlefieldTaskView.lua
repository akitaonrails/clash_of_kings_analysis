local VoidBattlefieldTaskView =
    class(
    "VoidBattlefieldTaskView",
    function()
        return PopupBaseView:create()
    end
)
VoidBattlefieldTaskView.__index = VoidBattlefieldTaskView

local VoidBattlefieldTaskView_INIT = "VoidBattlefieldTaskView_INIT"

function VoidBattlefieldTaskView:create(param)
    CCLoadSprite:call("loadDynamicResourceByName", "VoidBattleField_face")
    local view = VoidBattlefieldTaskView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldTaskView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    else
        return nil
    end
end

function VoidBattlefieldTaskView:initView(param)
    self.sendPoint = 0
    self:sendCmdGetData()
    return true
end

function VoidBattlefieldTaskView:refresh(param)
    local tbl = dictToLuaTable(param)
    dump(tbl, "VoidBattlefieldTaskView.ccc", 10)
    local dataTbl = {}

    if tbl.sendPoint then
        self.sendPoint = tonumber(tbl.sendPoint)
    end
    if tbl.list then
        for k, v in pairs(tbl.list) do
            v['sendPoint'] = self.sendPoint
            table.insert( dataTbl, #dataTbl + 1, v)
        end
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

function VoidBattlefieldTaskView:onTouchBegan(x, y)
end

function VoidBattlefieldTaskView:onTouchMoved(x, y)
end

function VoidBattlefieldTaskView:onTouchEnded(x, y)
end

function VoidBattlefieldTaskView:onEnter()
    UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(_lang("4514063"))
    registerScriptObserver(self, self.refresh, VoidBattlefieldTaskView_INIT)
    registerScriptObserver(self, self.sendCmdGetData, "VoidBattlefieldTaskGetReward_INIT")
end

function VoidBattlefieldTaskView:onExit()
    unregisterScriptObserver(self, VoidBattlefieldTaskView_INIT)
    unregisterScriptObserver(self, "VoidBattlefieldTaskGetReward_INIT")
end

function VoidBattlefieldTaskView:sendCmdGetData()
    -- 请求命令
    local VoidBattlefieldTaskInfoCmd = Drequire("game.command.VoidBattlefieldTaskInfoCmd")
    local cmd = VoidBattlefieldTaskInfoCmd.create()
    cmd:send()
end

function VoidBattlefieldTaskView:onPopupReturnClick()
    PopupViewController:call("removePopupView", self)
end

function VoidBattlefieldTaskView:onTipBtnClick()
    YesNoDialog:show(getLang("4514130")) 
end

return VoidBattlefieldTaskView
