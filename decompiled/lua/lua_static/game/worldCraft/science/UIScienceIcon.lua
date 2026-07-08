local superClass = require("game.CommonPopup.UiCompoentIcon")
local UIScienceIcon = class("UIScienceIcon",superClass)

function UIScienceIcon.create(iconSize, contentSize)
    local view = UIScienceIcon.new()
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function UIScienceIcon:ctor()
	
end

function UIScienceIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	registerNodeEventHandler(self)
	self:refreshUI()
	return true
end

function UIScienceIcon:onEnter()

end

function UIScienceIcon:onExit()
	
end

function UIScienceIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))

    self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
	
	local icon = CCLoadSprite:createSprite("craft_pic17.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	self:addChild(icon)
	
	self.t_name = cc.LabelTTF:create(getLang("45000226"), "Helvetica", 16)
    self.t_name:setPosition(ccp(self.m_iconSize.width / 2,  2))
    self.t_name:setAnchorPoint(ccp(0.5, 0) )
	self:addChild(self.t_name, 2)
    utils.attachBgToLabel(self.t_name)
	
	self:setVisible(true)
end

function UIScienceIcon:touchEvent()
    local sciView = Drequire("game.worldCraft.science.ScienceMainView"):create()
    PopupViewController:addPopupInView(sciView)
end

function UIScienceIcon:onSceneChanged(sceneId)
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(true)
	else
		self:setVisible(false)
	end
end

return UIScienceIcon