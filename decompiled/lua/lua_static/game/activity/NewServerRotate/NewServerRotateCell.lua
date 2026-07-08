
-- 新服金币转盘cell
local NewServerRotateCell = class('NewServerRotateCell', cc.Node)

function NewServerRotateCell:create(ccbi)
	local ccb = ccbi or "NewServerRotateCell"
    local cell = NewServerRotateCell.new()
    CCBLoadFile(ccb, cell)
    cell:initCell()
    return cell
end

function NewServerRotateCell:initCell()
	self:setAnchorPoint(0.5,0.5)
	self.curRotation = 0
end

function NewServerRotateCell:refreshCell(info, idx)
    -- 刷新cell
	local color = CCCommonUtilsForLua:call("getPropById", info.value.id, "color")
	local icon = info.wheelType == 1 and "lucky_circle_" or "lucky_star_"
	-- local color = "color_c_0"..".png"
	local sf = CCLoadSprite:call("getSF", icon..color..".png")
    self.m_sprColor:setSpriteFrame(sf)
	
    self.m_nodeItem:removeAllChildren()
    LibaoCommonFunc.createRewardItemInfo(info, self.m_nodeItem, 60, nil, nil, nil, true)
    self.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
	self.m_lbItemNum:setString(info.value and info.value.num or 0)
	if info.isEffect then 
		self:createParticle( self.m_nodeItem)
	end
end

function NewServerRotateCell:createParticle(parentNode, blingScale)
	for j=0,2 do
        local particle = ParticleController:call("createParticle", "DragonCristal_4_"..tostring(j))
        particle:setScale(blingScale or 1)
        local size = parentNode:getContentSize()
        particle:setContentSize(size)
        parentNode:addChild(particle, -1)
    end
end

function NewServerRotateCell:setRotationFunc( degree )
    

	if self.m_nodeItem and self.m_lbItemNum then
		self.m_nodeItem:setRotation(-degree)
		self.m_lbItemNum:setRotation(-degree)
		self.m_lbBg:setRotation(-degree)
	end
	
end


return NewServerRotateCell