-- @Author:fenghaibin 
-- @Date: 2020-02-03
-- @Description: 情人节主题祝福-节日赠礼tab
local superClass = require("game.activity.ChristmasWishes.ChristmasWishesTaskView")
local ValentinesDayWishesTaskView = class("ValentinesDayWishesTaskView", superClass)
function ValentinesDayWishesTaskView:create(data, viewSize)
    local view = ValentinesDayWishesTaskView.new()
    Drequire("game.activity.ValentinesDayWishes.ValentinesDayWishesTaskView_ui"):create(view, 0, viewSize)
    view.ctl = require("game.activity.ValentinesDayWishes.ValentinesDayWishesController").getInstance()

    if view:initView(data) then 
    	return view 
    end
end

return ValentinesDayWishesTaskView