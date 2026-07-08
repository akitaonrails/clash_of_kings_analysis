--boss(伊欧德)来袭界面入口
local superClass = Drequire("game.UIComponent.CommonTouchScaleNode")
local BossAttackIcon = class('BossAttackIcon', superClass)
local BossAttackCtl = require("game.activity.BossAttack.BossAttackCtl").getInstance()
function BossAttackIcon.create( iconSize, contentSize )
	local node = BossAttackIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function BossAttackIcon:initView( iconSize, contentSize )
    iconSize = cc.size(100, 100)
	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	CCLoadSprite:call("loadDynamicResourceByName", "BossAttack_face")
	local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")	
	self:addChild(bgSpr)
	bgSpr:setPosition(pos)

	local iconPic = "BossAttack_icon.png"
    local sf = CCLoadSprite:call("getSF",iconPic)
    if sf == nil then
		iconPic = "ativity_icon_beiyong.png"
	end
	local iconSpr = CCLoadSprite:call("createSprite", iconPic)	
	CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, iconSize.width, true)
	iconSpr:setPosition(pos)
	self:addChild(iconSpr)

	self.label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0, 0))
    if self.label then
        self.label:setColor(cc.c3b(255, 255, 255))
        self.label:setPosition(cc.p(iconSize.width * 0.5, 5))
        self:addChild(self.label)
        local et = ActivityController.getInstance():getActRangeTime(BossAttackCtl.actId)
		et = et - GlobalDataCtr.timeZone*60*60
		
        utils.attachCDForLabel( self.label, et)
    end
	self:setScale(0.8)
    return true
end

function BossAttackIcon:touchEvent( ... )
	--boss位置
    BossAttackCtl:showPopview()
end

function BossAttackIcon:onSceneChanged(sceneId)
	self.sceneId = sceneId
	self:setVisible(sceneId == SCENE_ID_WORLD)
end
function BossAttackIcon:getGuideNodeByKey(key)
   
end


return BossAttackIcon
