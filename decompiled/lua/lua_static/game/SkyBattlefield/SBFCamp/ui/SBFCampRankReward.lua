--   排行奖励页面
local SBFCampRankReward = class("SBFCampRankReward", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

-- 排行奖励页面Cell
local SBFCampRankRewardCell = class("SBFCampRankRewardCell", function()
    return cc.Layer:create()
end)

function SBFCampRankRewardCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SBFCampRankRewardCell.ccbi",0,nil,true,
    {"onClickGetTask", "onClickGetReward"})
    self.ctrl = SBFCampCtrl.getInstance()
end

function SBFCampRankRewardCell:refreshCell( info, idx )
    if info == nil then
        return
    end
    self.info = info
    self.idx = idx
    local itemId = info.value.id
    self.ui.m_countLab:setString("x"..info.value.num)
	self.ui.m_iconNumLabel:setString("")

    local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(itemId))
    local icon = toolInfo:getProperty("icon") .. ".png"
    self.ui.m_title:setString(toolInfo:call("getName"))
    local toolBgIcon = CCCommonUtilsForLua:call("getToolBgByColor", toolInfo:getProperty("color"))

    local icon = CCLoadSprite:call("createSprite", icon)
    icon:setScale(0.5)
	local bg = CCLoadSprite:call("createSprite", toolBgIcon)
    bg:setScale(0.7)
    self.ui.m_rwdNode:addChild(bg)
    self.ui.m_rwdNode:addChild(icon)
end
-- 任务跳转
function SBFCampRankRewardCell:onClickGetTask()
    local tp = CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", self.taskId, "task_go_type")
    local tid =CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", self.taskId, "task_go")
    if tid == "" or tid == nil then
        tid ="0"
    end
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(tp,tid)
end
-- 领取奖励
function SBFCampRankRewardCell:onClickGetReward()
    utils.requestServer('skyGameHandler.electTaskReward', {{"taskId",CCString:create(self.taskId)}}, nil, function ( tbl )   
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
        self.ctrl:refreshTask(self.taskId,true)
    end )
end

function SBFCampRankReward:create(data)
    local view = SBFCampRankReward.new()
    Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampRankReward_ui"):create(view, 1)
    if view:initView(data) then return view end
end

function SBFCampRankReward:ctor()
  
end

function SBFCampRankReward:initView(data)
    local rewards = GlobalData:call("getCachedRewardData", data.rewardId)
    local rwdData = arrayToLuaTable(rewards)
    self.m_data =  rwdData
    self.m_info = data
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

    self.ui.m_des:setString(getLang("52661078",self.m_info.rank))
    self.ui.m_titleLabel:setString(getLang("140041"))
    self.ui.m_pLabelTTF17:setString(getLang("52661149"))
    return true
end

function SBFCampRankReward:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_data then return end
    local  cell = SBFCampRankRewardCell:create(self.ui.m_listNode) 
    if cell then
        cell:refreshCell(self.m_data[luaIdx],luaIdx)
    end
	return cell
end

function SBFCampRankReward:numberOfCellsInTableView()
    return #self.m_data
end

function SBFCampRankReward:numberOfGridsInCell()
    return 1
end

function SBFCampRankReward:gridSizeForTable()
    return 548, 101
end

function SBFCampRankReward:closeSelf()
    CCSafeNotificationCenter:postNotification("")
    PopupViewController:call("removePopupView", self)
end

function SBFCampRankReward:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function SBFCampRankReward:onTouchMoved(x, y)
end

function SBFCampRankReward:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function SBFCampRankReward:onCleanup()
end

function SBFCampRankReward:onCloseButtonClick()
    self:closeSelf()
end

function SBFCampRankReward:onEnter()
end

function SBFCampRankReward:onExit()
end

return SBFCampRankReward