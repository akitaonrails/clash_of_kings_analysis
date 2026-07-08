
--暂时废弃
local OLegendGhostsRepairView = class("OLegendGhostsRepairView", cc.Layer)

function OLegendGhostsRepairView:create()
    local view = OLegendGhostsRepairView.new()
    Drequire("game.OutlandLegend.OLegendGhostsRepairView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function OLegendGhostsRepairView:ctor()
  
 
end

--miniMap
function OLegendGhostsRepairView:initView()
   
    return true
end


function OLegendGhostsRepairView:onEnter()
 
end 

function OLegendGhostsRepairView:onExit()

end 


return OLegendGhostsRepairView