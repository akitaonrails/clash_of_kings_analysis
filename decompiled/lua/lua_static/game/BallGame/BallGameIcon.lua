--新手引导变强功能 入口
local superClass = Drequire("game.UIComponent.CommonTouchScaleNode")
local BallGameIcon = class('BallGameIcon', superClass)

function BallGameIcon.create( iconSize, contentSize )
	local node = BallGameIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function BallGameIcon:initView( iconSize, contentSize )
	--self:setPosition(ccp(-150,210))
	iconSize = cc.size(100, 100)
	
    self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	CCLoadSprite:call("loadDynamicResourceByName", "BallGame_face")
	local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")	
	self:addChild(bgSpr)
	bgSpr:setPosition(pos)

	local iconPic = "ball_game_icon.png"
    local sf = CCLoadSprite:call("getSF",iconPic)
    if sf == nil then
		iconPic = "ativity_icon_beiyong.png"
	end
	local iconSpr = CCLoadSprite:call("createSprite", iconPic)	
	CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, iconSize.width, true)
	iconSpr:setPosition(pos)
	self:addChild(iconSpr)

	local nameStr = getLang("52396221")
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)
    return true
end

function BallGameIcon:touchEvent( ... )
	--跳转日常 小球
	CCCommonUtilsForLua.jumpToTarget(117,"integrateBallGame")
end

function BallGameIcon:onSceneChanged(sceneId)
	if atoi(self.iconType) ~= 1 then
		if sceneId == SCENE_ID_WORLD then
			self:setVisible(false)
		else
			self:setVisible(true)
		end
	end
end
function BallGameIcon:getGuideNodeByKey(key)
   
end


return BallGameIcon