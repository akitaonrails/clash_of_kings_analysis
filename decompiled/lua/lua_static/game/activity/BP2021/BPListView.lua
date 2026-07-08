-- @Author: yanwei
-- @Date: 2021-12-16 17:52:25
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-16 17:52:25
-- BP活动列表
local BPListView = class('BPListView', PopupBaseView)
local BPListCell = class('BPListCell', CCTableViewCell)
local Utils = Drequire('game.formationTrain.utils.Utils')

function BPListView:create()
    local view = BPListView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "BPList_face")
    utils.getExtendClass( "Template_ui" ):create(view,"BPListView.ccbi",1,nil,true,
        {})
    if view:initView() then
        return view
    end
end

function BPListView:initView()
    self.control = ActivityController.getInstance()
    self.m_listData = self.control:getBPPageData()
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self, cellTouch = true})
    self.m_tableView:reloadData()

    self.ui.m_titleTxt:setString(getLang('385000')) --385000=试炼活动
    return true
end

function BPListView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = BPListCell:create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function BPListView:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function BPListView:cellSizeForTable(tab, idx)
    return 640, 320
end

function BPListView:tableCellTouched(tab, cell)
    if cell then
        cell:touchCell()
    end
end

-----------------cell-----------------------
function BPListCell:create()
    local cell = BPListCell.new()
    CCBLoadFile('BPListCell', cell)
    cell:initCell()
    return cell
end

function BPListCell:initCell()
    registerNodeEventHandler(self)
end

function BPListCell:refreshCell(info, idx)
    self.m_info = info
    if table.isNilOrEmpty(info) then
        return
    end
    local pageConfig = info.pageConfig
    self.m_nameLabel:setString(getLang(pageConfig.name))
    self.m_infoTTF:setString(getLang(pageConfig.desc))
    local frame = CCLoadSprite:call("getSF", pageConfig.Advertise_pic..'.png')
    if frame then
        self.m_icon:setSpriteFrame(frame)
    end

    self.activityObj = ActivityController:call("getActObj", pageConfig.call_activity)
    self.endTime = tonumber(self.activityObj:getProperty("endTime"))
    self:startSchedule()
end

function BPListCell:touchCell()
    Dprint('click cell')
    local activityId = self.m_info.pageConfig.call_activity
    ActivityController.getInstance():shouActUIById(activityId)
    -- local bpMainView = Drequire('game.activity.BP2021.view.BPMainView'):create()
    -- PopupViewController:addPopupInView(bpMainView)
end

function BPListCell:startSchedule()
    self:stopSchedule()
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
    end, 1, false))
    self:updateTime(0)
end

function BPListCell:stopSchedule()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function BPListCell:updateTime(dt)
    local endTime = self.endTime
    local now = getWorldTime()
    local leftTime = endTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        self.m_timeLabel1:setString(getLang("105805", CC_SECTOA(leftTime)))
    else
        self:stopSchedule()
        --105801=活动已结束
        self.m_timeLabel1:setString(getLang('105801'))
    end
end

function BPListCell:onEnter()
    -- body
    Dprint('onEnter')
end

function BPListCell:onExit()
    -- body
    self:stopSchedule()
end

return BPListView