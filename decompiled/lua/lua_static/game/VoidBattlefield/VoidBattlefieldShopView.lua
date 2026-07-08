local VoidBattlefieldShopView_INIT = "VoidBattlefieldShopView_INIT"
local MSG_VOIDBATTLEFIELD_SHOP_CHANGE = "msg_voidbattlefield_shop_change"
local ShopItemController = Drequire("game.shop.ShopItemController").new()
local message = "VoidBattlefieldShopBuy_Message"
local VoidBattlefieldShopView = class("VoidBattlefieldShopView",
	function()
        return PopupBaseView:create()
    end
)
VoidBattlefieldShopView.__index = VoidBattlefieldShopView

local VoidBattlefieldShopCell = class("VoidBattlefieldShopCell",
	function() 
		return cc.Layer:create() 
	end
)
VoidBattlefieldShopCell.__index = VoidBattlefieldShopCell

function VoidBattlefieldShopView:create()
    local view = VoidBattlefieldShopView.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldShopView_ui"):create(view, 0)
    if view:initView() then
        return view
    else
    	return nil
    end
end

function VoidBattlefieldShopView:initView()
    
	CCLoadSprite:call("doResourceByCommonIndex", 10, true)
	CCLoadSprite:call("loadDynamicResourceByName", "VoidBattleField_face")

	self.m_data = {}
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRecord, getLang("110110"))
	self.ui.m_pointLabel:setString(_lang("4514044"))
	local listSize = self.ui.m_infoList:getContentSize()

	local moneyIcon = CCCommonUtilsForLua:call("getIcon", tostring("214933"))
	local frame = CCLoadSprite:call("loadResource", moneyIcon)
	self.ui.m_sprPoint:setSpriteFrame(frame)

	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_tableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_tableView:setDelegate(delegate)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.ui.m_infoList:addChild(self.m_tableView)
	self.m_tableView:reloadData()
    
    return true
end

function VoidBattlefieldShopView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function VoidBattlefieldShopView:onTipBtnClick()
    LuaController:call("showFAQ","45300")
    -- YesNoDialog:show(getLang("9401150")) 
end

function VoidBattlefieldShopView:onTouchBegan(x, y)
	
end

function VoidBattlefieldShopView:onTouchMoved(x, y)

end

function VoidBattlefieldShopView:onTouchEnded(x, y)

end

function VoidBattlefieldShopView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(_lang("4514043"))
	registerScriptObserver(self, self.onConfirmBuy, message)
    registerScriptObserver(self, self.setShopData, ShopItemController.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.setShopData, ShopItemController.m_buyShopItemNotifyKey)
    ShopItemController:getSellItem("27")
end

function VoidBattlefieldShopView:onExit()
	unregisterScriptObserver(self, message)
    unregisterScriptObserver(self, ShopItemController.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, ShopItemController.m_buyShopItemNotifyKey)
end

function VoidBattlefieldShopView:onConfirmBuy(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.shopId and tbl.count then
		ShopItemController:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
	end
end

function VoidBattlefieldShopView:setShopData(tbl)
	local shopTbl = ShopItemController:getShopItemInfo()
	dump(shopTbl, "VoidBattlefieldShopView.tbl", 10)
	self.m_data = {}
    if shopTbl then
	    for k,v in pairs(shopTbl) do
	    	if v.m_sale_type and tonumber(v.m_sale_type) == 27 then
	    		table.insert(self.m_data , v)
	    	end
	    end
	end

	local tinfo = ToolController:call("getToolInfoForLua", tonumber("214933"))
	if tinfo then
		local count = tinfo:call("getCNT")
		self.ui.m_pointNumLabel:setString(count)
	end

	if (self.m_tableView ~= nil) then
		self.m_tableView:setTouchEnabled(true)
		self.m_tableView:reloadData()
	end
end

function VoidBattlefieldShopView:gridAtIndex(tab, idx)
	dump(#self.m_data, "self.m_data.length")
	if (idx >= #self.m_data) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_data[idx + 1]

	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(idx, data) end
	else
	 	local node = VoidBattlefieldShopCell:create(idx, data)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		node.newParentNode = self.ui.m_infoList
		cell:addChild(node)
	end

	return cell
end

function VoidBattlefieldShopView:numberOfCellsInTableView(tab)
	local cellNum = #self.m_data
	return math.floor(cellNum /2 + (cellNum % 2 == 0 and 0 or 1))
end

function VoidBattlefieldShopView:numberOfGridsInCell(tab)
	return 4
end

function VoidBattlefieldShopView:gridSizeForTable(tab)
	return 160, 210
end

--CLASS VoidBattlefieldShopCell 
function VoidBattlefieldShopCell:create(idx, data)
	local node = VoidBattlefieldShopCell.new()
	if node:initNode(idx, data) then
		return node
	end
end

function VoidBattlefieldShopCell:initNode(idx, data)
	local ccbUri = "VoidBattlefieldShopCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)

	self:setContentSize(node:getContentSize())
	self:addChild(node)
	self:setData(idx, data)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self:registerScriptHandler(onNodeEvent)

	return true
end

function VoidBattlefieldShopCell:setData(idx, data)
	self.index = idx
	self.itemData = data
	self.m_buyLeft = 0
	local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 5))
    CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 90, true)
    self.m_picNode1:addChild(iconBg)
    local pic = CCCommonUtilsForLua:call("getIcon", self.itemData.m_item_id)
    local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 76, true)
    self.m_picNode1:addChild(icon)

    local nameStr = getLang(CCCommonUtilsForLua:call("getPropById", self.itemData.m_item_id, "name"))
    self.m_nameText1:setString(nameStr)
	-- self.m_numText1:setString("x1")
	self.m_price = self.itemData.m_value_item_num
	self.m_priceText1:setString(CC_ITOA_K(self.m_price))

	local maxNum = self.itemData.m_buy_times_refresh_count 
    local hasBuyNum = self.itemData.m_totalBuy
    if maxNum > 0 then
        self.m_buyLeft = maxNum - hasBuyNum
        self.m_numText1:setString(hasBuyNum .. "/" .. maxNum)
    else
        if self.itemData.m_buy_times_daily and self.itemData.m_todayBuy and tonumber(self.itemData.m_buy_times_daily) > 0 then
            self.m_buyLeft = tonumber(self.itemData.m_buy_times_daily) - tonumber(self.itemData.m_todayBuy)
            self.m_numText1:setString(self.itemData.m_todayBuy .. "/" .. self.itemData.m_buy_times_daily)
        end
    end

	if self.m_buyLeft <= 0 then
		self.m_downnode1:setVisible(false)
        self.m_sellOutTip:setVisible(true)
        self.m_sellOutTip:setString(getLang("3200152"))
    else
        self.m_downnode1:setVisible(true)
        self.m_sellOutTip:setVisible(false)
    end
	
	local moneyIcon = CCCommonUtilsForLua:call("getIcon", tostring(self.itemData.m_value_item))
	local frame = CCLoadSprite:call("loadResource", moneyIcon)
    self.m_sprPoint:setSpriteFrame(frame)
end
	
function VoidBattlefieldShopCell:getParentNode()
	if self.newParentNode then 
		return self.newParentNode
	end
	return nil
end

function VoidBattlefieldShopCell:onEnter()
	
end

function VoidBattlefieldShopCell:onExit()

end

function VoidBattlefieldShopCell:onTouchBegan(x, y)
	local node = self:getParentNode()
	if (not node) then dump("no parent???????") return false end

	if (isTouchInside(node, x, y) and isTouchInside(self.m_hintNode1, x, y)) then
		self.m_touchPoint = ccp(x, y)
		return true
	end
	return false
end

function VoidBattlefieldShopCell:onTouchEnded(x, y)
	local node = self:getParentNode()
	if (not node) then return end
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	if (not isTouchInside(node, x, y)) then return end
	if (isTouchInside(self.m_hintNode1, x, y)) then
		self:buyGoodsConfirm()
	end
end

function VoidBattlefieldShopCell:buyGoodsConfirm()
	if self.itemData.m_item_id and self.m_price > 0 and self.m_buyLeft > 0 then
		local comumeItemID = tonumber(self.itemData.m_value_item)
		local tinfo = ToolController:call("getToolInfoForLua", comumeItemID)
		if tinfo == nil then
			return
		end
		local count = tinfo:call("getCNT")
		local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
		local maxBuyMoney = math.max(1, math.floor(count / self.m_price))
		maxBuyMoney = math.min(maxBuyMoney, self.m_buyLeft)
		local params = {}
		params.itemId = self.itemData.m_item_id
		params.maxNum = maxBuyMoney
		params.messagePosted = "VoidBattlefieldShopBuy_Message"
		params.priceType = -1
		params.singlePoint = self.m_price
		params.moneyIcon = CCCommonUtilsForLua:call("getIcon", tostring(self.itemData.m_value_item))
		params.id = self.itemData.m_id
		
		local view = StoreBuyConfirmDialogForLua:create(params)
		PopupViewController:addPopupView(view)
	end
end

return VoidBattlefieldShopView