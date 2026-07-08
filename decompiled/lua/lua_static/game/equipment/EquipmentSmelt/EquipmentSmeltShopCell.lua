--[[
    EquipmentSmeltShopCell
    装备熔炼-商城Cell
]]

local cellSuper = Drequire("game.tournament.RacingExchangeStoreCell")
local EquipmentSmeltShopCell = class("EquipmentSmeltShopCell",cellSuper)


function EquipmentSmeltShopCell:create(mgrIns)
    EquipmentSmeltShopCell.s_mgrIns = mgrIns
    local ret = EquipmentSmeltShopCell.new("game.tournament.RacingExchangeStoreCell_ui", "RacingExchangeStore_BuyConfirm")
    ret:makeHeightAdd(50)
    return ret
end

function EquipmentSmeltShopCell:makeHeightAdd(th)
    local ori_s = self.ui.m_nameLabel2:getDimensions()
    self.ui.m_nameLabel2:setDimensions(ori_s.width,ori_s.height + th)
    self.ui.m_nameLabel2:setPositionY( self.ui.m_nameLabel2:getPositionY() - th /2 )
end

function EquipmentSmeltShopCell:refreshCell(info, idx) 
    self.m_info = info
    local shopData = info
    local createDataItemType = 0

    local itemId = shopData:getBuyItemId()
    if info.m_info.itemType == 2 then
        createDataItemType = 1
    elseif info.m_info.itemType == 3 then
        createDataItemType = 2
    end
    -- 显示图标（带tip）
    local itemData = {
        type = createDataItemType,
        itemId = itemId,
        num = 1
    }

    LibaoCommonFunc.createDataItemTouchNode({
                itemData = itemData,
                iconNode = self.ui.m_iconNode,
                iconSize = 70,
                numLabel = nil,
                -- beTouch = false,   --默认可以触摸
                -- -- touchParentNode = self.m_info.parent,
                beTouch = true,   --默认可以触摸
                touchParentNode = self:getParent(),
                })

    --装备
    if createDataItemType == 1 then
        local name = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "name")
        local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "description")
        self.ui.m_nameLabel:setString(getLang(name))
        self.ui.m_desLabel:setString(getLang(desc))
    elseif createDataItemType == 2 then
        local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemId), "name"))
        local desc = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemId), "desc"))

        self.ui.m_nameLabel:setString(name)
        self.ui.m_desLabel:setString(desc)
    else
        local toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
        if toolInfo then
            local name = toolInfo:call("getName")
            local desc = toolInfo:getProperty("des")
            self.ui.m_nameLabel:setString(name)
            self.ui.m_desLabel:setString(getLang(desc))
        end
    end

    -- 显示购买按钮的状态
    local canBuyNum = shopData:getAllCanBuyNum()
    local hasBuyNum = shopData:getHasBuyNum()
    local conditionOk = self:checkBuyCondition()
    if canBuyNum > 0 and hasBuyNum >= canBuyNum then
        self.ui.m_buyButton:setEnabled(false)
    else
        self.ui.m_buyButton:setEnabled(conditionOk)
    end

    -- 显示购买数量信息
    if canBuyNum > 0 then
        self.ui.m_numNode:setVisible(true)
        self.ui.m_lLabel:setString(hasBuyNum)
        self.ui.m_rLabel:setString(canBuyNum)
        self.ui.m_lineLabel:setString('/')
    else
        self.ui.m_numNode:setVisible(false)
    end

    if shopData:checkBeHot() then
        self.ui.m_hotSprite:setVisible(true)
    else
        self.ui.m_hotSprite:setVisible(false)
    end

    shopData.m_info.currType = 3
    -- 显示消耗道具图标
    local comumeItemID = shopData:getCurrencyId()
    if tonumber(comumeItemID) > 0 then
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(comumeItemID))
        local icon = CCLoadSprite:call("createSprite", pic)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
        self.ui.m_itemNode1:addChild(icon)

        self.ui.m_itemNumLabel:setString('X' .. shopData:getItemSellPrice())
    end
    --子类展示其他信息
    self:showOther()
end

function EquipmentSmeltShopCell:showOther()
	cellSuper.showOther(self)

	local shopData = self.m_info
	local itemId = shopData.m_info.itemId
	local mgrIns = self:getShopCtrl()
	local ld_data = mgrIns:getLocalData()

	self.ui.m_hotnode2:setVisible(true)
	local perNum = ld_data and ld_data[itemId] and ld_data[itemId].percent ~= '0' and (ld_data[itemId].percent .. "%") or getLang("101224")
	self.ui.m_hotTxt:setString(perNum)

	utils.resetItemIcon(self.m_currencyIcon,self:getShopCtrl():getCurrenceIcon())
	
	local shopData = self.m_info

	local max = tonumber(shopData.m_info.buyTimes or '1')
	local cur = math.min(tonumber(shopData.m_info.alreadyBuyTimes),max)
	local lt = max - cur

	self.ui.m_numNode:setVisible(true)
    self.ui.m_lLabel:setString(tostring(cur))
    self.ui.m_rLabel:setString(tostring(max))
    self.ui.m_lineLabel:setString('/')

    self.ui.m_buyButton:setEnabled(lt > 0)

    self.ui.m_nameLabel:setVisible(false)
    self.ui.m_nameLabel2:setString(self.ui.m_nameLabel:getString())
end

function EquipmentSmeltShopCell:getCurrencyIcon(  )
	local icon = self:getShopCtrl():getCurrenceIcon()
	return icon
end

function EquipmentSmeltShopCell:checkBuyCondition()
    local price = tonumber(self.m_info:getItemSellPrice())
    local count = self:getNowHave()
    return count >= price
end

function EquipmentSmeltShopCell:getShopCtrl(  )
	local tIns = self.m_curIns
	if not tIns then
		tIns = self.s_mgrIns
		self.m_curIns = tIns
	end
	return tIns
end

function EquipmentSmeltShopCell:getNowHave(  )
	local mIns = self:getShopCtrl()
    return mIns:getCurrenceCount()
end

function EquipmentSmeltShopCell:onBuyButtonClick()
    local shopData = self.m_info

    local price = tonumber(shopData:getItemSellPrice())
    local count = self.getNowHave and self:getNowHave() or 0
    local maxBuyMoney = math.max(1, math.floor(count / price))
    local realCanBuy = math.max(0, math.floor(count / price))

    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
    local params = {}
    params.itemId = shopData:getBuyItemId()
    local maxNum = shopData:getBuyCount()
    if maxNum == -1 then
        params.maxNum = maxBuyMoney
    else
        params.maxNum = math.min(maxNum, maxBuyMoney)
    end
    params.messagePosted = self.messagePosted
    params.singlePoint = price
    params.moneyIcon = self.getCurrencyIcon and self:getCurrencyIcon() or 'blankFrame.png'
    params.id = shopData:getShopTargetId()
    params.hasNum = count

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
    view.ui.m_useBtn:setEnabled(realCanBuy > 0)
end

return EquipmentSmeltShopCell