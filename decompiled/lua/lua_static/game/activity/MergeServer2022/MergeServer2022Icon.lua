--合服活动2022 入口
local superClass = Drequire("game.UIComponent.CommonTouchScaleNode")
local MergeServer2022Icon = class('MergeServer2022Icon', superClass)
local MergeServer2022Ctr = require("game.activity.MergeServer2022.MergeServer2022Ctr").getInstance()
function MergeServer2022Icon.create( iconSize, contentSize )
	local node = MergeServer2022Icon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function MergeServer2022Icon:initView( iconSize, contentSize )
	registerNodeEventHandler(self)
    iconSize = cc.size(100, 100)
	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	
	local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")	
	self:addChild(bgSpr)
	bgSpr:setPosition(pos)

	local iconPic = "glory6Cure.png"
    local sf = CCLoadSprite:call("getSF",iconPic)
    if sf == nil then
		iconPic = "ativity_icon_beiyong.png"
	end
	local iconSpr = CCLoadSprite:call("createSprite", iconPic)	
	CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, iconSize.width, true)
	iconSpr:setPosition(pos)
	self:addChild(iconSpr)
    
	local nameStr = getLang("360600")
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)
    self:setScale(0.8)
	local sceneId = SceneController:call("getCurrentSceneId")
	self:setVisible(sceneId == SCENE_ID_MAIN)
    return true
end

function MergeServer2022Icon:touchEvent( ... )
	--boss位置
    MergeServer2022Ctr:showPopview(1)
end

function MergeServer2022Icon:onSceneChanged(sceneId)
	self.sceneId = sceneId
	self:setVisible(sceneId == SCENE_ID_MAIN)
end

function MergeServer2022Icon:onEnter()

	
end
function MergeServer2022Icon:onExit()
	
end
return MergeServer2022Icon
