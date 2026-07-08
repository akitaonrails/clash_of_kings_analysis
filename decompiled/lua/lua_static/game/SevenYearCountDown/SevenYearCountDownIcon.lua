--周年倒计时入口
local superClass = require("game.flower.FlowerEntryIcon")
local SevenYearCountDownIcon = class("SevenYearCountDownIcon",superClass)

function SevenYearCountDownIcon.create(iconSize, contentSize)
    local view = SevenYearCountDownIcon.new(iconSize)
    view.m_mgrIns = nil
    if view:initView(iconSize, contentSize) then
        return view
    end
end


function SevenYearCountDownIcon:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.SevenYearCountDown.SevenYearCountDownCtl").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function SevenYearCountDownIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "SevenYearCountDown_face")
    local icon = getSafeSprite("SevenYearCountDown_enter.png", "ativity_icon_beiyong.png")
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
function SevenYearCountDownIcon:touchEvent()
	local ctl = self:getMgrIns()
	ctl:reqData(function()
		ctl:showPopView()
	end)
end


return SevenYearCountDownIcon
