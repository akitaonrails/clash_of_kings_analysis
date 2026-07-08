--[[
    BargainKingSelectView
    砍价王-商品选择-界面
]]

local BargainKingSelectView = class("BargainKingSelectView", PopupBaseView)

function BargainKingSelectView:create(param)
    local view = BargainKingSelectView.new()
    Drequire("game.FestivalActivities.BargainKing.BargainKingSelectView_ui"):create(view)
    if view:initView(param) then
        return view
    end

    return nil
end

function BargainKingSelectView:initView(param)
    self.m_control = require("game.FestivalActivities.BargainKing.BargainKingController").getInstance()
    self:initDataList()

    -- 格子下标
    if param and param.nBoxIdx then
        self.m_nBoxIdx = param.nBoxIdx
    end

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
    return true
end

function BargainKingSelectView:onEnter()
    registerScriptObserver(self, self.onCloseButtonClick, "BargainKingSelectView:onCloseButtonClick")
end

function BargainKingSelectView:onExit()
    unregisterScriptObserver(self, "BargainKingSelectView:onCloseButtonClick")
end

function BargainKingSelectView:initDataList()
    self.m_goodsData = {}

    local info = self.m_control:getBargainKingInfo()
    if info then
        self.m_goodsData = info.allGoods or {}
    end
end

function BargainKingSelectView:gridAtIndex(tab, idx)
    idx = idx + 1
    if idx > #self.m_goodsData then
        return nil
    end

    local data = self.m_goodsData[idx]
    data.nBoxIdx = self.m_nBoxIdx
    local grid = tab:dequeueGrid()
    if grid ~= nil then        
        grid:setData(data, idx)
    else
       grid = Drequire("game.FestivalActivities.BargainKing.BargainKingSelectCell"):create(data, idx)
    end

   return grid
end

function BargainKingSelectView:numberOfCellsInTableView(tab)
    return math.ceil(#self.m_goodsData/2)
end

function BargainKingSelectView:numberOfGridsInCell( tab )
    return 2
end

function BargainKingSelectView:cellSizeForTable(tab, idx)
    return 275, 218
end

function BargainKingSelectView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return BargainKingSelectView