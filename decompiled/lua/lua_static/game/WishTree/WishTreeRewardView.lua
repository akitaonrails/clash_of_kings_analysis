-- @Author: yanwei
-- @Date: 2022-05-23 14:17:54
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-05-23 14:17:54
-- 许愿树奖励界面重构
local WishTreeRewardView = class('WishTreeRewardView', PopupBaseView)
local WishTreeRewardCell = Drequire('game.WishTree.WishTreeRewardCell')
local Utils = Drequire('game.formationTrain.utils.Utils')

function WishTreeRewardView:create()
    local view = WishTreeRewardView.new()
    Drequire("game.WishTree.WishTreeRewardView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function WishTreeRewardView:initView()
    -- body
    registerTouchHandler(self)
    self.m_listData = {}
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self})
    self.ctrl = require("game.WishTree.WishTreeController").getInstance()

    self:updateView()

    self.ui.m_lbTitle:setString(getLang('380265'))--380265=查看礼物
    self.ui.m_lblDes1:setString(getLang('380266')) --380266=消耗物品
    self.ui.m_lblDes2:setString(getLang('380267')) --380267=消耗数量
    self.ui.m_lblDes3:setString(getLang('380268')) --380268=返还数量
    return true
end

function WishTreeRewardView:updateView()
    -- 刷新UI
    self.m_listData = self.ctrl:getHistoryList()
    Utils.reloadData(self.m_tableView)
end

function WishTreeRewardView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = WishTreeRewardCell:create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx)
    return cell
end

function WishTreeRewardView:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function WishTreeRewardView:cellSizeForTable(tab, idx)
    return 550, 100
end

function WishTreeRewardView:onTouchBegan( x,y )
    if not touchInside(self.ui.m_touchLayer, x, y) then
      return true
    end
    return false
end

function WishTreeRewardView:onTouchMoved()
    -- body
end
 
function WishTreeRewardView:onTouchEnded( x,y )
    if not touchInside(self.ui.m_touchLayer, x, y) then
        PopupViewController:call("removePopupView", self)
    end
end

function WishTreeRewardView:onClickClose()
    self:call('closeSelf')
end

function WishTreeRewardView:onEnter()
    -- body
    registerScriptObserver(self, self.updateView, "WishTree_receive_history")
end

function WishTreeRewardView:onExit()
    -- body
    unregisterScriptObserver(self, "WishTree_receive_history")
end

return WishTreeRewardView
