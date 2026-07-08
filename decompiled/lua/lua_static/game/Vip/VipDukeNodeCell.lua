local VipDukeNodeCell = class("VipDukeNodeCell",cc.Node)

-- local CellType = utils.toNumberEnum({
--     {"Effect",1},
--     {"Status"},


--     {"None"},
-- })

function VipDukeNodeCell:ctor()
    utils.loadCCB( self, "ccbi/Lua_VipDetailHasDukeCell.ccbi" )
end

function VipDukeNodeCell:setData( data )
	local desc = data.desc
	local icon =  require("game.Vip.VipDukeMgr").getInstance():id2icon(desc)
	local update_ = data.update_
	local new_ = data.new_

	self.m_upFlag:setVisible(table.contains(update_,desc[1]))
	self.m_new_flag:setVisible(table.contains(new_,desc[1]))

	local arrageLeft = self.m_arrageLeft
	if not arrageLeft then
        arrageLeft = utils.getExtendClass( "arrangeHorrizenCenter" ).create(self.m_descRoot,6,420,1)
	    self.m_arrageLeft = arrageLeft
	end

	self.m_desText:setString( getLang( desc[1],desc[2] ) )
	-- self.m_valueText:setString( desc[2] )
	arrageLeft:refreshLayout()

	local iconSpr = self.m_iconSpr
	if not iconSpr then
		local isDef
	    iconSpr,isDef = utils.getSafeSprite( icon .. '.png', 'worldBossMail.png' )
	    self.m_iconSpr = iconSpr

	    self.m_picNode:addChild(iconSpr)
	else
		local sf = utils.getSafeSpriteFrame( icon .. '.png', 'worldBossMail.png' )
		iconSpr:setSpriteFrame(sf)
	end
	
end

function VipDukeNodeCell:getHeight(  )
	local cellHeight = self.m_cellHeight
	if not cellHeight then
	    cellHeight = self.m_root:getContentSize(  ).height + 5
	    self.m_cellHeight = cellHeight
	end
	return cellHeight
end

return VipDukeNodeCell