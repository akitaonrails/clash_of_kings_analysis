local BuyMoreGetMoreRewardCell = class("BuyMoreGetMoreRewardCell", function()
	return CCTableViewCell:new()
end)

function BuyMoreGetMoreRewardCell:create()
	local view = BuyMoreGetMoreRewardCell.new()
	Drequire("game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreRewardCell_ui"):create(view, 0)
	CCLoadSprite:call("loadDynamicResourceByName", "ThemeSky_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Anniversary10Years_face")
	view.orgPosy = view.ui.m_rwdNode:getPositionY()
	view.orgScale = view:getScale()
	return view
end

function BuyMoreGetMoreRewardCell:refreshCell(info, idx)
	self.m_info = info
	self.ui.m_btnCell:setSwallowsTouches(false)
	self.ctrl = require("game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreController").getInstance()
	self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_iconNumLabel:setString("")
	if info.quiz then 
		local itemData = {}
		itemData.type = 0
		itemData.itemId = info.itemId
		itemData.desScale = 1
		itemData.num = 1
		LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconSpNode, 76, nil, nil, nil, true)
		self.ui.m_numSpr:setVisible(false)

		if info.num then
			self.ui.m_numSpr:setVisible(true)
			self.ui.m_iconNumLabel:setString(info.num)
	    end
	else
		self:setScale(info.scale or self.orgScale)
		self.ui.m_rwdNode:setPositionY(info.posy or self.orgPosy)
		LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconSpNode, 76, nil, self.ui.m_iconNumLabel, nil, true)
		if atoi(info.value.num) < 0 then
			self.ui.m_numSpr:setVisible(false)
			self.ui.m_iconNumLabel:setVisible(false)
		end
	end
	if info.double and info.double == 1 then
		self.ui.m_iconDoubleLabel:setVisible(true)
		self.ui.m_iconDoubleLabel:setString("x2")
	else
		self.ui.m_iconDoubleLabel:setVisible(false)
	end
	if info.doubleEx and info.doubleEx == 1 then
		self.ui.m_doubleIcon:setVisible(true)
		self.ui.m_doubleIcon:setScale(1.2)
		self.ui.m_doubleIcon:setSpriteFrame(CCLoadSprite:call("getSF", "mul2Tips.png"))
	else
		if self.ui.m_doubleIcon then
			self.ui.m_doubleIcon:setVisible(false)
			self.ui.m_doubleIcon:setScale(1.0)
		end
	end

	--加特效
	if info.showParticle then
		self:createParticle()
	end
	if info.extraTxt then
		local touchLayer = self.ui.m_iconSpNode:getChildByName('touchLayer')
		if touchLayer then
			touchLayer.extraTxt = info.extraTxt
		end
	end
end

function BuyMoreGetMoreRewardCell:showCurNum(num)
	local needNum = self.ui.m_iconNumLabel:getString()
	self.ui.m_iconNumLabel:setString(num .. "/" .. needNum)
end

function BuyMoreGetMoreRewardCell:createParticle()
	local params = {}	
	params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
	params.tblPositions = {cc.p(38,38),cc.p(38,38),cc.p(38,38)}
	params.isCreateNewParNode = true
	params.scale = 1.5
	local particleNode = self.ui.m_iconSpNode:getChildByTag(GOODS_BG_TAG)
	if particleNode then
		particleNode:addChild(createParticlesNode(params))
	end
end

function BuyMoreGetMoreRewardCell:onClickCell()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if self.m_info.value.id == self.ctrl.m_activityData.para1 then
		local view = Drequire("game.anniversary11.BuyMoreGetMore.BuyMoreGetMoreAvatarView"):create(self.m_info, self.ctrl.m_activityData.para2)
    	PopupViewController:addPopupView(view)
	end
end

return BuyMoreGetMoreRewardCell