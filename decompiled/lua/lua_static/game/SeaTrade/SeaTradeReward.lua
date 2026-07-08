
--码头航海贸易 选择奖励
local SeaTradeReward = class('SeaTradeReward', PopupBaseView)
local SeaTradeCtl = require('game.SeaTrade.SeaTradeCtl'):getInstance()

function SeaTradeReward:create(shipInfo,index)
    CCLoadSprite:call("loadDynamicResourceByName", "Epoch_face")
    local view = SeaTradeReward.new()
    Drequire("game.SeaTrade.SeaTradeReward_ui"):create(view, 0)
    if view:initView(shipInfo,index) then
        return view
    end
end

function SeaTradeReward:initView(shipInfo,index)
    self.shipInfo = shipInfo
    self.index = index
    self:registerTouchFuncs()
    self.ui:setTableViewDataSource("m_listTableView", SeaTradeCtl:getRewardList(shipInfo))
    return true
end

function SeaTradeReward:onTouchBegan(x, y)
    if not touchInside(self.ui.m_sprBG, x, y) then
        return true
    end
end

function SeaTradeReward:onTouchMoved(x, y)

end

function SeaTradeReward:onTouchEnded(x, y)
    if  not touchInside(self.ui.m_sprBG, x, y) then
        self:call('closeSelf')
    end
end

function SeaTradeReward:onClickClose()
    self:call('closeSelf')
end
function  SeaTradeReward:selectItem(selectItem)
    SeaTradeCtl:reqSelect(self.shipInfo.uuid,selectItem,self.index)
    self:onClickClose()

end

function SeaTradeReward:onEnter()
    -- body
    SeaTradeCtl:getEvent('MSG_SEATRADE_SELECT'):add(self.selectItem,self)
end

function SeaTradeReward:onExit()
    -- body
    SeaTradeCtl:getEvent('MSG_SEATRADE_SELECT'):remove(self.selectItem,self)
end

return SeaTradeReward