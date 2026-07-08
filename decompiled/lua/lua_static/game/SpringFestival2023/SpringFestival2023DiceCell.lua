
local SpringFestival2023DiceCell = class("SpringFestival2023DiceCell", function()
	return CCTableViewCell:new()
end)

function SpringFestival2023DiceCell:create()
	local view = SpringFestival2023DiceCell.new()
  utils.getExtendClass( "Template_ui" ):create(view,"SpringFestival2023DiceCell.ccbi",1,nil,true,{})
	--Drequire("game.SpringFestival2023.SpringFestival2023DiceCell_ui"):create(view, 0)
	return view
end
function SpringFestival2023DiceCell:refreshCell(info, idx)
	self.ui.m_iconSpNode:removeAllChildren()
	LibaoCommonFunc.createItemInfoShow(info, self.ui.m_iconSpNode, 60, nil,  self.ui.m_iconNumLabel, nil, true)
  local spritebg =self.ui.m_iconSpNode:getChildByTag(GOODS_BG_TAG)
  spritebg:setVisible(false)
  if info.num <= 0 then
		self:setGray(self.ui.m_iconSpNode)
	end
  self.ui.m_iconSpNode:setPositionY(27)
  self.ui.m_iconNumLabel:setPosition(cc.p(50, 0))
end

function SpringFestival2023DiceCell:setGray( node )
    -- body
      local spritebg =node:getChildByTag(GOODS_BG_TAG)
      local spriteicon =node:getChildByTag(GOODS_ICON_TAG)
      if spritebg then
         CCCommonUtilsForLua:call("setSpriteGray", spritebg, true)
      end

      if spriteicon then
          CCCommonUtilsForLua:call("setSpriteGray", spriteicon, true)
      end
end
return SpringFestival2023DiceCell