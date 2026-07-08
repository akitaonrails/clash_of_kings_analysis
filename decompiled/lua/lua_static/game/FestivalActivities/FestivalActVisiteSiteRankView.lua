
---拜访古迹  奖励展示 页面

local FestivalActVisiteSiteRankView = class("FestivalActVisiteSiteRankView", function()
	return PopupBaseView:create()
end)

FestivalActVisiteSiteRankView.__index = FestivalActVisiteSiteRankView
 
function FestivalActVisiteSiteRankView:create(data)
	local view = FestivalActVisiteSiteRankView.new()
	Drequire("game.FestivalActivities.FestivalActVisiteSiteRankView_ui"):create(view, 0)
	if view:initView(data) then
		return view
	end
end

function FestivalActVisiteSiteRankView:initView(data)
	
    self.ui:setTableViewDataSource("m_tableview", data)
    return true
end


function FestivalActVisiteSiteRankView:refreshUI()
  
   
end

function FestivalActVisiteSiteRankView:onEnter()
  
    --registerScriptObserver(self, self.refreshUI, "")
end

function FestivalActVisiteSiteRankView:onExit()
   
   -- unregisterScriptObserver(self, "")
end

function FestivalActVisiteSiteRankView:onCloseButtonClick()
	self:call("closeSelf")
end

return FestivalActVisiteSiteRankView