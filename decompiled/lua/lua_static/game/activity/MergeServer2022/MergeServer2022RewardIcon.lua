--合服活动2022 奖励入口
local superClass = Drequire("game.UIComponent.CommonTouchScaleNode")
local MergeServer2022RewardIcon = class('MergeServer2022RewardIcon', superClass)
local MergeServer2022Ctr = require("game.activity.MergeServer2022.MergeServer2022Ctr").getInstance()
function MergeServer2022RewardIcon.create( iconSize, contentSize )
	local node = MergeServer2022RewardIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function MergeServer2022RewardIcon:initView( iconSize, contentSize )
	registerNodeEventHandler(self)
    iconSize = cc.size(100, 100)
	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	CCLoadSprite:call("loadDynamicResourceByName", "activity_news")
	local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")	
	self:addChild(bgSpr)
	bgSpr:setPosition(pos)

	local iconPic = "actNews_icon.png"
    local sf = CCLoadSprite:call("getSF",iconPic)
    if sf == nil then
		iconPic = "ativity_icon_beiyong.png"
	end
	local iconSpr = CCLoadSprite:call("createSprite", iconPic)	
	CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, iconSize.width, true)
	iconSpr:setPosition(pos)
	self:addChild(iconSpr)
    self:setScale(0.8)
	
	local nameStr = getLang("360606")
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=iconSize.width, height=25}, 16, 8)
    labelName:setPosition(ccp(iconSize.width * 0.5,  -10))
    labelName:setAnchorPoint(ccp(0.5, 0))
    self:addChild(labelName, 2)
    utils.attachBgToLabel(labelName)
    local sceneId = SceneController:call("getCurrentSceneId")
	self:setVisible(sceneId == SCENE_ID_MAIN)
    return true
end

function MergeServer2022RewardIcon:touchEvent( ... )
	--boss位置
    MergeServer2022Ctr:showPopview(2)
end

function MergeServer2022RewardIcon:onSceneChanged(sceneId)
	self.sceneId = sceneId
	self:setVisible(sceneId == SCENE_ID_MAIN)
end

function MergeServer2022RewardIcon:onEnter()
end
function MergeServer2022RewardIcon:onExit()
	
end
return MergeServer2022RewardIcon
