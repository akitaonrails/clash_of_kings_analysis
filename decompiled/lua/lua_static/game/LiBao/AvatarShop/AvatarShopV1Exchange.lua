-- @Author: tangwen
-- @Desc:   新版皮肤商城兑换
-- @Note:   None

local superClass = Drequire("game.avatar.AvatarViewEx")
local AvatarShopV1Exchange = class('AvatarShopV1Exchange',superClass)

function AvatarShopV1Exchange.create(activeStoreTag)
	local view = AvatarShopV1Exchange.new()
	view.m_avatarSubObj = true
	Drequire("game.avatar.AvatarViewEx_ui"):create(view, 1)
    if view:initSelf(activeStoreTag) then

    	view:postInit()
        return view
    end
    return nil
end

function AvatarShopV1Exchange:postInit(  )
	self:hideOldUI()

	-- self:offsetLeftBtn(-90)
end

function AvatarShopV1Exchange:hideOldUI(  )
	cclog("do hideOldUI,,,,")
    local t = {
        -- self.ui.m_topNode,
        self.ui.m_nodeTab,
        self.ui.m_sceneNode,
        self.ui.m_roomNode,
        self.ui.m_nodeDressIntr,
        self.ui.m_nodeFetters,
        -- self.ui.m_crystalSprite,
        -- self.ui.m_crystalLabel,
        -- self.ui.m_goldSprite,
        -- self.ui.m_goldLabel,
        -- self.ui.m_pieceSprite,
        -- self.ui.m_pieceLabel,
        self.ui.m_nodeSkinScale
    }

    for _,v in ipairs(t) do
        v:setVisible(false)
    end

    self.ui.m_topNode:setPositionY( self.ui.m_topNode:getPositionY(  ) - 1 )
    self:changeASCENE()
end

function AvatarShopV1Exchange:offsetLeftBtn( offy )
	self:runAction(utils.getDelayAction( 0.2, function (  )
		local arrs = {self.ui.m_sceneNode,self.ui.m_roomNode,self.ui.m_nodeDressIntr}
		for _,v in ipairs(arrs) do
			v:setPositionY( v:getPositionY(  ) + offy )
		end
	end ))
	
end

function AvatarShopV1Exchange:setDynTitle( txt )
end

return AvatarShopV1Exchange