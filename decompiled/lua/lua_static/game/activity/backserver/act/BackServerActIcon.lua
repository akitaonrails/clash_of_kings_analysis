-- 回归狂欢活动入口
local superClass = Drequire("game.UIComponent.CommonTouchScaleNode")
local BackServerActIcon = class('BackServerActIcon', superClass)
local BackServerActCtl = require("game.activity.backserver.act.BackServerActCtl").getInstance()
function BackServerActIcon.create( iconSize, contentSize)
	local node = BackServerActIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function BackServerActIcon:initView( iconSize, contentSize )
	registerNodeEventHandler(self)
	self.params = params or nil

    iconSize = cc.size(100, 100)
	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	CCLoadSprite:call("loadDynamicResourceByName", "Backserver_face")
	local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")	
	self:addChild(bgSpr)
	bgSpr:setPosition(pos)

	local iconPic = "backserver_icon_activity.png"
    local sf = CCLoadSprite:call("getSF",iconPic)
    if sf == nil then
		iconPic = "ativity_icon_beiyong.png"
	end
	local iconSpr = CCLoadSprite:call("createSprite", iconPic)	
	CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, iconSize.width, true)
	iconSpr:setPosition(pos)
	self:addChild(iconSpr)

	local nameStr = getLang("364008")
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)

	self:setScale(0.8)

    return true
end

function BackServerActIcon:touchEvent( ... )
    BackServerActCtl:showPopview()
end

return BackServerActIcon
