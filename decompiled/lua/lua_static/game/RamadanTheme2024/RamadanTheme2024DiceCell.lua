
local RamadanTheme2024DiceCell = class("RamadanTheme2024DiceCell", function()
	return CCTableViewCell:new()
end)

function RamadanTheme2024DiceCell:create()
	local view = RamadanTheme2024DiceCell.new()
  utils.getExtendClass( "Template_ui" ):create(view,"RamadanTheme2024DiceCell.ccbi",1,nil,true,{})
	--Drequire("game.RamadanTheme2024.RamadanTheme2024DiceCell_ui"):create(view, 0)
	return view
end
function RamadanTheme2024DiceCell:refreshCell(info, idx)
	self.ui.m_iconSpNode:removeAllChildren()
	LibaoCommonFunc.createItemInfoShow(info, self.ui.m_iconSpNode, 60, nil,  self.ui.m_iconNumLabel, nil, true)
  local spritebg =self.ui.m_iconSpNode:getChildByTag(GOODS_BG_TAG)
  spritebg:setVisible(false)
  if info.num <= 0 then
		self:setGray(self.ui.m_iconSpNode)
	end
end

function RamadanTheme2024DiceCell:setGray( node )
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
return RamadanTheme2024DiceCell