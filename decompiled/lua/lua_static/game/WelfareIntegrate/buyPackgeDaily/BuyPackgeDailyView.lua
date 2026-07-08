-- @Author:fenghaibin 
-- @Date: 2019-12-25
-- @Description: 日进斗金背景页 -- 适配pad 上下滑动

local BuyPackgeDailyView = class("BuyPackgeDailyView", function() return cc.Layer:create() end)
BuyPackgeDailyView.__index =  BuyPackgeDailyView

function BuyPackgeDailyView:create(viewSize)
    local view = BuyPackgeDailyView.new()
    Drequire("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyView_ui"):create(view, 0, viewSize)
    if view:initView() then
        return view
    end
    return false
end

function BuyPackgeDailyView:initView()
    local _data = {{}}
    self.ui:setTableViewDataSource("m_tableView", _data)
    return true
end


return BuyPackgeDailyView