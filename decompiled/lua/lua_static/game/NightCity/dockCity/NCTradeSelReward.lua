-- @Author: yanwei
-- @Date: 2021-05-26 16:53:32
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-26 16:53:32
-- 选择奖励
local NCTradeSelReward = class('NCTradeSelReward', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local NCTradeController = require('game.NightCity.control.NCTradeController')

function NCTradeSelReward:create(shipInfo)
    CCLoadSprite:call("loadDynamicResourceByName", "Epoch_face")
    local view = NCTradeSelReward.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCTradeSelReward.ccbi",1,nil,true,
        {'onClickClose'})
    if view:initView(shipInfo) then
        return view
    end
end

function NCTradeSelReward:initView(shipInfo)
    self:registerTouchFuncs()
    self.m_shipInfo = shipInfo
    self.control = NCTradeController:getInstance()
    self.m_dataList = self.control:getSelRewardList(shipInfo)
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self})

    Utils.reloadData(self.m_tableView)

    self.ui.m_titleLabel:setString(getLang('52226947'))-- 52226947=请选择您要贸易的物品
    self.ui.m_lblDesc:setString(getLang('52226948')) -- 52226948=每种物品同时只能贸易一次哦！
    return true
end

function NCTradeSelReward:cellSizeForTable(tab, idx)
    return 440, 90
end

function NCTradeSelReward:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.NightCity.dockCity.NCTradeSelRewardCell'):create(self.m_shipInfo)
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function NCTradeSelReward:numberOfCellsInTableView(tab, idx)
    return #self.m_dataList
end

function NCTradeSelReward:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
    end
    return true
end

function NCTradeSelReward:onTouchMoved(x, y)

end

function NCTradeSelReward:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBG, x, y)==false then
        self:onClickClose()
    end
end

function NCTradeSelReward:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function NCTradeSelReward:onSelReward(rewardInfo)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:onClickClose()
end

function NCTradeSelReward:onEnter()
    -- body
    NightCityController:getInstance():listen(NightCityEvents.DockOnSelect, self.onSelReward, self)
end

function NCTradeSelReward:onExit()
    -- body
    NightCityController:getInstance():ignoreScope(self)
end

return NCTradeSelReward