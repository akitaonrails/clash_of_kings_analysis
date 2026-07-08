

------------------奖励cell----------------------
-----------------------------------------------

local FestivalActCoinFountainRewardCell = class("FestivalActCoinFountainRewardCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)

function FestivalActCoinFountainRewardCell:create()
	local cell = FestivalActCoinFountainRewardCell.new()
    Drequire("game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainRewardCell_ui"):create(cell)
    if cell:initNode() then
    	 return cell	
    end
   
end
	

function FestivalActCoinFountainRewardCell:initNode( ... )

	 self.numLabel = cc.LabelBMFont:create('', "pve_fnt_title.fnt")
	  self.numLabel:setAnchorPoint(cc.p(1, 0.5))
	  self.numLabel:setScale(1.4)
	

	  self.label = cc.Label:createWithSystemFont("x", "Helvetica", 40, cc.size(0.0,0))
      self.label:setAnchorPoint(cc.p(0.5, 0.5))
	 

	  self.countLabel = cc.LabelBMFont:create('', "pve_fnt_title.fnt")
      self.countLabel:setAnchorPoint(cc.p(0, 0.5))
	  self.countLabel:setScale(1.4)

	   self.ui.m_node1:addChild(self.numLabel)
	   self.ui.m_node3:addChild(self.countLabel)
	   self.ui.m_node2:addChild(self.label)
	   return true
	
end
function FestivalActCoinFountainRewardCell:ctor()
	
	 
	
end


function FestivalActCoinFountainRewardCell:refreshCell(info , idx)
	
      self.numLabel:setString(info.number)
      self.countLabel:setString(info.count)
	
end




function FestivalActCoinFountainRewardCell:onEnter()

  
  
end

function FestivalActCoinFountainRewardCell:onExit()	
	

end




return FestivalActCoinFountainRewardCell