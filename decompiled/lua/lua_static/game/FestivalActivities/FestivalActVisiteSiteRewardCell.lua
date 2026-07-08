local FestivalActVisiteSiteRewardCell = class("FestivalActVisiteSiteRewardCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)

function FestivalActVisiteSiteRewardCell:create()
	local cell = FestivalActVisiteSiteRewardCell.new()
    Drequire("game.FestivalActivities.FestivalActVisiteSiteRewardCell_ui"):create(cell)
    return cell	
end
	
function FestivalActVisiteSiteRewardCell:ctor()
	 
end


function FestivalActVisiteSiteRewardCell:refreshCell(info , idx)
	
	  self.ui.m_titleLabel:setString(getLang(info.title))
	  self.ui:setTableViewDataSource("m_listTableView", info.items)
end



function FestivalActVisiteSiteRewardCell:onEnter()
  
end

function FestivalActVisiteSiteRewardCell:onExit()	


end

return FestivalActVisiteSiteRewardCell
