local RebateAreaMainCell = class("RebateAreaMainCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)



function RebateAreaMainCell:create()
	local cell = RebateAreaMainCell.new()
    Drequire("game.activity.toNewServer.RebateArea.RebateAreaMainCell_ui"):create(cell)
    return cell	
end
	
function RebateAreaMainCell:ctor()
	 self.controller = require("game.activity.toNewServer.RebateArea.RebateAreaMainViewCtr").getInstance()
	 self.leftTime = 0
end


function RebateAreaMainCell:refreshCell(info , idx)
	
	  self.ui.m_iconNode:removeAllChildren()
	  local spr = getSafeSprite(info.icon, "Ativity_iconLogo_1.png")
	  CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 116, true)
	  self.ui.m_iconNode:addChild(spr)
	  self.ui.m_objName:setString(getLang(info.title))
	  self:setSelect(info.isSelect)
     
end
function RebateAreaMainCell:setSelect( isTrue )
	self.ui.m_beSelectSpr:setVisible(isTrue)

end

function RebateAreaMainCell:onEnter()
  
end

function RebateAreaMainCell:onExit()	


end







return RebateAreaMainCell
