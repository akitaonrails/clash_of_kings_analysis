--[[
    KingRoadRewardFinalView_v2021
    预览里程碑奖励
]]
local KingRoadRewardFinalView_v2021 = class("KingRoadRewardFinalView_v2021", PopupBaseView)

function KingRoadRewardFinalView_v2021:create(mileStone)
    local view = KingRoadRewardFinalView_v2021.new()
    Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadRewardFinalView_v2021_ui"):create(view)
    if view:initView(mileStone) then
        return view
    end

    return nil
end

function KingRoadRewardFinalView_v2021:initView(mileStone)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_03")

    self.m_mileStone = mileStone
    --[[
        <kingroad_milestone> (里程碑按显示顺序配置)
            id
            type  类型，0=王者之路，1=进阶之路
            title 里程碑名字
            position 显示位置，参照赛事中心表<glory_review>
            relation 节点连线相关，参照赛事中心表<glory_review>
    ]]
    local config = self.m_mileStone and self.m_mileStone.config 
    if config then
        self.ui.m_titleLabel:setString(getLang(config.title))
    end

    self:registerTouchFuncs()

    -- 刷新奖励数据
    self:initRewardInfo()
    return true
end

function KingRoadRewardFinalView_v2021:initRewardInfo()
    self.m_rewards = {}

    -- 添加列表
    local delegate = {}
    delegate.gridAtIndex              = function(tab, idx)  return self:gridAtIndex(tab, idx)           end
    delegate.numberOfCellsInTableView = function(tab)       return self:numberOfCellsInTableView(tab)   end
    delegate.numberOfGridsInCell      = function(tab)       return self:numberOfGridsInCell(tab)        end
    delegate.gridSizeForTable         = function(tab, idx)  return self:cellSizeForTable(tab, idx)      end

    local list_size  = self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(CCSize(list_size.width,list_size.height))
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.m_tableView:setSwallowsTouches(true)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:setPosition(cc.p(0, 0))
    self.m_tableView:setAnchorPoint(cc.p(0, 0))
    self.m_tableView:reloadData()

    self:refreshRewardList()
end

function KingRoadRewardFinalView_v2021:onEnter()
    registerScriptObserver(self, self.refreshRewardList, MSG_GET_REWARD_DETAIL_BACK)
end

function KingRoadRewardFinalView_v2021:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function KingRoadRewardFinalView_v2021:gridAtIndex(tab, idx)
    idx = idx + 1
    if idx > #self.m_rewards then
        return nil
    end

    local reward = self.m_rewards[idx]

    local grid = tab:dequeueGrid()
    if grid ~= nil then
        grid:setData(reward, idx)
     else
         grid = Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadRewardCell_v2021"):create(reward, idx)
     end

    return grid
end

function KingRoadRewardFinalView_v2021:numberOfCellsInTableView(tab)
    return math.ceil(#self.m_rewards/4)
end

function KingRoadRewardFinalView_v2021:numberOfGridsInCell( tab )
    return 5
end

function KingRoadRewardFinalView_v2021:cellSizeForTable(tab, idx)
    return 120, 110
end

function KingRoadRewardFinalView_v2021:refreshRewardList()
    local rwd = GlobalData:call("getCachedRewardData", self.m_mileStone.rewardId)
    self.m_rewards = arrayToLuaTable(rwd)

    if #self.m_rewards == 0 then
        GlobalData:call("checkAndRequestRewardData", self.m_mileStone.rewardId)
        return
    end

    -- 刷新奖励列表
    self.m_tableView:reloadData()
end

function KingRoadRewardFinalView_v2021:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function KingRoadRewardFinalView_v2021:onTouchMoved(x, y)
end

function KingRoadRewardFinalView_v2021:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y) == false then
        self:closeSelf()
    end
end

function KingRoadRewardFinalView_v2021:closeSelf()
    PopupViewController:call("removePopupView", self)
end

return KingRoadRewardFinalView_v2021