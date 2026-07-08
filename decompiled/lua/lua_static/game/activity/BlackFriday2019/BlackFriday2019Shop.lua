-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-01-20 14:38:05
local superClass = Drequire("game.tournament.RacingExchangeStoreNode")
local BlackFriday2019ShopImpl = class("BlackFriday2019ShopImpl", superClass)

local BlackFriday2019Shop = class("BlackFriday2019Shop",cc.Layer)
BlackFriday2019Shop.BlackFriday2019ShopImpl = BlackFriday2019ShopImpl

-- RacingExchangeStoreCell
local cellSuper = Drequire("game.tournament.RacingExchangeStoreCell")
local cellClass = class("BlackFriday2019Cell",cellSuper)
BlackFriday2019Shop.CellClass = cellClass

function cellClass:create(mgrIns)
    cellClass.s_mgrIns = mgrIns
    local ret = cellClass.new("game.tournament.RacingExchangeStoreCell_ui", "RacingExchangeStore_BuyConfirm")
    ret:makeHeightAdd(50)
    return ret
end

function cellClass:makeHeightAdd( th )
    local ori_s = self.ui.m_nameLabel2:getDimensions(  )
    self.ui.m_nameLabel2:setDimensions(ori_s.width,ori_s.height + th)
    self.ui.m_nameLabel2:setPositionY( self.ui.m_nameLabel2:getPositionY(  ) - th /2 )
    self.ui.m_numNode:setPositionY(-30)
end

function cellClass:refreshCell(info , idx) 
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
        num = 1,
        txtBg = true
    }

    LibaoCommonFunc.createDataItemTouchNode({
                itemData = itemData,
                iconNode = self.ui.m_iconNode,
                iconSize = 80,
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

function cellClass:showOther()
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

	local max = tonumber(shopData.m_info.allBuyTimes or '1')
	local cur = math.min(tonumber(shopData.m_info.alreadyBuyTimes),max)
	local lt = max - cur

    self.ui.m_buyButton:setEnabled(lt > 0)

    self.ui.m_nameLabel:setVisible(false)
    self.ui.m_nameLabel2:setString(self.ui.m_nameLabel:getString())

    if self.ui.m_itemNum then
        local itemNumTxt = table.concat({'x',atoi(shopData.m_info.itemNum)})
        self.ui.m_itemNum:setString(itemNumTxt)
    end
end

function cellClass:getCurrencyIcon(  )
	local icon = self:getShopCtrl():getCurrenceIcon()
	return icon
end

function cellClass:checkBuyCondition()
    local price = tonumber(self.m_info:getItemSellPrice())
    local count = self:getNowHave()
    return count >= price
end

function cellClass:getShopCtrl(  )
	local tIns = self.m_curIns
	if not tIns then
		tIns = self.s_mgrIns
		self.m_curIns = tIns
	end
	return tIns
end

function cellClass:getNowHave(  )
	local mIns = self:getShopCtrl()
    return mIns:getCurrenceCount()
	-- local itemId = mIns:getCurrenceId()
	-- local _,info = utils.getItemNameByItemId(itemId)
	-- return info and info:call("getCNT") or 0
end

function cellClass:onBuyButtonClick()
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
    local max = tonumber(shopData.m_info.allBuyTimes or '1')
    params.maxNum = math.min(max, params.maxNum)
    params.messagePosted = self.messagePosted
    -- params.priceType = comumeItemID
    params.singlePoint = price
    params.moneyIcon = self.getCurrencyIcon and self:getCurrencyIcon() or 'blankFrame.png'
    params.id = shopData:getShopTargetId()
    params.hasNum = count
    params.iconNum = atoi(shopData.m_info.itemNum)

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
    view.ui.m_useBtn:setEnabled(realCanBuy > 0)

end

function BlackFriday2019ShopImpl:create(viewSize,mgrIns,tCellCls)
	---- utils.dump(viewSize,"BlackFriday2019ShopImpl:create")
    BlackFriday2019ShopImpl.s_mgrIns = mgrIns
    BlackFriday2019ShopImpl.s_cellClass = tCellCls
    local node = BlackFriday2019ShopImpl.new(viewSize)
    if node:initNode() then
    	return node 
    end
end

function BlackFriday2019ShopImpl:getShopCtrl(  )
	local tIns = self.m_curIns
	if not tIns then
		tIns = BlackFriday2019ShopImpl.s_mgrIns
		self.m_curIns = tIns
	end
	return tIns
end

function BlackFriday2019ShopImpl:gridAtIndex(tabView, idx)
	if idx >= #self.itemData then return end

	local cell = tabView:dequeueGrid()

	if cell then
        cell:refreshCell(self.itemData[idx + 1], idx)
	else
        -- cell = cellClass:create(self:getShopCtrl())
        cell = self:getCellClass():create(self:getShopCtrl())
        -- cell = cellSuper:create()
        cell:refreshCell(self.itemData[idx + 1], idx)
	end

	return cell
end

function BlackFriday2019ShopImpl:getCellClass(  )
    return BlackFriday2019ShopImpl.s_cellClass or cellClass
end

function BlackFriday2019ShopImpl:updateNode()
    superClass.updateNode(self)

    local _ = self.m_parentIns and self.m_parentIns:trySetIconAndNum()
end

function BlackFriday2019Shop:getShopMgrIns(  )
    return require("game.activity.BlackFriday2019.BlackFriday2019Mgr").getInstance():getShopMgrIns()
end

function BlackFriday2019Shop:getCellClass(  )
    return nil
end

function BlackFriday2019Shop:adjustSize( data )
    return data
end

function BlackFriday2019Shop:getImplClass(  )
    return BlackFriday2019ShopImpl
end

function BlackFriday2019Shop:ctor(data)
	-- utils.dump(data,"BlackFriday2019ShopImpl:create")
    self.m_shopMgrIns = self:getShopMgrIns()
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "science")
	local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/SingleFestival2019Shop.ccbi"
    local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
    if ccbNode == nil then
        return false
    end
  
    self:addChild(ccbNode)
   

    self:setAdImage()

    registerTouchHandler(self)

    data = self:adjustSize(data)

    local shopNode = self:getImplClass():create(data,self.m_shopMgrIns,self:getCellClass())
    self.m_content:addChild(shopNode,-1)
    self.m_shopNode = shopNode
    shopNode.m_parentIns = self


    -- self.m_helpBtn:addHandleOfControlEvent(handler(self,self.onHelpClick), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    self.m_addBtn:addHandleOfControlEvent(handler(self,self.onAddClick), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    local pClass = Drequire("utils.arrangeHorrizenCenter")
	self.m_adaptCenterCp = pClass.create(self.m_numRoot,6,640,2)

    self.m_juanSpr:setVisible( false )
    self:setAddBtn(false)
    self:trySetIconAndNum()

    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.m_top:setPositionY(data.height + 393)
		local wp = cc.p(0,data.height)
		local np = self.m_content:convertToNodeSpace(wp)
		self.m_touchBtn:setPositionY(np.y)
	end

    registerScriptObserver(self, self.refreshCurrence, MSG_TOOL_CHANGE)
end

function BlackFriday2019Shop:setAdImage(  )
    local sf = utils.getSafeSpriteFrame("b5_2019_07.png","blankFrame.png")
    self.m_adPic1:setSpriteFrame(sf)
end

function BlackFriday2019Shop:trySetIconAndNum(  )
    self:runAction(utils.getDelayAction( 0.2, function (  )
        self.m_retryCnt = (self.m_retryCnt or 0) + 1
        local shopIns = self.m_shopNode:getShopCtrl()
        local t_icon = shopIns:getCurrenceIcon()
        local t_count = shopIns:getCurrenceCount()

        -- local itemId = self.m_shopNode:getShopCtrl():getCurrenceId()
        -- local _,info = utils.getItemNameByItemId(itemId)
        if t_icon and t_count then
            self.m_juanSpr:setVisible( true )
            self:setAddBtn( true )
            self:setCurrencyIcon()
            self:refreshCurrence()
        elseif self.m_retryCnt < 3 then
            self:trySetIconAndNum()
        end
    end ))
end

function BlackFriday2019Shop:setAddBtn( isShow )
    self.m_addBtn:setVisible( isShow )
end

function BlackFriday2019Shop:setCurrencyIcon(  )
	local currId = self.m_shopNode:getShopCtrl():getCurrenceIcon()
	utils.resetItemIcon(self.m_juanSpr,currId)
end

function BlackFriday2019Shop:onHelpClick(  )
	-- cclog("onHelpClick,,,")
end

function BlackFriday2019Shop:onAddClick(  )
	self.m_shopNode:getShopCtrl():showItemGetMethodView()
end

function BlackFriday2019Shop:onCleanup(  )
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	
end

function BlackFriday2019Shop:refreshCurrence(  )
    if not self.m_shopNode then
        return
    end
	local t_count = self.m_shopNode:getShopCtrl():getCurrenceCount()
	self.m_juantxt:setString('x' .. CC_CMDITOA(t_count))
	self.m_adaptCenterCp:refreshLayout()
end

return BlackFriday2019Shop

