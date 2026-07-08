-- @Author: yanwei
-- @Date: 2022-07-22 16:40:26
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-07-22 16:40:26
-- 新手boss图标
local superClass = Drequire("game.UIComponent.CommonTouchScaleNode")
local TutorialBossIcon = class('TutorialBossIcon', superClass)
function TutorialBossIcon.create( iconSize, contentSize )
	local node = TutorialBossIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function TutorialBossIcon:initView( iconSize, contentSize )
    iconSize = cc.size(90, 90)
	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	CCLoadSprite:call("loadDynamicResourceByName", "TutorialBoss_face")
	local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")
	self:addChild(bgSpr)
	bgSpr:setPosition(pos)

	local iconPic = "tutorialboss_icon.png"
    local sf = CCLoadSprite:call("getSF",iconPic)
    if sf == nil then
		iconPic = "ativity_icon_beiyong.png"
	end
	local iconSpr = CCLoadSprite:call("createSprite", iconPic)
	CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, iconSize.width, true)
	iconSpr:setPosition(pos)
	self:addChild(iconSpr)
	self:setScale(0.8)
    return true
end

function TutorialBossIcon:touchEvent( ... )
	--boss位置
	local control = TutorialBossController:getInstance()
	local stage = control:getServerConfigData('stage') or '1'
	LogController:postEventLog(LOG_TUTORIAL_CLICK, {stage = stage})
    control:openView()
end

function TutorialBossIcon:onSceneChanged(sceneId)
	self.sceneId = sceneId
	self:setVisible(sceneId == SCENE_ID_WORLD)
end


return TutorialBossIcon
