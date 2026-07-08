-- @Author: tangwen
-- @Desc:   皮肤活动装扮商店
-- @Note:   None

local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019Shop")
local integrateSkinShop = class("integrateSkinShop",superClass)

local superClassImpl = superClass.BlackFriday2019ShopImpl
local ShopImpl = class("BlackFriday2019ShopImpl",superClassImpl)

local CellClassSuper = superClass.CellClass
local CellClass = class("integrateSkinShopCell",CellClassSuper)
local create_func = CellClass.create
local showOther_func = CellClass.showOther

function CellClass:makeHeightAdd( th )
    local ori_s = self.ui.m_nameLabel2:getContentSize()
    self.ui.m_nameLabel2:setContentSize(ori_s.width,ori_s.height + th)
    self.ui.m_nameLabel2:setPositionY( self.ui.m_nameLabel2:getPositionY(  ) - th /2 )
end

function CellClass:showOther(mgrIns)
    CellClassSuper.showOther(self)

	local shopData = self.m_info

	local max = tonumber(shopData.m_info.allBuyTimes or '1')
	local cur = math.min(tonumber(shopData.m_info.alreadyBuyTimes),max)

	self.ui.m_numNode:setVisible(true)
	self.ui.m_lLabel:setString("")
    self.ui.m_rLabel:setString(getLang("9800232",cur,max))
	self.ui.m_lineLabel:setString("")
	
	self.ui.m_desLabel:setVisible(true)
	self.ui.m_desLabel:setString("x" .. shopData.m_info.itemNum)
end

function CellClass:refreshCell(info , idx) 
    -- dump(info,"KingReturnLoginActivityFestStoreCell:refreshCell+++",10)   
    self.m_info = info
    local shopData = info
    local createDataItemType = 0

    local itemId = shopData:getBuyItemId()
    -- createDataItemType = shopData:getItemType()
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

    -- local name = CCCommonUtilsForLua:call("getNameById", tostring(itemId))
    -- self.ui.m_nameLabel:setString(tostring(name))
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
        self.ui.m_lLabel:setString(getLang("9800232",hasBuyNum,canBuyNum))
        -- self.ui.m_lLabel:setString(hasBuyNum)
        -- self.ui.m_rLabel:setString(canBuyNum)
        -- self.ui.m_lineLabel:setString('/')
    else
        self.ui.m_numNode:setVisible(false)
    end

    if shopData:checkBeHot() then
        self.ui.m_hotSprite:setVisible(true)
    else
        self.ui.m_hotSprite:setVisible(false)
    end

    -- 显示消耗道具图标
    local comumeItemID = shopData:getCurrencyId()
    if tonumber(comumeItemID) > 0 then
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(comumeItemID))
        local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
        self.ui.m_itemNode1:addChild(icon)

        self.ui.m_itemNumLabel:setString('X' .. shopData:getItemSellPrice())
    end
    --子类展示其他信息
    self:showOther()
end

function CellClass:create(mgrIns)
	CellClass.s_mgrIns = mgrIns
	local ret = CellClass.new("game.WelfareIntegrate.integrateSkinAct.integrateSkinActViewCell_ui", "RacingExchangeStore_BuyConfirm")
	ret.ui.m_iconNode:setScale(1.33)
	return ret
end

function CellClass:onBuyButtonClick()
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
    local max = tonumber(shopData.m_info.allBuyTimes - shopData.m_info.alreadyBuyTimes or '1')
    params.maxNum = math.min(max, params.maxNum)
    params.messagePosted = self.messagePosted
    -- params.priceType = comumeItemID
    params.singlePoint = price
    params.moneyIcon = self.getCurrencyIcon and self:getCurrencyIcon() or 'blankFrame.png'
    params.id = shopData:getShopTargetId()
    params.hasNum = count

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
    view.ui.m_useBtn:setEnabled(realCanBuy > 0)

end

function ShopImpl:create(viewSize,mgrIns,tCellCls)
    ShopImpl.s_mgrIns = mgrIns
    ShopImpl.s_cellClass = tCellCls
    local node = ShopImpl.new(viewSize)
    if node:initNode() then
    	return node 
    end
end

function ShopImpl:getShopCtrl(  )
	local tIns = self.m_curIns
	if not tIns then
		tIns = ShopImpl.s_mgrIns
		self.m_curIns = tIns
	end
	return tIns
end

function ShopImpl:getCellClass(  )
    return ShopImpl.s_cellClass or CellClass
end

function integrateSkinShop:getImplClass(  )
    return ShopImpl
end

function integrateSkinShop:getShopMgrIns(  )
    return require("game.WelfareIntegrate.integrateSkinAct.integrateSkinShopMgr").getInstance()
end

function integrateSkinShop:onCleanup(  )
	superClass.onCleanup(self)
end

function integrateSkinShop:ctor( data )
	superClass.ctor(self,data)

	self.m_shopNode.gridSizeForTable = self.gridSizeForTable

	self.m_numRoot:setPositionY(-400)
	if self.m_touchBtn then
		self.m_touchBtn:setVisible(false)
	end

	self:setAddBtn(false)
end

function integrateSkinShop:setAddBtn( isShow )
    self.m_addBtn:setVisible( false )
end

function integrateSkinShop:setAdImage(  )
	local ac = self.m_addroot:getChildren()
	for _,v in ipairs(ac) do
		local name = v:getName()
		local is_num = v:getTag() == 17
		v:setVisible(is_num)
	end
end

function integrateSkinShop:makeCdTime(  )
end

function integrateSkinShop:gridSizeForTable( tabView, idx )
	return 315,148
end

return integrateSkinShop

