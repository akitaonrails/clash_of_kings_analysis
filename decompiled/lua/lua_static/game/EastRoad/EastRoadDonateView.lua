--漫游东大路 捐献
local EastRoadDonateView = class("EastRoadDonateView", function( )
	  return PopupBaseView:create()
end)

function  EastRoadDonateView:ctor()
	self.ctrl = require("game.EastRoad.EastRoadCtl"):getInstance()
end

function EastRoadDonateView:create()
	local view = EastRoadDonateView.new()
    Drequire("game.EastRoad.EastRoadDonateView_ui"):create(view, 0)
    if view:initNode() then return view end
end

function EastRoadDonateView:initNode( )
	
	self.ctrl:reqDonateInfo()
	self:refreshUI()
    return true
end
function EastRoadDonateView:refreshUI()
	 self.ui.m_lbScore:setString(getLang("52045266")..self.ctrl.todayScore)
	 self.ui:setTableViewDataSource("m_listTableView",self.ctrl.donateItems)
end
function EastRoadDonateView:tableCellTouched(tab, cell)
    
end
function EastRoadDonateView:onEnter( )
	self:setTitleName(getLang("52045265"))
	registerScriptObserver(self, self.refreshUI, "EastRoad_refresh")
	
end
function EastRoadDonateView:onExit( )
    unregisterScriptObserver(self, "EastRoad_refresh")
end
return EastRoadDonateView