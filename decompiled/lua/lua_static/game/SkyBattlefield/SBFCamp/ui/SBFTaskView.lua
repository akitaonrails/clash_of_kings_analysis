--  任务页面
local SBFTaskView = class("SBFTaskView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

-- 双旦活动 任务页面Cell
local SBFTaskCell = class("SBFTaskCell", function()
    return cc.Layer:create()
end)

function SBFTaskCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SBFTaskCell.ccbi",0,nil,true,
    {"onClickGetTask", "onClickGetReward"})
    self.ctrl = SBFCampCtrl.getInstance()
end

function SBFTaskCell:refreshCell( info, idx )
    self.info = info
    self.idx = idx
    self.taskId = info.taskId
    local process = atoi(info.process)
    local targetNum = atoi(info.targetNum)
    local name = CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", self.taskId, "name")
    self.ui.m_title:setString(getLang(name,targetNum))
    self.ui.m_taskDes:setString(string.format("%d/%d", process, targetNum))
    --self.ui.m_lblTaskFinish:setString(getLang("9461630"))
    local get = (atoi(info.process) >= atoi(info.targetNum) and info.isReward == "1") and getLang("9461630") or getLang("9461629")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetTask, getLang("9461628")) 
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward,get )  
    self.ui.m_btnGetTask:setVisible(false)
    self.ui.m_red:setVisible(atoi(info.process) >= atoi(info.targetNum) and info.isReward == "0")
    self.ui.m_lblTaskFinish:setVisible(atoi(info.process) >= atoi(info.targetNum) and info.isReward == "1")
    self.ui.m_btnGetReward:setEnabled(atoi(info.process) >= atoi(info.targetNum) and info.isReward == "0")
    self.ui.m_iconSpNode:removeAllChildren()
    self.ui.m_iconSpNode:setVisible(false)
	self.ui.m_iconNumLabel:setString("")
    local itemData = {}
    itemData.type = 0
    itemData.itemId = self.ctrl.m_christmasSockItemId
    itemData.desScale = 1
    itemData.num = info.num
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconSpNode, 75, nil, self.ui.m_iconNumLabel, nil, self.isReceive)
end
-- 任务跳转
function SBFTaskCell:onClickGetTask()
    local tp = CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", self.taskId, "task_go_type")
    local tid =CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", self.taskId, "task_go")
    if tid == "" or tid == nil then
        tid ="0"
    end
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(tp,tid)
end
-- 领取奖励
function SBFTaskCell:onClickGetReward()
    utils.requestServer('skyGameHandler.electTaskReward', {{"taskId",CCString:create(self.taskId)}}, nil, function ( tbl )   
        self.ui.m_btnGetReward:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward,getLang("9461630" )  )
        --self.ui.m_lblTaskFinish:setVisible(true)
        self.ui.m_red:setVisible(false)
        local addVote = tonumber(tbl.electVote) - tonumber(self.ctrl.m_curHaveVote)
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52661175",addVote))
        self.ctrl.m_curHaveVote = tbl.electVote
        self.ctrl:refreshTask(tbl.taskId,"1")
    end )
end

function SBFTaskView:create(data)
    local view = SBFTaskView.new()
    Drequire("game.SkyBattlefield.SBFCamp.ui.SBFTaskView_ui"):create(view, 1)
    if view:initView(data) then return view end
end

function SBFTaskView:ctor()
  
end

function SBFTaskView:initView(data)
    self.ctrl = require("game.SkyBattlefield.SBFCamp.controler.SBFCController"):getInstance()
    
    table.sort( self.ctrl.m_taskArr, function(a, b)
        return (tonumber(a.taskId)) < (tonumber(b.taskId))
    end)
    self.ui.m_titleLabel:setString(getLang("4249107"))
    self:registerTouchFuncs()
   -- self:initTableView()
   -- self:setTableView()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
    self.ui.m_listNode:setContentSize(self.ui.m_listNode:getContentSize())
    local size =self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
    return true
end

function SBFTaskView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.ctrl.m_taskArr then return end
    local  cell = SBFTaskCell:create(self.ui.m_listNode) 
    if cell then
        cell:refreshCell(self.ctrl.m_taskArr[luaIdx],luaIdx)
    end
	return cell
end

function SBFTaskView:numberOfCellsInTableView()
    return #self.ctrl.m_taskArr
end

function SBFTaskView:numberOfGridsInCell()
    return 1
end

function SBFTaskView:gridSizeForTable()
    return 548, 112
end

function SBFTaskView:closeSelf()
    CCSafeNotificationCenter:postNotification("")
    PopupViewController:call("removePopupView", self)
end

function SBFTaskView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function SBFTaskView:onTouchMoved(x, y)
end

function SBFTaskView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function SBFTaskView:onCleanup()
end

function SBFTaskView:onCloseButtonClick()
    self:closeSelf()
end

function SBFTaskView:onEnter()
end

function SBFTaskView:onExit()
end

return SBFTaskView