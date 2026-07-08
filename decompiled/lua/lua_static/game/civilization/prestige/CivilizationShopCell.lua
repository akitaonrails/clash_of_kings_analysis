local message = "Civilization_ShopBuy_Message"
-------------------------------------------- CivilizationShopCell Start --------------------------------------------
local CivilizationShopCell = class("CivilizationShopCell", function()
    return cc.Layer:create()
end)

function CivilizationShopCell:create(idx)
    local ret = CivilizationShopCell.new()
    Drequire("game.civilization.prestige.CivilizationShopCell_ui"):create(ret)
    return ret
end

function CivilizationShopCell:createEquipmentIcon(eqItemId, iconNode)
    local itemData = { type = 1, itemId = eqItemId, num = 1 }
    LibaoCommonFunc.createDataItemTouchNode({
                itemData = itemData,
                iconNode = iconNode,
                iconSize = 80,
                numLabel = nil,
                beTouch = false,       
                touchParentNode = nil   
                })
end

function CivilizationShopCell:refreshCell(info , idx)
	self.m_buyLeft = 0
	self.m_nowValue = 0
	self.m_itemId = ""
	self.m_id = ""
	self.ui.node_unLockNode:setVisible(false)
	local buttonEnabled = false
	self.ui.m_buyButton:setEnabled(buttonEnabled)
	--unlock level
	local curPrestige = CivilizationController:getCivilizationPrestige()
	if info.m_prestige_level then
		local nowLevel = CivilizationController:getReputaTionLevelByPoint(curPrestige)
		local needPrestigeLevel = tonumber(info.m_prestige_level)
		if nowLevel >= needPrestigeLevel then -- 可购买
			buttonEnabled = true
		else -- 不可购买
			self.ui.node_unLockNode:setVisible(true)
			local data = CivilizationController:getReputationLevelDatabyLevel(needPrestigeLevel)
			if data then
				if data.value then
					self.ui.m_unlockLabel:setString(getLang("5530252",getLang(data.dialog) .. getLang(data.value)))
				else
					self.ui.m_unlockLabel:setString(getLang("5530252",getLang(data.dialog)))
				end
	        end
		end
	else 
		buttonEnabled = true
	end
	--name UI
	if info.m_item_id then
		self.m_itemId = info.m_item_id
		self.ui.m_iconNode:removeAllChildren()
		if info.m_type2 == 2 then --装备
            self:createEquipmentIcon(self.m_itemId, self.ui.m_iconNode)
        else
            CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.m_itemId), self.ui.m_iconNode, CCSize(80, 80))
        end
	    --name
	    local nameStr = getLang(CCCommonUtilsForLua:call("getPropById", tostring(info.m_item_id), "name"))
	    self.ui.m_nameLabel:setString(nameStr)
	    --desc
	    local descStr = getLang(CCCommonUtilsForLua:call("getPropById", tostring(info.m_item_id), "description"))
		if self.ui.m_marqueeParent then
			self.ui.m_marqueeParent:removeAllChildren()
			self.ui.m_desLabel:setVisible(false)
			local marquee = cc.Marquee:createFull(descStr, {x=0, y=0, width=270, height=95}, 18, 10, cc.MARQUEE_STYLE_UP, cc.c3b(143,133,122), cc.VERTICAL_TEXT_ALIGNMENT_TOP, "Helvetica")
			marquee:setPositionY(-95)
			self.ui.m_marqueeParent:addChild(marquee)
		else
			self.ui.m_desLabel:setVisible(true)
			self.ui.m_desLabel:setString(descStr)
		end
	end
	--buy times limit
	self.ui.m_confineLabel:setVisible(false)
	if info.m_buy_times_daily and info.m_todayBuy and tonumber(info.m_buy_times_daily) > 0 then
		self.m_buyLeft = tonumber(info.m_buy_times_daily) - tonumber(info.m_todayBuy)
		self.ui.m_confineLabel:setVisible(true)
		self.ui.m_confineLabel:setString(getLang("5530251" , info.m_todayBuy .. "/" .. info.m_buy_times_daily))
		if self.m_buyLeft == 0 then
			buttonEnabled = false
		end
	end
	--button
	self.ui.m_moneyLabel:setColor(cc.c3b(255, 255, 255))
	if info.m_value1 and tonumber(info.m_value1) > 0 then
		self.m_nowValue = info.m_value1
		self.ui.m_moneyLabel:setString(CC_CMDITOA(info.m_value1))
		if CivilizationController:getCivilizationScore() < tonumber(info.m_value1) then -- 可购买
			buttonEnabled = false
			self.ui.m_moneyLabel:setColor(cc.c3b(255, 0, 0))
		end
	end
	self.ui.m_buyButton:setEnabled(buttonEnabled)
	local goldSpr = CCLoadSprite:call("createSprite", "civilizationScoreIcon.png")
	if goldSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(goldSpr, 40, true)
		self.ui.m_moneyNode:addChild(goldSpr)
	end
	if self.m_nowValue > 0 then
		local moneyCanBuy = math.floor(CivilizationController:getCivilizationScore() / self.m_nowValue)
		if not info.m_buy_times_daily or not info.m_todayBuy or tonumber(info.m_buy_times_daily) <= 0 then
			self.m_buyLeft = moneyCanBuy
		else
			self.m_buyLeft = math.max(math.min(self.m_buyLeft , moneyCanBuy) , 0)
		end
	end
	--hot discount
	self.ui.m_newHotNodeL:setVisible(false)
	if info.m_sale then
		if tonumber(info.m_sale) == 99 then
			self.ui.m_newHotNodeL:setVisible(true)
			self.ui.m_newHotSprRL:setVisible(true)
		elseif tonumber(info.m_sale) > 0 and tonumber(info.m_sale) < 10 then
			self.ui.m_newHotNodeL:setVisible(true)
			self.ui.m_newHotSprRL:setVisible(false)
			self.ui.m_newHotTxtL:setString(((10 - tonumber(info.m_sale)) * 10 ) .. "%")
		end
	end
	if info.m_id then
		self.m_id = info.m_id
	end
end

function CivilizationShopCell:onEnter()
end

function CivilizationShopCell:onExit()
end

function CivilizationShopCell:onBuyButtonClick(  )
	if self.m_itemId and self.m_nowValue > 0 and self.m_buyLeft > 0 then
		local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
		local params = {}
		params.itemId = self.m_itemId
		params.maxNum = self.m_buyLeft
		params.messagePosted = message
		params.singlePoint = self.m_nowValue
		params.moneyIcon = "civilizationScoreIcon.png"
		params.id = self.m_id

	    local view = StoreBuyConfirmDialogForLua:create(params)
    	PopupViewController:addPopupView(view)
    end
end

-------------------------------------------- CivilizationShopCell End --------------------------------------------

return CivilizationShopCell