
local OLegendUnclockView = class("OLegendUnclockView",PopupBaseView)
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()


local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()

function OLegendUnclockView:create(mainView)
    local view = OLegendUnclockView.new()
     Drequire("game.OutlandLegend.map.OLegendUnclockView_ui"):create(view, 0)
	if view:initView(mainView) == false then
		return nil
	end
  	return view
end


function OLegendUnclockView:ctor()
  
end


--miniMap
function OLegendUnclockView:initView()
    

  
    return true
end

return OLegendUnclockView