--永夜马戏团 新礼包上架提示入口
local superClass = require("game.CommonPopup.UiCompoentIcon")
local NCCircusTipIcon = class("NCCircusTipIcon",superClass)

function NCCircusTipIcon.create(iconSize, contentSize)
    local view = NCCircusTipIcon.new(iconSize)
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function NCCircusTipIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:refreshUI()
	registerNodeEventHandler(self)
	return true
end


function NCCircusTipIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

   
    local icon = getSafeSprite("NCCircus_icon_rukou.png", "ativity_icon_beiyong.png")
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
	
	local nameStr = getLang("52237594")
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=self.m_iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(self.m_iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)
    self:setVisible(true)
end
function NCCircusTipIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end
function NCCircusTipIcon:touchEvent()
	local guideId = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","NCCircus_config", "k4")
	local NCCircusCtl = require('game.NightCity.dockCity.NCCircusCtl').getInstance()
	NCCircusCtl:tryDestroyIcon()
end


return NCCircusTipIcon
