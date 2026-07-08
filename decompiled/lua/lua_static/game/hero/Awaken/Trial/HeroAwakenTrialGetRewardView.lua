-- 英雄觉醒试炼领取所有奖励界面

local HeroAwakenTrialGetRewardView = class("HeroAwakenTrialGetRewardView",
	function()
		return CCLayer:create()
	end
)

function HeroAwakenTrialGetRewardView:create(param)
	local view = HeroAwakenTrialGetRewardView.new()
	Drequire("game.hero.Awaken.Trial.HeroAwakenTrialGetRewardView_ui"):create(view, 0)
	if view:initView(param) then
		return view
	end
end

function HeroAwakenTrialGetRewardView:initView(param)
	self.hatCtrl = require("game.hero.Awaken.Trial.HeroAwakenTrialController").getInstance()
	self.ui.m_lblDes1:setString(getLang("683583", param.progress, param.maxProgress))
	local monsterType = atoi(param.monsterType) + 1
	monsterType = monsterType > #self.hatCtrl.trailArmyTypeConfig and #self.hatCtrl.trailArmyTypeConfig or monsterType
	local armyData = self.hatCtrl.trailArmyTypeConfig[monsterType]
	local data1 = {
		type = 2,
		icon = armyData.icon,
		index = armyData.index,
		canTouch = false,
	}
	local cellHard = Drequire("game.hero.Awaken.Trial.HeroAwakenTrialLevelNode"):create()
	cellHard:setPosition(ccp(-250, -45))
	cellHard:refreshCell(data1)
	self.ui.m_nodeInfo:addChild(cellHard)

	local data2 = {
		type = 1,
		difficulty = atoi(param.difficulty) + 1,
		canTouch = false
	}
	local cellLevel = Drequire("game.hero.Awaken.Trial.HeroAwakenTrialLevelNode"):create()
	cellLevel:setPosition(ccp(-150, -45))
	cellLevel:refreshCell(data2)
	self.ui.m_nodeInfo:addChild(cellLevel)
	self:setRewardIcon(param.rewardTbl)

	return true
end

function HeroAwakenTrialGetRewardView:setRewardIcon(rewardTbl)
    self.ui.m_listNode:removeAllChildren()

	local rewardData = {}
	local function doRefresh()
		local function createGoodsIcon(itemId,num,type)        
			local node = cc.Node:create()
			local spr_bg = CCLoadSprite:createSprite("BG_zhuangbeikuang_bai.png")
			node:addChild(spr_bg)
			local goodsNode = cc.Node:create()
			node:addChild(goodsNode)
			local itemData = {}
			if tonumber(type) == RewardTypeConfig.R_EQUIP then
				itemData.type = 1 --装备
			elseif tonumber(type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
				itemData.type = 2 --龙技能
			else
				itemData.type = 0 --道具
			end
			itemData.itemId = itemId
			itemData.desScale = 1
			itemData.num = num
			LibaoCommonFunc.createItemInfoShow(itemData, goodsNode, 92, nil, nil, num, true)
				
			local label_spr = CCLoadSprite:createSprite("frame_03.png")
			label_spr:setFlipX(true)   
			label_spr:setAnchorPoint(ccp(1,0))
			label_spr:setPosition(ccp(45,-45))
			CCCommonUtilsForLua:setSpriteMaxSize(label_spr, 110, false)
			node:addChild(label_spr)
	
			local label1 = CCLabelIF:call("create","")
			label1:call("setString",tostring(num))
			label1:call("setFontSize",20)
			label1:setAnchorPoint(ccp(1,0))
			label1:setPosition(ccp(43,-45))
			node:addChild(label1)
			return node
		end
	
		local scrollView = cc.ScrollView:create()
		local viewSize = self.ui.m_listNode:getContentSize()
		viewSize = CCSize(viewSize.width, viewSize.height)
		scrollView:setViewSize(viewSize)
		scrollView:setPosition(CCPoint(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
		scrollView:setClippingToBounds(true)
		scrollView:setBounceable(true)
		self.ui.m_listNode:addChild(scrollView)
	
		local showData = {}
		showData = self.hatCtrl:mergeRewardTbl(rewardData)
		local dis_x = 45
		local dis_y = 35
		for k,v in pairs(showData or {}) do
			local itemId = v.value.id
			local num = v.value.num
			local type = v.type
			local node = createGoodsIcon(itemId,num,type)        
			scrollView:addChild(node)
			node:setPositionX(dis_x)
			node:setScale(0.8)
			node:setPositionY(dis_y)
			dis_x = dis_x + 90   
		end
	
		scrollView:setContentSize(cc.size(dis_x, viewSize.height))
		scrollView:setContentOffset(cc.p(0, 0))
	end

	local getRwTbl = function ()
		for i = 1, #rewardTbl do
        	XEvtTimer:getRewardById(rewardTbl[i], function(rwdData)
	            rewardData[i] = rwdData
        	end)
        end

        doRefresh()
	end
	
	XEvtTimer:getMultiReward(rewardTbl, function()
		getRwTbl()
	end)

	local function callback()
		if #rewardData == 0 then
			getRwTbl()
		end
    end
    performWithDelay(self, callback, 1)
end

function HeroAwakenTrialGetRewardView:onEnter( )
	
end

function HeroAwakenTrialGetRewardView:onExit( )
	
end

function HeroAwakenTrialGetRewardView:onCloseButtonClick()
	PopupViewController:call("forceClearAll", true)
end

function HeroAwakenTrialGetRewardView:onClickGetReward()
	self.hatCtrl:reqAllReward()
	postNotification("MsgHeroAwakenTrialGetReward")
end

return HeroAwakenTrialGetRewardView