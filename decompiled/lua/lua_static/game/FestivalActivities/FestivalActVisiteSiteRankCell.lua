local FestivalActVisiteSiteRankCell = class("FestivalActVisiteSiteRankCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)

function FestivalActVisiteSiteRankCell:create()
	local cell = FestivalActVisiteSiteRankCell.new()
    Drequire("game.FestivalActivities.FestivalActVisiteSiteRankCell_ui"):create(cell)
    return cell	
end
	
function FestivalActVisiteSiteRankCell:ctor()
	 
end


function FestivalActVisiteSiteRankCell:refreshCell(info , idx)
	self.ui.m_titleLabel:setString(os.date("%Y-%m-%d", info.time))
	for i=1,4 do
        self.ui["m_node"..i]:setVisible(info.rank[i] ~= nil)
		if info.rank[i] then
			self.ui["m_nodeRank"..i]:setVisible(info.rank[i].rank < 4 and info.rank[i].rank > 0)
			self.ui["m_nodeSpr"..i]:removeAllChildren()
			self.ui["m_nodeSpr"..i]:addChild(CCLoadSprite:call("createSprite",info.rank[i].pic))
			self.ui["m_nodeSpr"..i]:setScale(info.rank[i].picScale)
			self.ui["m_lbHot"..i]:setString(info.rank[i].hot)
            self.ui["m_lbName"..i]:setString(info.rank[i].name)
			 local rankFrame = CCLoadSprite:call("getSF", info.rank[i].rankPic)
            if rankFrame then
                 self.ui["m_sprRank"..i]:setSpriteFrame(rankFrame)
            end
		end
	end
end



function FestivalActVisiteSiteRankCell:onEnter()
  
end

function FestivalActVisiteSiteRankCell:onExit()	


end

return FestivalActVisiteSiteRankCell
