

local AbyssWarRewardItemCell = class("AbyssWarRewardItemCell",cc.Layer)

---------------------AbyssWarRewardItemCell-----------------------

function AbyssWarRewardItemCell:create()
	  
    local view = AbyssWarRewardItemCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarRewardItemCell.ccbi",0,nil,true,nil)
	if view:init() then
		return  view
	end 
	
	return nil 
end  

function AbyssWarRewardItemCell:init()

	return true 
end 


function AbyssWarRewardItemCell:refreshCell(params)
   
	 self.ui.m_pNodeNum:setVisible(true)
     self.config = params
	 self.ui.m_picNode:removeAllChildren()
     --local tbl  = {itemId = self.config.value.id,type = tonumber(self.config.type) , num = tostring(self.config.value.num)  or 0}
     LibaoCommonFunc.createRewardItemInfo(self.config,self.ui.m_picNode,96, nil,self.ui.m_numLabel, nil, true)
	-- self.ui.m_picNode:setScale(0.8)
    self:setScale(0.8)
end 

return AbyssWarRewardItemCell