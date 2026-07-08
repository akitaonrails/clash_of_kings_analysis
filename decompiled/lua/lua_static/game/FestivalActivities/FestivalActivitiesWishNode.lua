local FestivalActivitiesWishNode = class("FestivalActivitiesWishNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesWishNode_ui"

function FestivalActivitiesWishNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:updateUI()
end

function FestivalActivitiesWishNode:create(actId, ccb_ui)
	local node = FestivalActivitiesWishNode.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesWishNode:initNode()
	self.shopCtrl:getSellItem()
	return true
end

function FestivalActivitiesWishNode:initBase()
	self.ctrl = require("game.FestivalActivities.Favorability.FavorabilityController").getInstance()
    self.shopCtrl = Drequire("game.shop.ShopMallController").new(104)
	self.shareCtl = require("game.FestivalActivities.FestivalActivitiesWishController").getInstance()
	self.shareId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self.bgPicScale = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	self.randomDialogs = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc"), "|")
	self:changeBg()
	self.ui.m_shareSubTitle:setString(getLang("660035", 0))
	self.m_num = 0
end

function FestivalActivitiesWishNode:changeBg()
	
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()
		local bg = nil
		local isDefault = false
        if CCLoadSprite:call("getSF", self.bgPic .. ".png") then 
			bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
        elseif CCLoadSprite:call("getSF", self.bgPic) then
        	bg = CCLoadSprite:createSprite(self.bgPic)
        else
        	bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
			bg:setScale(0.85)
			isDefault = true
		end	
		
		if bg and isDefault == false then
			if self.bgPicScale and self.bgPicScale ~= "" then
				bg:setScale(tonumber(self.bgPicScale))
			end
		end	
		self.ui.m_bgNode:addChild(bg)
	end
end

function FestivalActivitiesWishNode:onEnter()
    registerScriptObserver(self, self.updateUI, self.shopCtrl.m_getShopItemnotifyKey)
	registerScriptObserver(self, self.updateUI, self.shopCtrl.m_buyShopItemNotifyKey)
	registerScriptObserver(self, self.buyItem, "MSG_MSG_FestivalActivitiesWish_BUY")
end

function FestivalActivitiesWishNode:onExit()
	unregisterScriptObserver(self, self.shopCtrl.m_getShopItemnotifyKey)
	unregisterScriptObserver(self, self.shopCtrl.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, "MSG_MSG_FestivalActivitiesWish_BUY")
end

function FestivalActivitiesWishNode:updateUI()
	self.m_data = self.shopCtrl:getShopItemInfo()
	
	self.priceId = "" --货币ID
	self.m_num = 0
	if self.m_data and #self.m_data > 0 then
		local offset = self.ui.m_listTableView:getContentOffset()
		self.ui:setTableViewDataSource("m_listTableView", self.m_data)
		self.ui.m_listTableView:setContentOffset(ccp(offset.x, 0))
		local dataOne = self.m_data[1]
		self.priceId= dataOne.m_info.currId
	else
		self.ui:setTableViewDataSource("m_listTableView", {})
	end
	
	if self.priceId and self.priceId ~= "" then
		local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.priceId))
		if toolInfo then
			self.m_num = toolInfo:call("getCNT")
		end

		local goodsNode = cc.Node:create()
		self.ui.m_nodePrice:removeAllChildren()
		self.ui.m_nodePrice:addChild(goodsNode)
		self.ui.m_nodePrice:setPositionX(self.ui.m_shareSubTitle:getPositionX() - self.ui.m_shareSubTitle:getContentSize().width/2 - 25)
		local itemData = {}
		itemData.type = 0 --道具
		itemData.itemId = self.priceId
		itemData.desScale = 1
		itemData.num = 1
		LibaoCommonFunc.createItemInfoShow(itemData, goodsNode, 35, nil, nil, num, true)
		goodsNode:removeChildByTag(GOODS_BG_TAG)
	end
	self.ui.m_shareSubTitle:setString(getLang("660035", self.m_num))
	self.ui.m_nodePrice:setPositionX(self.ui.m_shareSubTitle:getPositionX() - self.ui.m_shareSubTitle:getContentSize().width/2 - 25)
		
end

function FestivalActivitiesWishNode:buyItem(ref)
	local targetId = ref:getCString()
	self.shopCtrl:buyShopItem(targetId, tonumber(1))
end

function FestivalActivitiesWishNode:setReward(rewardId, double)
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		if double then
			for i=1,#rewardData do
				rewardData[i].double = 1
			end
		end
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

return FestivalActivitiesWishNode
