--  任务页面
local FestivalLanternTaskView = class("FestivalLanternTaskView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

--  任务页面Cell
local FestivalLanternTaskCell = class("FestivalLanternTaskCell", function()
    return cc.Layer:create()
end)

function FestivalLanternTaskCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ChristmasSockTaskCell.ccbi",0,nil,true,
    {"onClickGetTask", "onClickGetReward"})
    self.ctrl = require("game.FestivalActivities.FestivalLantern.FestivalLanternController").getInstance()
end

function FestivalLanternTaskCell:refreshCell( info, idx )
    self.info = info
    self.idx = idx
    self.taskId = info.taskId
    local process = atoi(info.cur)
    local targetNum = atoi(info.target)
    local name = CCCommonUtilsForLua:call("getPropByIdGroup",  "lucky_draw_task", self.taskId, "dialogId")
    self.ui.m_title:setString(getLang(name,targetNum))
    self.ui.m_taskDes:setString(string.format("%d/%d", process, targetNum))
    self.ui.m_lblTaskFinish:setString(getLang("9461630"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetTask, getLang("9461628")) 
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("9461629"))
    self.ui.m_btnGetTask:setVisible(atoi(info.cur) < atoi(info.target))
    self.ui.m_btnGetReward:setVisible(atoi(info.cur) >= atoi(info.target))
    self.ui.m_lblTaskFinish:setVisible(atoi(info.cur) >= atoi(info.target))
    self.ui.m_btnGetReward:setVisible(false)
    self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_iconNumLabel:setString("")
    local itemData = {}
    itemData.type = 0
    itemData.desScale = 1
    itemData.itemId = CCCommonUtilsForLua:call("getPropByIdGroup",  "lucky_draw_task", self.taskId, "goods_id")
    itemData.num = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup",  "lucky_draw_task", self.taskId, "goods_num"))
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconSpNode, 75, nil, self.ui.m_iconNumLabel, nil, true)
end

-- 任务跳转
function FestivalLanternTaskCell:onClickGetTask()
    local tp = CCCommonUtilsForLua:call("getPropByIdGroup",  "lucky_draw_task", self.taskId, "task_go_type")
    local tid =CCCommonUtilsForLua:call("getPropByIdGroup",  "lucky_draw_task", self.taskId, "task_go")
    if tid == "" or tid == nil then
        tid ="0"
    end
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(tp,tid)
end
-- 领取奖励
function FestivalLanternTaskCell:onClickGetReward()
end

function FestivalLanternTaskView:create(data)
    local view = FestivalLanternTaskView.new()
    Drequire("game.activity.ChristmasSock.ChristmasSockTaskView_ui"):create(view, 1)
    if view:initView(data) then return view end
end

function FestivalLanternTaskView:ctor()
  
end

function FestivalLanternTaskView:initView(data)
    self.ctrl = require("game.FestivalActivities.FestivalLantern.FestivalLanternController"):getInstance()
    self.ui.m_titleLabel:setString(getLang("4249107"))
    self:registerTouchFuncs()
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

function FestivalLanternTaskView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.ctrl.taskList then return end
    local  cell = FestivalLanternTaskCell:create(self.ui.m_listNode) 
    if cell then
        cell:refreshCell(self.ctrl.taskList[luaIdx],luaIdx)
    end
	return cell
end

function FestivalLanternTaskView:numberOfCellsInTableView()
    local list = self.ctrl.taskList
    return #self.ctrl.taskList
end

function FestivalLanternTaskView:numberOfGridsInCell()
    return 1
end

function FestivalLanternTaskView:gridSizeForTable()
    return 548, 112
end

function FestivalLanternTaskView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function FestivalLanternTaskView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function FestivalLanternTaskView:onTouchMoved(x, y)
end

function FestivalLanternTaskView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function FestivalLanternTaskView:onCleanup()
end

function FestivalLanternTaskView:onCloseButtonClick()
    self:closeSelf()
end

function FestivalLanternTaskView:onEnter()
    registerScriptObserver(self, self.updateView, "CarnivalPictureBook:update")
end

function FestivalLanternTaskView:onExit()
    unregisterScriptObserver(self, "CarnivalPictureBook:update")
end

return FestivalLanternTaskView