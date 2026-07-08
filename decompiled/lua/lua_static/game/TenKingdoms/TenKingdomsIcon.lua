--十大王国icon入口
local superClass = require("game.flower.FlowerEntryIcon")
local TenKingdomsIcon = class("TenKingdomsIcon",superClass)

function TenKingdomsIcon.create(iconSize, contentSize)
    local view = TenKingdomsIcon.new(iconSize)
    view.m_mgrIns = nil
    if view:initView(iconSize, contentSize) then
        return view
    end
end
-- function TenKingdomsIcon:ctor()
-- 	self.m_mgrIns = nil
-- end

function TenKingdomsIcon:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.TenKingdoms.TenKingdomsController").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function TenKingdomsIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))    
    self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "TenKingdoms_face")
    local icon = getSafeSprite("tenKingdomsIcon.png", "ativity_icon_beiyong.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(icon)
	
	for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end

	self:setVisible(true)
end


return TenKingdomsIcon
