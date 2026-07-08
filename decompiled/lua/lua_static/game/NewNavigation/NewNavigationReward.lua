
--码头航海贸易 选择奖励
local NewNavigationReward = class('NewNavigationReward', PopupBaseView)
local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()

function NewNavigationReward:create(shipInfo,index)
    CCLoadSprite:call("loadDynamicResourceByName", "Epoch_face")
    local view = NewNavigationReward.new()
    Drequire("game.NewNavigation.NewNavigationReward_ui"):create(view, 0)
    if view:initView(shipInfo,index) then
        return view
    end
end

function NewNavigationReward:initView(shipInfo,index)
    self.shipInfo = shipInfo
    self.index = index
    self:registerTouchFuncs()
    self.ui:setTableViewDataSource("m_listTableView", NewNavigationCtl:getRewardListByType(shipInfo.type))
    return true
end

function NewNavigationReward:onTouchBegan(x, y)
    if not touchInside(self.ui.m_sprBG, x, y) then
        return true
    end
end

function NewNavigationReward:onTouchMoved(x, y)

end

function NewNavigationReward:onTouchEnded(x, y)
    if  not touchInside(self.ui.m_sprBG, x, y) then
        self:call('closeSelf')
    end
end

function NewNavigationReward:onClickClose()
    self:call('closeSelf')
end
function  NewNavigationReward:selectItem(selectItem)

    NewNavigationCtl:reqSelect(self.shipInfo.uuid,selectItem.itemId,selectItem.configId,self.index)
    self:onClickClose()

end

function NewNavigationReward:onEnter()
    -- body
    NewNavigationCtl:getEvent('MSG_SEATRADE_SELECT'):add(self.selectItem,self)
end

function NewNavigationReward:onExit()
    -- body
    NewNavigationCtl:getEvent('MSG_SEATRADE_SELECT'):remove(self.selectItem,self)
end

return NewNavigationReward