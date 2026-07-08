--boss(伊欧德)来袭界面入口
local superClass = Drequire("game.UIComponent.CommonTouchScaleNode")
local ReturnActIcon = class('ReturnActIcon', superClass)
local ReturnActCtl = require("game.activity.ReturnAct.ReturnActCtl").getInstance()
function ReturnActIcon.create( iconSize, contentSize )
	local node = ReturnActIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function ReturnActIcon:initView( iconSize, contentSize )
	registerNodeEventHandler(self)
    iconSize = cc.size(100, 100)
	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
	local pos = cc.p(iconSize.width * 0.5, iconSize.height * 0.5)
	CCLoadSprite:call("loadDynamicResourceByName", "ReturnAct_face")
	local bgSpr = CCLoadSprite:call("createSprite", "new_iconBg.png")	
	self:addChild(bgSpr)
	bgSpr:setPosition(pos)

	local iconPic = "icon_king_return.png"
    local sf = CCLoadSprite:call("getSF",iconPic)
    if sf == nil then
		iconPic = "ativity_icon_beiyong.png"
	end
	local iconSpr = CCLoadSprite:call("createSprite", iconPic)	
	CCCommonUtilsForLua:setSpriteMaxSize(iconSpr, iconSize.width, true)
	iconSpr:setPosition(pos)
	self:addChild(iconSpr)
    --活动倒计时
	local label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0, 0))
    label:setColor(cc.c3b(255, 255, 255))
	label:setPosition(cc.p(iconSize.width * 0.5, 5))
	self:addChild(label)
	local et = ActivityController.getInstance():getActRangeTime(ReturnActCtl.actId)
	if et and et  > 0 then
		et = et - GlobalDataCtr.timeZone*60*60
		utils.attachCDForLabel( label, et,{{func = function ()
			ReturnActCtl:tryDestroyIcon()
		end}})
	end
   
    self:setScale(0.8)
	local sceneId = SceneController:call("getCurrentSceneId")
	self:setVisible(sceneId == SCENE_ID_MAIN)
    return true
end

function ReturnActIcon:touchEvent( ... )
	--boss位置
    ReturnActCtl:showPopview()
end

function ReturnActIcon:onSceneChanged(sceneId)
	self.sceneId = sceneId
	self:setVisible(sceneId == SCENE_ID_MAIN)
end
function ReturnActIcon:playFlyAnimation(  )
    local pic = CCLoadSprite:call("createSprite","icon_king_return.png")
	self:addChild(pic)
	pic:setPosition(ccp(300,200))
	
	local moveto = cc.MoveTo:create(0.5, cc.p(40,40))
	local scaleTo = cc.ScaleTo:create(0.5,0.1)
	local callFunc = cc.CallFunc:create(function ( ... )
			-- body
			 pic:removeFromParent()
	end)
	local sequence = cc.Sequence:create(moveto,callFunc)
	pic:runAction(cc.Spawn:create(scaleTo,sequence))
     
end
function ReturnActIcon:onEnter()
	ReturnActCtl:getEvent('ReturnActIcon_palyAni'):add(self.playFlyAnimation,self)
	
end
function ReturnActIcon:onExit()
	ReturnActCtl:getEvent('ReturnActIcon_palyAni'):remove(self.playFlyAnimation,self)
end
return ReturnActIcon
