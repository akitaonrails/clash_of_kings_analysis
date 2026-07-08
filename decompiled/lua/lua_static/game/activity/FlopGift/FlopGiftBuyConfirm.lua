-- @Author:fenghaibin 
-- @Date: 2021-11-03
-- @Description: 翻倍活动 兑换奖品确认框

local FlopGiftBuyConfirm = class("FlopGiftBuyConfirm", PopupBaseView)

function FlopGiftBuyConfirm:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"FlopGiftBuyConfirm.ccbi",0,nil,true)
	self:initView(params)
end

function FlopGiftBuyConfirm:initView(params)
    self:registerTouchFuncs()
    self.m_params = params
    self.ui.m_headTxt:setString(getLang('114109'))
    self:initTableView()
end

function FlopGiftBuyConfirm:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tableView.m_tableView:setBounceable(false)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function FlopGiftBuyConfirm:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    local rewardPool = self.m_params.rewardPool
    if luaIdx > #rewardPool then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.FlopGift.FlopGiftBuyConfirmCell"):create() 
    end
    local params = {
        parentIns = self,
        rewardData = rewardPool[luaIdx],
        selectInfo = self.m_params.selectInfo,
    } 
    cell:refreshCell(params, idx)
    return cell
end

function FlopGiftBuyConfirm:numberOfCellsInTableView()
    local rewardPool = self.m_params.rewardPool
    return rewardPool and math.ceil(#rewardPool / 3) or 0
    -- return 3
end

function FlopGiftBuyConfirm:numberOfGridsInCell()
    return 3
end

function FlopGiftBuyConfirm:gridSizeForTable()
    return 160, 140
end

function FlopGiftBuyConfirm:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function FlopGiftBuyConfirm:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function FlopGiftBuyConfirm:onTouchMoved(x, y)
    self.touchedInView = false
end

function FlopGiftBuyConfirm:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onClickClose()
    end
end

return FlopGiftBuyConfirm