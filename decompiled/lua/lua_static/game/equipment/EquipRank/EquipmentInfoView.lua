local EquipmentInfoView = class("EquipmentInfoView",
	function() 
		return PopupBaseView:create()
	end
)

local EquipmentRankCtl = require("game.equipment.EquipRank.EquipmentRankController").getInstance()

function EquipmentInfoView:create()
	local view = EquipmentInfoView.new()
	Drequire("game.equipment.EquipRank.EquipmentInfoView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function EquipmentInfoView:initView()
	if FunOpenController:isUnlock("fun_forgingGod", true) == false then
		return false
	end
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getContentSize().height - Cocos_iPhoneXBottomSpace))
		self.ui.m_listNode:setPositionY(self.ui.m_listNode:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.ui.m_equipInfoNode:setPositionY(self.ui.m_equipInfoNode:getPositionY() + Cocos_iPhoneXBottomSpace)
	end
	self:onClickMyEquipBtn()
	return true
end

function EquipmentInfoView:onEnter()
	self:setTitleName(getLang("221118"))--221118=锻造之神
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_EQUIPMENT_RANK_DATA")
	-- 玩家装备或写下装备时更新装备详情数据
	local function callback2() EquipmentRankCtl:requestEquipmentRankData() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "equip.puton.msg")
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "equip.takeoff.msg")
end

function EquipmentInfoView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_EQUIPMENT_RANK_DATA")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "equip.puton.msg")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "equip.takeoff.msg")
end

function EquipmentInfoView:onClickMyEquipBtn()
	self.ui.m_myEquipBtn:setEnabled(false)
	self.ui.m_globalRankBtn:setEnabled(true)
	self.ui.m_localRankBtn:setEnabled(true)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:removeAllChildren()
	self.ui.m_equipInfoNode:setVisible(true)

	local scrollViewSize = self.ui.m_listNode:getContentSize()
	local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(scrollViewSize)
	scrollView:setDirection(kCCScrollViewDirectionVertical)
	self.ui.m_listNode:addChild(scrollView)

	local node = Drequire("game.equipment.EquipRank.EquipmentInfoNode"):create()
	local scrollContentHeight = node:getContentSize().height
	scrollView:addChild(node)

	scrollView:setContentSize(cc.size(scrollViewSize.width, scrollContentHeight))
	scrollView:setContentOffset(cc.p(0, scrollViewSize.height - scrollContentHeight))
	if scrollViewSize.height >= scrollContentHeight then
		scrollView:setTouchEnabled(false)
	else
		scrollView:setTouchEnabled(true)
	end

	self:updateUI()
	-- 点击标签时请求数据
	EquipmentRankCtl:requestEquipmentRankData()
end

function EquipmentInfoView:onClickGlobalRankBtn()
	local isFunOpen = CCCommonUtilsForLua:isFunOpenByKey("equipment_rank_show")
	local gmFlag = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gmFlag")
	if not isFunOpen and gmFlag ~= 1 and gmFlag ~= 10 then
		LuaController:flyHint("", "", getLang("146313")) -- 146313=功能暂未开放，敬请期待！
		return
	end

	self.ui.m_myEquipBtn:setEnabled(true)
	self.ui.m_globalRankBtn:setEnabled(false)
	self.ui.m_localRankBtn:setEnabled(true)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:removeAllChildren()
	self.ui.m_equipInfoNode:setVisible(false)

	local winSize = self.ui.m_rankNode:getContentSize()
	local node = Drequire("game.equipment.EquipRank.EquipPowerRankView"):create(2, winSize)
	node:setPosition(cc.p(0, winSize.height - node:getContentSize().height))
	self.ui.m_rankNode:addChild(node)
end

function EquipmentInfoView:onClickLocalRankBtn()
	self.ui.m_myEquipBtn:setEnabled(true)
	self.ui.m_globalRankBtn:setEnabled(true)
	self.ui.m_localRankBtn:setEnabled(false)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:removeAllChildren()
	self.ui.m_equipInfoNode:setVisible(false)

	local winSize = self.ui.m_rankNode:getContentSize()
	local node = Drequire("game.equipment.EquipRank.EquipPowerRankView"):create(1, winSize)
	node:setPosition(cc.p(0, winSize.height - node:getContentSize().height))
	self.ui.m_rankNode:addChild(node)
end

function EquipmentInfoView:updateUI()
	self.ui.m_curCombatPower:setString(getLang("221114", CC_CMDITOA(EquipmentRankCtl.m_equipPower)))
	local data = EquipmentRankCtl:getEquipmentRankData()
	self.ui.m_rewardNode:removeAllChildren()
	if data and #data > 0 then
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data, 600)
		if view then
			self.ui.m_rewardNode:addChild(view)
		end
	end
end

function EquipmentInfoView:onClickUpgradeEquip()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("get_equipment")
	PopupViewController:call("addPopupView", view)
end

return EquipmentInfoView