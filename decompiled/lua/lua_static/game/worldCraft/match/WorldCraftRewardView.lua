--[[
    WorldCraftRewardView
    世界争霸-奖励预览页面
]]

local RoomEnum =
{
    Idle = 0,  --未选择
    High = 1, --顶级场
    Middle = 2, --中级场
    Low = 3, --低级场
}

--比赛类型
local MatchEnum =
{
    Normal = 1, --正规赛
    Fun = 2, --娱乐赛
}

--正规比赛阶段
local StageEnum =
{
    Organ = 1, --组队期
    Local = 2, --王国赛
    Group = 3, --小组赛
    Knock = 4, --淘汰赛
}

local WorldCraftRewardView = class("WorldCraftRewardView", PopupBaseView)

function WorldCraftRewardView:create()
    local view = WorldCraftRewardView.new()
    Drequire("game.worldCraft.match.WorldCraftRewardView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function WorldCraftRewardView:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
end

function WorldCraftRewardView:initView()
    self.ctrl:generateOriginRewardData()

    self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function (table, idx) return self:tableCellSizeForIndex(table, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function (table, idx) return self:tableCellAtIndex(table, idx)      end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function (table)      return self:numberOfCellsInTableView(table)   end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:setBounceable(false)
    
    self.m_isFirstOpen = true
    self.m_selRoom = atoi(self.ctrl.room)
    self:firstOpen()
    return true
end

function WorldCraftRewardView:generateData()
    if not self.m_selRoom then
        self.m_selRoom = RoomEnum.High
    end

    -- 重置数据
    self.m_originData = self.ctrl:getOriginRewardData(self.m_selRoom, self.m_isFirstOpen)
    self.m_isFirstOpen = false
    self:updataData()
end

function WorldCraftRewardView:updataData()
    self.m_data = {}
    for index, value in ipairs(self.m_originData) do
        local noParent = value.parentIdx == nil
        if noParent or self.m_originData[value.parentIdx].isOpen then
            table.insert(self.m_data, value)
        elseif not noParent then
            -- 有父节点并且父节点关闭，则子节点关闭（前序遍历，父节点一定在子节点前面，无需考虑self.m_originData中父子元素的前后顺序问题）
            value.isOpen = false
        end
    end
end

function WorldCraftRewardView:showHideIndex(globalIdx)
    self.m_originData[globalIdx].isOpen = not self.m_originData[globalIdx].isOpen
    self:updataData()
    local oldOffset = self.m_tableView:getContentOffset()
    local oldContent = self.m_tableView:getContentSize()
    self.m_tableView:reloadData()
    local newContent = self.m_tableView:getContentSize()
    local newOffset = cc.p(oldOffset.x, oldOffset.y - (newContent.height - oldContent.height))
    self.m_tableView:setContentOffset(newOffset)
end

function WorldCraftRewardView:changeView()
    self:generateData()
    local oldOffset = self.m_tableView:getContentOffset()
    local oldContent = self.m_tableView:getContentSize()
    self.m_tableView:reloadData()
    local newContent = self.m_tableView:getContentSize()
    local newOffset = cc.p(oldOffset.x, oldOffset.y - (newContent.height - oldContent.height))
    self.m_tableView:setContentOffset(newOffset)
end

function WorldCraftRewardView:firstOpen()
    if not self.m_selRoom or self.m_selRoom == RoomEnum.High or self.m_selRoom == RoomEnum.Idle then
        self:onBtnHighClick()
    elseif self.m_selRoom == RoomEnum.Middle then
        self:onBtnMiddleClick()
    elseif self.m_selRoom == RoomEnum.Low then
        self:onBtnLowClick()
    end
end

function WorldCraftRewardView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang("9441873")) -- 9441873=奖励预览
    registerScriptObserver(self, self.firstOpen, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    -- self.ctrl:getRewardInfo()
end

function WorldCraftRewardView:onClickInfo()
	local view = Drequire("commonView.commonTipsView"):create({text = getLang("690104")})
    PopupViewController:addPopupView(view)
end

function WorldCraftRewardView:onExit()
    unregisterScriptObserver(self,"MSG_GET_MULTY_REWARD_DETAIL_BACK") 
end

function WorldCraftRewardView:onBtnHighClick()
    self.m_selRoom = RoomEnum.High
    self.ui.m_btnHigh:setEnabled(false)
    self.ui.m_btnMiddle:setEnabled(true)
    self.ui.m_btnLow:setEnabled(true)

    self:changeView()
end

function WorldCraftRewardView:onBtnMiddleClick()
    self.m_selRoom = RoomEnum.Middle
    self.ui.m_btnHigh:setEnabled(true)
    self.ui.m_btnMiddle:setEnabled(false)
    self.ui.m_btnLow:setEnabled(true)

    self:changeView()
end

function WorldCraftRewardView:onBtnLowClick()
    self.m_selRoom = RoomEnum.Low
    self.ui.m_btnHigh:setEnabled(true)
    self.ui.m_btnMiddle:setEnabled(true)
    self.ui.m_btnLow:setEnabled(false)

    self:changeView()
end

function WorldCraftRewardView:tableCellSizeForIndex(table, idx)
    if idx >= #self.m_data then
        return 0, 0
    end

    local cellData = self.m_data[idx+1]
    if not cellData then
        return 0, 0
    end

    -- 赛事标题
    if cellData.cellType == 0 then
        return 640, 75
    end

    -- 排名/胜负条件标题
    if cellData.cellType == 1 then
        return 640, 56
    end

    -- 奖励内容
    if cellData.cellType == 2 then
        return 640, 70
    end

    return 640, 75
end

function WorldCraftRewardView:tableCellAtIndex(table, idx)
    if idx >= #self.m_data then
        return nil
    end

    local cell = table:dequeueCell()
    local info = self.m_data[idx+1]
    if idx < #self.m_data then
        if cell then
            cell:setData(info)
        else
            cell = Drequire("game.worldCraft.match.WorldCraftRewardMatchCell"):create(info, self)
        end
    end
    return cell
end

function WorldCraftRewardView:numberOfCellsInTableView(table)
    return #self.m_data
end


return WorldCraftRewardView