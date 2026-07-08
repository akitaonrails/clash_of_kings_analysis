-- @Author: yanwei
-- @Date: 2023-01-05 15:41:09
-- @Last Modified by:   yanwei
-- @Last Modified time: 2023-01-05 15:41:09
-- 火鹰bossicon
local superClass = Drequire("game.UIComponent.CommonTouchScaleNode")
local FireEagleBossIcon = class('FireEagleBossIcon', superClass)
function FireEagleBossIcon.create( iconSize, contentSize )
	local node = FireEagleBossIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function FireEagleBossIcon:initView( iconSize, contentSize )
    iconSize = cc.size(90, 90)
	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
    CCLoadSprite:call("loadDynamicResourceByName", "FireBoss_face")
	local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")
	self:addChild(bgSpr)
	bgSpr:setPosition(pos)

	local iconPic = "fireboss_icon.png"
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

function FireEagleBossIcon:touchEvent( ... )
	--boss位置
	local control = FireEagleBossController:getInstance()
	local stage = control:getServerConfigData('stage') or '1'
	LogController:postEventLog("BI_RAMADAN_ACTIVITY_FIREHAWK_LEFTENTER", {stage = stage})
    control:openView()
end

function FireEagleBossIcon:onSceneChanged(sceneId)
	self.sceneId = sceneId
	self:setVisible(sceneId == SCENE_ID_WORLD)
end


return FireEagleBossIcon
