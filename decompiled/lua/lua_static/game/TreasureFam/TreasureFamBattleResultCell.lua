local TreasureFamBattleResultCell = class("TreasureFamBattleResultCell", function()
    return cc.Layer:create()
end)

function TreasureFamBattleResultCell:create(idx)
    local ret = TreasureFamBattleResultCell.new()
    Drequire("game.TreasureFam.TreasureFamBattleResultCell_ui"):create(ret)
    return ret
end

function TreasureFamBattleResultCell:refreshCell(info , idx)
	local itemId = info.itemID
	local icon = CCCommonUtilsForLua:getPropById(itemId, "icon") .. ".png"
	-- local spr = CCLoadSprite:call("createSprite", icon)
	local spr = CCLoadSprite:call("createSprite", icon, CCLoadSpriteType.CCLoadSpriteType_GOODS)
	self.ui.m_iconNode:addChild(spr)
	self.ui.m_numLabel:setString("X"..info.num)
end

function TreasureFamBattleResultCell:onEnter(  )
end

function TreasureFamBattleResultCell:onExit( )
end

function TreasureFamBattleResultCell:onEnterFrame()

end

return TreasureFamBattleResultCell