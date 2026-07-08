

local GoodsLockItemCell = class("GoodsLockItemCell", function()
	return CCTableViewCell:new()
end)


function GoodsLockItemCell:create()
	local view = GoodsLockItemCell.new()
	Drequire("game.ArkhamFactory.RoomLockModule.GoodsLockItemCell_ui"):create(view, 0)
	view.orgPosy = view.ui.m_rwdNode:getPositionY()
	view.orgScale = view:getScale()
	return view
end

function GoodsLockItemCell:refreshCell(info, idx)
	self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_iconNumLabel:setString("")

	self.ui.m_iconNumLabel:setString(info.num)

	local itemId_Int = atoi(info.itemId)
	CCCommonUtilsForLua:call("createGoodsIcon", itemId_Int, self.ui.m_cardSp, CCSizeMake(70, 70))
end

function GoodsLockItemCell:createParticle()
	local params = {}	
	params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
	params.tblPositions = {cc.p(38,38),cc.p(38,38),cc.p(38,38)}
	params.isCreateNewParNode = true
	params.scale = 1.5
	local particleNode = self.ui.m_iconSpNode:getChildByTag(GOODS_BG_TAG)
	if particleNode then
		particleNode:addChild(createParticlesNode(params))
	end
end


return GoodsLockItemCell