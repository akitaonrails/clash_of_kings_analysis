local VipStoreUpgradeView = class("VipStoreUpgradeView", function()
	return PopupBaseView:create()
end)

function VipStoreUpgradeView:create(level)
	local view = VipStoreUpgradeView.new()
	Drequire("game.Vip.VipStoreUpgradeView_ui"):create(view, 0)
	if view:initView(level) then
		return view
	end
end

function VipStoreUpgradeView:initView(level)
	self.m_level = tonumber(level) or 1

	local bmLabel = cc.LabelBMFont:create("LV." .. self.m_level, "pve_fnt_boss.fnt")
	self.ui.m_labelNode:addChild(bmLabel)

	self.ui.m_titleLabel:setString(getLang("350015")) -- 350015=商店等级提升
	self.ui.m_contentLabel:setString(getLang("350013")) -- 350013=恭喜您解锁了更多可激活的特权！
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("350014")) -- 350014=查看特权

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.m_myBuffTbl = {}

	local buffTbl = {}
	local buff = CCCommonUtilsForLua:call("getPropByIdGroup", "payuicontrol", "99045", "k" .. self.m_level)
	if buff and buff ~= "" then
		buffTbl = string.split(buff, ";")
	end

	-- 引用自 VipStoreView.lua 中的相关代码
	local tbl = ToolController:getSellItemsByScaleType("13")
	for key, sellItem in pairs(tbl) do
		if sellItem.m_type2 == 0 then
		else
			local level = tonumber(sellItem.m_svip_shop_level)
			if level then
				if sellItem.onsale == 0 and sellItem.m_totalBuy == 0 then
				else
					if level == self.m_level then
						for _, v in pairs(buffTbl) do
							if sellItem.m_id == v then
								self.m_myBuffTbl[#self.m_myBuffTbl + 1] = sellItem
								break
							end
						end
					end
				end
			end
		end
	end

	self.m_descNode = CommonItemDescNode:call("create", "", "", false)
	self:addChild(self.m_descNode)
	self.m_descNode:setVisible(false)

	for i = 1, 6 do
		if i <= #self.m_myBuffTbl then
			local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 5))
			CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 80, true)
			self.ui["m_picNode" .. i]:addChild(iconBg)

			local pic = CCCommonUtilsForLua:call("getIcon", tostring(self.m_myBuffTbl[i].m_item_id))
			local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
			CCCommonUtilsForLua:setSpriteMaxSize(icon, 76, true)
			self.ui["m_picNode" .. i]:addChild(icon)

			local nameStr = getLang(CCCommonUtilsForLua:call("getPropById", self.m_myBuffTbl[i].m_item_id, "name"))
			self.ui["m_name" .. i]:setString(nameStr)
		else
			self.ui["m_bgKuang" .. i]:setVisible(false)
		end
	end

	return true
end

function VipStoreUpgradeView:onTouchBegan(x, y)
	for i = 1, 6 do
		if i <= #self.m_myBuffTbl then
			if isTouchInside(self.ui["m_bgKuang" .. i], x, y) then
				self.m_touchPoint = ccp(x, y)
				local name = getLang(CCCommonUtilsForLua:call("getPropById", self.m_myBuffTbl[i].m_item_id, "name"))
				local desc = getLang(CCCommonUtilsForLua:call("getPropById", self.m_myBuffTbl[i].m_item_id, "description"))
				desc = desc .. "\n" .. getLang("9400874") .. ":" .. self.m_myBuffTbl[i].m_exp
				self.m_descNode:call("setItemNameAndContent", name, desc)
				local winsize = cc.Director:getInstance():getIFWinSize()
				local contentSize = self.m_descNode:getContentSize()
				local posX = x
				local posY = y + contentSize.height * 0.5 + 10
				if posX < contentSize.width * 0.5 + 10 then
					posX = contentSize.width * 0.5 + 10
				elseif posX > winsize.width - (contentSize.width * 0.5 + 10) then
					posX = winsize.width - (contentSize.width * 0.5 + 10)
				end
				if posY > winsize.height - (contentSize.height * 0.5 + 10) then
					posY = winsize.height - (contentSize.height * 0.5 + 10)
				end
				self.m_descNode:setPosition(posX, posY)
				self.m_descNode:setVisible(true)
				return true
			end
		end
	end
	return false
end

function VipStoreUpgradeView:onTouchMoved(x, y)
	if ccpSquareDistance(ccp(x, y), self.m_touchPoint) > 100 then
		self.m_descNode:setVisible(false)
	end
end

function VipStoreUpgradeView:onTouchEnded(x, y)
	self.m_descNode:setVisible(false)
end

function VipStoreUpgradeView:onConfirmBtnClick()
	CCSafeNotificationCenter:postNotification("svip_store_upgrade_finish")
	PopupViewController:call("removePopupView", self)
end

return VipStoreUpgradeView