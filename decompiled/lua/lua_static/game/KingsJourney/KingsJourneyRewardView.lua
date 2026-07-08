 --主题导航 敦煌


local Utils = Drequire('game.formationTrain.utils.Utils')
local TFCtl = require("game.KingsJourney.KingsJourneyCtl").getInstance()

local ccud = cc.UserDefault:getInstance()

local RewardCell =   class("RewardCell",cc.Layer)

local KingsJourneyRewardView = class("KingsJourneyRewardView", function( )
   return PopupBaseView:create()
end)

local function adaptLabel(label1, label2)
    local px, py = label1:getPosition()
    local lblSize = label1:getContentSize()
    label2:setPosition(cc.p(px+lblSize.width, py))
end

function KingsJourneyRewardView:create(params)

	local view = KingsJourneyRewardView.new()
	Drequire("game.KingsJourney.KingsJourneyRewardView_ui"):create(view, 0)

	if view:initNode(params) then return view end
end
 
function  KingsJourneyRewardView:ctor()

end

function KingsJourneyRewardView:initChoseSpine()

	local atlasName = "sk_KingsJourney_RewardTittle.atlas"
	local jsonName = "KingsJourney_RewardTittle.json"
     local tittleSpine  =  utils.createSpineAnimation(atlasName, jsonName)

   if tittleSpine  then
		self.ui.m_pNodeTittle:addChild(tittleSpine)
		tittleSpine:setAnimation(0, "animation", true)
	end
    
end 

function KingsJourneyRewardView:initNode(params) 
    
	self.config = params
	self:registerTouch()

	self:initChoseSpine()
  
	self.ui.m_pLabelTTF7:setString(getLang("52665576"))
	self.ui.m_pLabelTTF8:setString(getLang("52665577",params.sum or 0))
	
	self:updateRewardView(params.rewardArr)
	return true
	
end

function KingsJourneyRewardView:updateRewardView( arr )
  
  local indxe = 0
  for _ ,v in pairs(arr) do 
    local node = self:createItemNode(v)
    node:setPosition(ccp(indxe * 90,0))
    indxe = indxe + 1
    self.ui.m_pNodeRewardList:addChild(node)
  end 

  local width =   90 * (indxe -1)  
  self.ui.m_pNodeRewardList:setPositionX(-width/2)
end 
function KingsJourneyRewardView:registerTouch(  )
 local function touchHandle(eventType, x, y)
	 if eventType == "began" then
	   return self:onTouchBegan(x, y)
	elseif eventType == "moved" then
	 else
	   self:onTouchEnded(x, y)
	 end
  end
  self.ui.m_pLayerTouch:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
  self.ui.m_pLayerTouch:registerScriptTouchHandler(touchHandle)
  self.ui.m_pLayerTouch:setTouchEnabled(true)
  self.ui.m_pLayerTouch:setSwallowsTouches(true)
end

function KingsJourneyRewardView:onTouchBegan( x,y )

	if  not  isTouchInside(self.ui.m_pLayerBg,x,y) then 

		return true
	end 

	return true 
end

function KingsJourneyRewardView:onTouchEnded( x,y )

	if  not  isTouchInside(self.ui.m_pLayerBg,x,y) then 
		PopupViewController:call("removePopupView", self)
	 	gNotifierCenter:trigger("play_kingjourney_Light",tbl)
	end 
end

function KingsJourneyRewardView:onGetReward( )
	PopupViewController:call("removePopupView", self)
	gNotifierCenter:trigger("play_kingjourney_Light",tbl)
end


function KingsJourneyRewardView:onEnter( )

end


function KingsJourneyRewardView:onExit()
     
	
end


function KingsJourneyRewardView:onCleanup()

 
end

function KingsJourneyRewardView:createItemNode(reward)

  --  reward.value.count = reward.value.rewardAdd
    local baseNode = cc.Node:create()
  	local iconCellWidth = 90
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)

    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setCascadeOpacityEnabled(true)
    baseNode:addChild(iconNode)

    local numBg = CCLoadSprite:createSprite("W_tongyongjianbian01.png")
    numBg:setFlipX(true)
    numBg:setScaleX(1.2)
    numBg:setColor(cc.c3b(0, 0, 0))
    numBg:setPositionY(18-iconCellWidth*0.5)
    numBg:setPositionX(0)
    baseNode:addChild(numBg)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 14, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(iconCellWidth*0.5 - 9, 18 - iconCellWidth*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    --numLabel:setString(reward.value.rewardAdd)
    baseNode:addChild(numLabel)
    
    local itemData = {}
    itemData.type = 0
    itemData.itemId = reward.value.itemId
    itemData.num = reward.value.rewardAdd

    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 76, nil, numLabel, nil, true)

    return baseNode
end
return KingsJourneyRewardView