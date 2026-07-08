
local FestivalLanternRewardView = class("FestivalLanternRewardView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local FestivalLanternRewardCell = class("FestivalLanternRewardCell", function()
    return cc.Layer:create()
end)

function FestivalLanternRewardCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FestivalLanternRewardCell.ccbi",0,nil,true)
end

function FestivalLanternRewardCell:refreshCell( data, idx )
    local info = data[idx]
    local name = CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info", self.taskId, "name")
    self.ui.m_iconNumLabel:setString(info.value.num)
    local sumRate = 0
    local rwdData = data
    for index, reward in ipairs(rwdData) do
        if reward.value and reward.value.rate then
            sumRate = sumRate + atoi(reward.value.rate)
        end
    end
    for index, reward in ipairs(rwdData) do
        reward.sumRate = sumRate
    end
    local rate = (atoi(info.value.rate) / atoi(info.sumRate)) * 100
    self.ui.m_rateLabel:setString(string.format("%.2f", rate) .. "%")
    -- 增加自定义概率显示精度
    -- if info.value.precision then
    --     local formatStr = string.format("%%.%df", atoi(info.value.precision))
    --     self.ui.m_rateLabel:setString(string.format(formatStr, rate) .. "%")
    -- else
    --     self.ui.m_rateLabel:setString(string.format("%.4f", rate) .. "%")
    -- end
    LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconSpNode, 70, self.ui.m_title, self.ui.m_iconNumLabel, nil, true)
end

function FestivalLanternRewardView:create(data)
    local view = FestivalLanternRewardView.new()
    Drequire("game.FestivalActivities.FestivalLantern.FestivalLanternRewardView_ui"):create(view, 1)
    if view:initView(data) then return view end
end

function FestivalLanternRewardView:ctor()
end

function FestivalLanternRewardView:initView(data)
    self.rewardList =  data[1].rwdData
    local rList = self.rewardList
    self.ui.m_titleLabel:setString(getLang("350406"))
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
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang("380109"))
    return true
end

function FestivalLanternRewardView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.rewardList then return end
    local  cell = FestivalLanternRewardCell:create(self.ui.m_listNode) 
    if cell then
        cell:refreshCell(self.rewardList,luaIdx)
    end
	return cell
end

function FestivalLanternRewardView:numberOfCellsInTableView()
    return #self.rewardList
end

function FestivalLanternRewardView:numberOfGridsInCell()
    return 1
end

function FestivalLanternRewardView:gridSizeForTable()
    return 548, 112
end

function FestivalLanternRewardView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function FestivalLanternRewardView:onOkBtnClick()
    self:closeSelf()
end

function FestivalLanternRewardView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
    end
    return true
end

function FestivalLanternRewardView:onTouchMoved(x, y)
end

function FestivalLanternRewardView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBG, x, y)==false then
        self:closeSelf()
    end
end

function FestivalLanternRewardView:onCloseButtonClick()
    self:closeSelf();
end

function FestivalLanternRewardView:onCleanup()
end

function FestivalLanternRewardView:onEnter()
end

function FestivalLanternRewardView:onExit()
end

return FestivalLanternRewardView

