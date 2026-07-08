-- cok 文化狂欢节入口

local superClass = require("game.flower.FlowerEntryIcon")
local CulturalCarnivalIcon = class("CulturalCarnivalIcon",superClass)

function CulturalCarnivalIcon.create(iconSize, contentSize)
    local view = CulturalCarnivalIcon.new(iconSize)
    view.m_mgrIns = nil
    if view:initView(iconSize, contentSize) then
        return view
    end
end


function CulturalCarnivalIcon:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.CulturalCarnival.CulturalCarnivalCtl").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function CulturalCarnivalIcon:refreshUI()
    -- local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	-- bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    -- self:addChild(bg)
	local halfWidth = self.m_iconSize.width * 0.5
	local halfHeight = self.m_iconSize.height * 0.5
    CCLoadSprite:call("loadDynamicResourceByName", "CulturalCarnival_face")
	local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",self:getMgrIns():getActId(),"icon")
	if string.isNilOrEmpty(iconName) then
		iconName = "wenhuakuanghuanrukou"
	end
    local icon = getSafeSprite(string.format("%s.png", iconName), "ativity_icon_beiyong.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(icon)

	local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",self:getMgrIns():getActId(),"name")
	local labelName = cc.Marquee:createEasy(getLang(nameStr), {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(halfWidth,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
	self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)
	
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
function CulturalCarnivalIcon:touchEvent()
	local ctl = self:getMgrIns()
	ctl:showPopView()
end


return CulturalCarnivalIcon
