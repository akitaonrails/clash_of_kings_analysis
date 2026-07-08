--[[ 
    首充礼包界面
    2019.7.17   Awen
 ]]
local integrateFirstChargeView = class("integrateFirstChargeView", function() return cc.Layer:create() end)
integrateFirstChargeView.__index =  integrateFirstChargeView

local FirstChargeController = require("game.WelfareIntegrate.firstCharge.FirstChargeController").getInstance()

function integrateFirstChargeView:create(viewSize)
    local view = integrateFirstChargeView.new()
    Drequire("game.WelfareIntegrate.firstCharge.integrateFirstChargeView_ui"):create(view, 0, viewSize)
    if view:initView() then
        return view
    end
    return false
end

function integrateFirstChargeView:initView()
    local _data = {{}}
    self.ui:setTableViewDataSource("m_tableView", _data)
    return true
end


return integrateFirstChargeView