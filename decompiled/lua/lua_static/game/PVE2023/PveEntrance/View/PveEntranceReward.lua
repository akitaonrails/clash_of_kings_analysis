
---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 局外奖励视图
---------------------------------------------------------------------------------------------
local PveEntranceReward = class("PveEntranceReward", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEntranceReward:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"PveEntranceReward.ccbi",0,nil,true,{
        'onCloseButtonClick'
    })
	self:initView()
    self:registerTouchFuncs()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function PveEntranceReward:initView()
    self.m_pveEntranceMgr = PveEntranceMgr.getInstance()
    self.m_commond = self.m_pveEntranceMgr:getEntranceCommod()
    self.m_query = self.m_pveEntranceMgr:getEntranceQuery()
    gNotifierCenter:listen(PveEntranceEvents.ON_ENTRANCE_DATA_BACK, self.refreshView, self)
    self:initTableView( )
    self:refreshView()
    return true
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveEntranceReward:refreshView()
    local data = self.m_query:getData()
    
    local cellData = {}
    for _,v in ipairs(data.tasks) do
        table.insert(cellData, {
            task = v,
            showReward = true,
            parentViewIns = self
        })
    end
    
    table.sort(cellData, function(a, b)
        if a.task.isReceive ~= b.task.isReceive then
            return atoi(a.task.isReceive) < atoi(b.task.isReceive)
        else
            return atoi(a.task.order) < atoi(b.task.order)
        end
    end)
    
    local dealGroup = 0
    local mergeData = {}
    for k, v in ipairs(cellData) do
        if v.task.isReceive ~= "1" then
            if atoi(v.task.group) ~= dealGroup then
                dealGroup = atoi(v.task.group)
                table.insert(mergeData, v)
            end
        else
            table.insert(mergeData, v)
        end
    end

    self:setTableViewDataSource('m_listView', mergeData)
    self.m_data = mergeData
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveEntranceReward:onEnter()
    self.ui.m_titleTxt:setString(getLang('52630791'))
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    registerScriptObserver(self, self.refreshView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveEntranceReward:onExit()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveEntranceReward:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
---------------------------------------------------------------------------------------------
-- onTouchBegan -- 触摸开始
---------------------------------------------------------------------------------------------
function PveEntranceReward:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end
    return true
end
---------------------------------------------------------------------------------------------
-- onTouchMoved -- 触摸移动
---------------------------------------------------------------------------------------------
function PveEntranceReward:onTouchMoved(x, y)
end
---------------------------------------------------------------------------------------------
-- onTouchEnded -- 触摸结束
---------------------------------------------------------------------------------------------
function PveEntranceReward:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end
---------------------------------------------------------------------------------------------
-- onCloseButtonClick -- 点击关闭按钮
---------------------------------------------------------------------------------------------
function PveEntranceReward:onCloseButtonClick()
    self:closeSelf()
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveEntranceReward:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.PVE2023.PveEntrance.View.PveEntranceRewardCell", 1, 5, "PveEntranceRewardCell")
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview，记录位移offset
---------------------------------------------------------------------------------------------
function PveEntranceReward:setTableViewDataSource(tvName, data)
    local beforeMaxOffset = utils.getTableViewMaxOffset(self.ui.m_listView)
    local offset = self.ui.m_listView:getContentOffset()
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        local maxOffset = utils.getTableViewMaxOffset(self.ui.m_listView)
        if beforeMaxOffset == offset.y then
            offset.y = maxOffset
        elseif maxOffset > offset.y then
            offset.y = maxOffset
        end
        self.ui.m_listView:setContentOffset(offset)
    end
end
---------------------------------------------------------------------------------------------
-- cellSizeForTable -- 重置tableview的cell size
---------------------------------------------------------------------------------------------
-- function PveEntranceReward:cellSizeForTable(tab, idx)
--     local showReward = self.m_data[idx+1].showReward
--     if showReward then
--         return 640, 160
--     else
--         return 640, 70
--     end
-- end
---------------------------------------------------------------------------------------------
-- resetCellShowDetail -- 重置cell是否展示奖励
---------------------------------------------------------------------------------------------
function PveEntranceReward:resetCellShowDetail(index, showReward)
    self.m_data[index].showReward = showReward
    self:setTableViewDataSource('m_listView', self.m_data)
end
return PveEntranceReward
