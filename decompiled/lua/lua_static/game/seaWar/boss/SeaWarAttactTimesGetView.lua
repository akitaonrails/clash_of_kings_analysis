
-- 新海域攻击次数获取View
local SeaWarAttactTimesGetView = class("SeaWarAttactTimesGetView",
    function()
        return PopupBaseView:create()
    end
)
SeaWarAttactTimesGetView.__index = SeaWarAttactTimesGetView

function SeaWarAttactTimesGetView:create(params)
    local view = SeaWarAttactTimesGetView.new()
    Drequire("game.seaWar.boss.SeaWarAttactTimesGetView_ui"):create(view)
    if view:initView(params) then
        return view
    end
    return ret
end

function SeaWarAttactTimesGetView:initView(params)
    self.m_params = params
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    local giftTbl = self.swCtrl:getBuyTimesGiftId()
    local data = { }
    table.insert(data, params)
    for k, v in ipairs(giftTbl) do
        local vTbl = string.split(v, ",")
        local tmp = {
            saEcItem = params.saEcItem,
            exchange_id = vTbl[1],
            exchange_des = vTbl[2],
            exchange_num = vTbl[3],
            type = 2,
            typeStr = params.typeStr,
            notOp = params.notOp
        }
        table.insert(data, tmp)
    end
	self.ui:setTableViewDataSource("m_tableView", data)
	self.ui.m_tableView:reloadData()
    
    return true
end

function SeaWarAttactTimesGetView:reloadData()
    self.ui.m_tableView:reloadData()
end

function SeaWarAttactTimesGetView:onEnter()
    registerScriptObserver(self, self.reloadData, PAYMENT_COMMAND_RETURN)
end

function SeaWarAttactTimesGetView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function SeaWarAttactTimesGetView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function SeaWarAttactTimesGetView:onTouchMoved(x, y)
    self.touchedInView = false
end

function SeaWarAttactTimesGetView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onCloseButtonClick()
    end
end

function SeaWarAttactTimesGetView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return SeaWarAttactTimesGetView

