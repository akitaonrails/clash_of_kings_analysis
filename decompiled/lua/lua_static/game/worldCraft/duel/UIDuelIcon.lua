local superClass = require("game.CommonPopup.UiCompoentIcon")
local UIDuelIcon = class("UIDuelIcon",superClass)

function UIDuelIcon.create(iconSize, contentSize)
    local view = UIDuelIcon.new()
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function UIDuelIcon:ctor()
	
end

function UIDuelIcon:tryParseData(data)
	self.pointId = atoi(data.pointId)
	self:refreshUI()
end

function UIDuelIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	registerNodeEventHandler(self)
	-- self:refreshUI()
	return true
end

function UIDuelIcon:onEnterFrame(dt)
    
end

function UIDuelIcon:onEnter()
	
end

function UIDuelIcon:onExit()
	
end

function UIDuelIcon:refreshUI()
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
	
	local icon = CCLoadSprite:createSprite("craft_pic15.png")
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
	self:addChild(icon)
	
	self.t_name = cc.LabelTTF:create(getLang("45000219"), "Helvetica", 16)
    self.t_name:setPosition(ccp(self.m_iconSize.width / 2,  2))
    self.t_name:setAnchorPoint(ccp(0.5, 0) )
	self:addChild(self.t_name, 2)
    utils.attachBgToLabel(self.t_name)
	
	self:setVisible(true)
end

function UIDuelIcon:touchEvent()
	if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
		local point = WorldController:call("getPointByIndex", self.pointId)
		WorldMapView:call("instance"):call("gotoTilePoint", point)
	else
		SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, self.pointId)
	end
end

function UIDuelIcon:onSceneChanged(sceneId)
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(true)
	else
		self:setVisible(false)
	end
end

return UIDuelIcon