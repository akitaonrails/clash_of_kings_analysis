local NewServerFirstPayIcon = class("NewServerFirstPayIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
function NewServerFirstPayIcon.create(iconSize, contentSize)
	local view = NewServerFirstPayIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

-- game/activity/newServerFirstPay/NewServerFirstPayIcon.lua 

function NewServerFirstPayIcon:initView(iconSize, contentSize)
	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	CCLoadSprite:call("doResourceByCommonIndex", 513, true)
	local iconPic = "newServerFirstPayIcon.png"
    local sf = CCLoadSprite:call("getSF",iconPic)
    if sf == nil then
		iconPic = "ativity_icon_beiyong.png"
	end
	local iconSpr = CCLoadSprite:call("createSprite", iconPic)
	CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, iconSize.width, true)
	iconSpr:setPosition(pos)
	self:addChild(iconSpr)

	local nameStr = getLang("9460038")
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)

	return true
end

function NewServerFirstPayIcon:onEnter()
end

function NewServerFirstPayIcon:onExit()
end

function NewServerFirstPayIcon:initUI()
end

function NewServerFirstPayIcon:updateUI()
	-- self:setVisible(false)
end

function NewServerFirstPayIcon:touchEvent()
	local lua_path = "game.activity.newServerFirstPay.NewServerFirstPayView"
    local view = Drequire(lua_path):create()
    PopupViewController:addPopupInView(view)
end

function NewServerFirstPayIcon:onSceneChanged(sceneId)
	self:setVisible(sceneId == SCENE_ID_MAIN)
end

return NewServerFirstPayIcon