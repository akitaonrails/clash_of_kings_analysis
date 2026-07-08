--  任务页面
local ChristmasSockTaskView = class("ChristmasSockTaskView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

-- 双旦活动 任务页面Cell
local ChristmasSockTaskCell = class("ChristmasSockTaskCell", function()
    return cc.Layer:create()
end)

function ChristmasSockTaskCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ChristmasSockTaskCell.ccbi",0,nil,true,
    {"onClickGetTask", "onClickGetReward"})
    self.ctrl = require("game.activity.ChristmasSock.ChristmasSockController").getInstance()
end

function ChristmasSockTaskCell:refreshCell( info, idx )
    self.info = info
    self.idx = idx
    self.taskId = info.taskId
    local process = atoi(info.process)
    local targetNum = atoi(info.targetNum)
    local name = CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", self.taskId, "name")
    self.ui.m_title:setString(getLang(name,targetNum))
    self.ui.m_taskDes:setString(string.format("%d/%d", process, targetNum))
    self.ui.m_lblTaskFinish:setString(getLang("9461630"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetTask, getLang("9461628")) 
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("9461629"))  
    self.ui.m_btnGetTask:setVisible(atoi(info.process) < atoi(info.targetNum))
    self.ui.m_btnGetReward:setVisible(atoi(info.process) >= atoi(info.targetNum) and info.finishCount == "0")
    self.ui.m_lblTaskFinish:setVisible(atoi(info.process) >= atoi(info.targetNum) and info.finishCount == "1")
    self.ui.m_btnGetReward:setEnabled(atoi(info.process) >= atoi(info.targetNum) and info.finishCount == "0")
    self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_iconNumLabel:setString("")
    local itemData = {}
    itemData.type = 0
    itemData.itemId = self.ctrl.m_christmasSockItemId
    itemData.desScale = 1
    itemData.num = 1
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconSpNode, 75, nil, self.ui.m_iconNumLabel, nil, self.isReceive)
end
-- 任务跳转
function ChristmasSockTaskCell:onClickGetTask()
    local tp = CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", self.taskId, "task_go_type")
    local tid =CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", self.taskId, "task_go")
    if tid == "" or tid == nil then
        tid ="0"
    end
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(tp,tid)
end
-- 领取奖励
function ChristmasSockTaskCell:onClickGetReward()
    utils.requestServer('christmas_stock_festival.get_task_reward', {{"taskId",CCString:create(self.taskId)}}, nil, function ( tbl )   
        local array = CCArray:create()
        local arrdic = CCDictionary:create()
        local value = CCDictionary:create()
        value:setObject(CCString:create(tbl.goodsObj.itemId), "id")
        value:setObject(CCString:create(tbl.goodsObj.addNum), "num")
        arrdic:setObject(CCString:create("7"), "type")
        value = tolua.cast(value, "cc.Ref")
        arrdic:setObject(value, "value")
        arrdic = tolua.cast(arrdic, "cc.Ref")
        array:addObject(arrdic)    
        PortActController:call("flyReward", array, true)
        RewardController:call("retReward", array)
        self.ui.m_btnGetReward:setEnabled(false)
        self.ui.m_btnGetReward:setVisible(false)
        self.ui.m_lblTaskFinish:setVisible(true)
        self.ctrl:refreshTask(self.taskId,"1")
    end )
end

function ChristmasSockTaskView:create(data)
    local view = ChristmasSockTaskView.new()
    Drequire("game.activity.ChristmasSock.ChristmasSockTaskView_ui"):create(view, 1)
    if view:initView(data) then return view end
end

function ChristmasSockTaskView:ctor()
  
end

function ChristmasSockTaskView:initView(data)
    self.ctrl = require("game.activity.ChristmasSock.ChristmasSockController"):getInstance()
    self.m_data =  self.ctrl.m_tasks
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
    self.m_tableView:reloadData()
   self.ui.m_listNode:addChild(self.m_tableView)
    return true
end

function ChristmasSockTaskView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.ctrl.m_tasks then return end
    local  cell = ChristmasSockTaskCell:create(self.ui.m_listNode) 
    if cell then
        cell:refreshCell(self.ctrl.m_tasks[luaIdx],luaIdx)
    end
	return cell
end

function ChristmasSockTaskView:numberOfCellsInTableView()
    return #self.ctrl.m_tasks
end

function ChristmasSockTaskView:numberOfGridsInCell()
    return 1
end

function ChristmasSockTaskView:gridSizeForTable()
    return 548, 112
end

function ChristmasSockTaskView:closeSelf()
    CCSafeNotificationCenter:postNotification("CHRISTMAS_SOCK_INFO")
    PopupViewController:call("removePopupView", self)
end

function ChristmasSockTaskView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function ChristmasSockTaskView:onTouchMoved(x, y)
end

function ChristmasSockTaskView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function ChristmasSockTaskView:onCleanup()
end

function ChristmasSockTaskView:onCloseButtonClick()
    self:closeSelf()
end

function ChristmasSockTaskView:onEnter()
    registerScriptObserver(self, self.updateView, "CarnivalPictureBook:update")
end

function ChristmasSockTaskView:onExit()
    unregisterScriptObserver(self, "CarnivalPictureBook:update")
end

return ChristmasSockTaskView