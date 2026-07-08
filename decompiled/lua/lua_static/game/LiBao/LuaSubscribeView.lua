local LuaSubscribeView = class("LuaSubscribeView",
    function()
        return PopupBaseView:create()
    end
)
LuaSubscribeView.__index = LuaSubscribeView

local tab_index_property_package = 1
local tab_index_dressing_package = 2

-------------------------------------------------------------------------------------------
DressPkgListViewCell = class("DressPkgListViewCell",
    function()
        return cc.Layer:create()
    end
)
DressPkgListViewCell.__index = DressPkgListViewCell

function DressPkgListViewCell:create(data)
    local view = DressPkgListViewCell.new(data)
    if view:initView(data) then
        return view
    end
    return nil
end

function DressPkgListViewCell:initView(data)
    -- dump(data,"DressPkgListViewCell:initView+++")
    local ccbiUrl = "Lua_subscribeDressPkgCell"
    local proxy = cc.CCBProxy:create()
    local bg = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(bg)
    self:setContentSize(bg:getContentSize())
    self:setData(data)
    return true
end

function DressPkgListViewCell:setData(data)
	-- dump(data, "DressPkgListViewCell:setData+++")
	if not data then 
		return 
	end
	if not self.isTblNodesInit then 
		self.isTblNodesInit = true
		self.tblNodes = {{},{},{},{}}
		self.tblNodes[1].picNode = self.m_picNode1
		self.tblNodes[1].itemNode = self.m_itemsNode1
		self.tblNodes[2].picNode = self.m_picNode2
		self.tblNodes[2].itemNode = self.m_itemsNode2
		self.tblNodes[3].picNode = self.m_picNode3
		self.tblNodes[3].itemNode = self.m_itemsNode3
		self.tblNodes[4].picNode = self.m_picNode4
		self.tblNodes[4].itemNode = self.m_itemsNode4
	end
	-- dump(tblNodes)
	local desScaleNum = nil
	if CCCommonUtilsForLua:isIosAndroidPad() then 
		desScaleNum = 1.8
	end
	for k=1,4 do 
		local picNode = self.tblNodes[k].picNode
		local itemNode = self.tblNodes[k].itemNode
		itemNode:setVisible(data[k]~=nil)
		if data[k] then
			picNode:removeAllChildren() 
			local itemData = { type = 0, itemId = data[k].itemId, desScale=desScaleNum}
    		-- itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode
    		LibaoCommonFunc.createItemInfoShow(itemData, picNode, 100, nil, nil, nil, true)
    	end
    end
end
-----------------------------------------------------------------------------------------------


function LuaSubscribeView:create(dict)
	local view = LuaSubscribeView.new()
	if view:initView(dict) == false then
		return nil
	end
  	return view
end

function LuaSubscribeView:initView(dict)
	if self:init(true, 0) == false then
		dump("LuaSubscribeView init error")
    	return false	
	end

	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 505, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 512, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/Lua_subscribeCardView.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		dump("LuaSubscribeView loadccb error")
		return false
	end
	local realSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(realSize)
  	self:addChild(nodeccb)
  	if self.m_bIsPad then
  		nodeccb:setScale(2.4)
  	else
  		nodeccb:setPosition(cc.p((realSize.width-640)*0.5, (realSize.height-852)*0.5))
  	end

  	self.ccbNode = nodeccb
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	self:registerTouchFuncs()

  	self:initSubscibeView()

  	local name = getLang("9400642")
  	local desc = getLang("9400643")
  	if name ~= "" and desc ~= "" then
	  	local descNode = CommonItemDescNode:call("create", name, desc, false)
	    nodeccb:addChild(descNode)
	    descNode:setVisible(false)
	    local size = nodeccb:getContentSize()
	    descNode:setPosition(cc.p(size.width*0.5, size.height*0.5))
    	self.descNode = descNode
    else
    	self.m_tipBtn:setVisible(false)
    end
    self.descNodeShow = false

    if isAndroid() then
    	self.m_confirmBtn:setPositionX(0)
    	self.m_restoreBtn:setVisible(false)
    	self.m_tipBtn:setVisible(false)
    	self.m_urlNode:setVisible(false)
    	self.m_msglabel:setVisible(false)
    	local node2 = self.m_sprBG:getChildByTag(2)
    	if node2 then
    		node2:setVisible(false)
    	end
    else
    	-- 设置跳转连接
    	self.iosTipUrl = "https://www.apple.com/legal/internet-services/terms/site.html"
    	local strLen = #self.iosTipUrl
    	local copyLen = 45
    	if strLen < copyLen then
    		copyLen = strLen
    	else
    		local str2 = string.sub(self.iosTipUrl, copyLen, strLen)
	    	self.m_urlLbl2:setString(str2)
	    	local line2 = cc.LayerColor:create(cc.c4b(96, 189, 255, 255))
	    	local urlSize = self.m_urlLbl2:getContentSize()
	    	line2:setContentSize(cc.size(urlSize.width+4, 1))
	    	line2:setAnchorPoint(cc.p(0, 1))
	    	local posx, posy = self.m_urlLbl2:getPosition()
	    	line2:setPosition(cc.p(posx - 2, posy - 21))
	    	self.m_urlNode:addChild(line2)
    	end
    	local str1 = string.sub(self.iosTipUrl, 1, copyLen)
    	self.m_urlLbl:setString(str1)
    	self.m_urlTipLbl:setString(getLang("102105"))
    	local line = cc.LayerColor:create(cc.c4b(96, 189, 255, 255))
    	local urlSize = self.m_urlLbl:getContentSize()
    	line:setContentSize(cc.size(urlSize.width+4, 1))
    	line:setAnchorPoint(cc.p(0, 1))
    	local posx, posy = self.m_urlLbl:getPosition()
    	line:setPosition(cc.p(posx - 2, posy-21))
    	self.m_urlNode:addChild(line)

    	-- self.m_msglabel:setString(getLang("9400643"))
    	self:setMsg(getLang("9400643"))
    	self.m_tipBtn:setVisible(false)

    	-- local node1 = self.m_sprBG:getChildByTag(1)
    	-- local node2 = self.m_sprBG:getChildByTag(2)
    	-- node1:setScaleY(1.08)
    	-- node2:setScaleY(1.2)
    	-- local bgSize = self.m_bg:getContentSize()
    	-- self.m_bg:setContentSize(cc.size(bgSize.width, bgSize.height + 100))
    	-- self.m_contentNode:setPositionY(200)
    	
    end

    self.m_tipBtn:setVisible(true)
	CCCommonUtilsForLua:setButtonTitle(self.m_btnPropertyPackage, getLang("9200629"))
	CCCommonUtilsForLua:setButtonTitle(self.m_btnDressPackage, getLang("9200630"))
	local bIsDressPkgFunOn = CCCommonUtilsForLua:isFunOpenByKey("dress_subscribe")
	self.m_btnPropertyPackage:setVisible(bIsDressPkgFunOn)
	self.m_btnDressPackage:setVisible(bIsDressPkgFunOn)
 	self:showView(tab_index_property_package)
    return true
end

function LuaSubscribeView:setMsg( msg )
	if isAndroid() then
	else
		self.m_msglabel:setVisible(false)
		self.m_msglabel:setString("")
		local t_lb = self.m_msglabel1
		if not t_lb then
			t_lb = utils.getExtendClass("adaptLabelTTF").create(msg,
				cc.size(470,120),{cc.c3b(110,45,0),16})
			self.m_msglabel1 = t_lb
			local tt = self.m_msglabel

			local tx,ty = tt:getPosition()
			local pa = tt:getParent()
			pa:addChild(t_lb)
			t_lb:setPosition(cc.p(tx + 470 /2,ty))
		else
			t_lb:setString(msg)
		end
	end
end

function LuaSubscribeView:onEnter()
	-- self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)

	-- 支付成功的回调通知
	local function onPaySuccess( ref )
		-- 购买成功
		dump(" ~~~~~~~~~~~~~~ on onPaySuccess ref in LuaSubscribeView is: "..tostring(ref))
		if self.curTabIndex == tab_index_property_package then 
			self:initSubscibeView()
		else
			self:initSubscibeViewDressLiBao()
		end
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onPaySuccess)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, PAYMENT_COMMAND_RETURN)
end

function LuaSubscribeView:onExit()
	-- self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	CCSafeNotificationCenter:unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function LuaSubscribeView:update(dt)
end

function LuaSubscribeView:onTouchBegan(x, y)
	dump("LuaSubscribeView onTouchBegan")
	self.touchType = 0
	if touchInside(self.m_bg, x, y)==false then
		self.touchType = 1
		return true
	elseif self.descNodeShow and touchInside(self.descNode, x, y) == false then
		self.descNodeShow = false
		self.descNode:setVisible(false)
		return true
	elseif self.m_urlNode:isVisible() and touchInside(self.m_urlTouchNode, x, y) then
		self.touchType = 2
		return true
	end
	return false
end

function LuaSubscribeView:onTouchMoved(x, y)

end

function LuaSubscribeView:onTouchEnded(x, y)
	dump("LuaSubscribeView onTouchEnded ~~~~~~~~")
	if self.touchType == 1 and touchInside(self.m_bg, x, y)==false then
		PopupViewController:comFunc("removeLastPopupView", 0)
	elseif self.touchType == 2 then
		if self.m_urlNode:isVisible() and touchInside(self.m_urlTouchNode, x, y) then
			local url = self.iosTipUrl
			GameController:call("goTurntoUrl", url)
		end
	end
end

function LuaSubscribeView:onConfirmClick()
	-- dump("LuaSubscribeView : on onConfirmBtn ~~~~~~")
	if not self.descNodeShow then
		self.m_confirmBtn:setEnabled(false)
		local pkgId = self.exchangeItem.id
		if self.curTabIndex == tab_index_dressing_package then 
			pkgId = self.exchangeItemDressPkg.id
			dump(pkgId, "tab_index_dressing_package+++")
			dump(self.exchangeItemDressPkg)
		else
			dump(pkgId, "tab_index_property_package+++")
			dump(self.exchangeItem)
		end
		if not pkgId then 
			dump("error, pkgId is nil+++")
			return 
		end
	 	LuaController:call("callPayment", pkgId)
	 end
end

function LuaSubscribeView:onRestoreClick()
	dump("LuaSubscribeView:onRestoreClick ~~~~~~~~")
	if not self.descNodeShow then
		self.m_restoreBtn:setEnabled(false)
		PayController:call("getInstance"):call("restoreIOSCompletedTransactions")
	end
end

function LuaSubscribeView:onBtnPropertyPackageClick( )
	self:showView(tab_index_property_package)
end

function LuaSubscribeView:onBtnDressPackageClick( )
	self:showView(tab_index_dressing_package)
end

function LuaSubscribeView:highLightBtn( btnIndex )
	self.m_btnIndex = btnIndex
    if btnIndex == tab_index_property_package then 
        self.m_btnDressPackage:setEnabled(true)
        self.m_btnPropertyPackage:setEnabled(false)
    elseif btnIndex == tab_index_dressing_package then
        self.m_btnDressPackage:setEnabled(false)
        self.m_btnPropertyPackage:setEnabled(true)
    end
end

function LuaSubscribeView:showView(tabIndex)
	self.curTabIndex = tabIndex
	self:highLightBtn(tabIndex)
	if tabIndex == tab_index_property_package then 
		self.m_dressPackageListContent:setVisible(false)
		self.m_effectNode1:setVisible(true)
		self.m_effectNode2:setVisible(true)
		self.m_effectNode3:setVisible(true)
		self.m_effectNode4:setVisible(true)
		self:initSubscibeView()
	elseif tabIndex == tab_index_dressing_package then 
		self.m_dressPackageListContent:setVisible(true)
		self.m_effectNode1:setVisible(false)
		self.m_effectNode2:setVisible(false)
		self.m_effectNode3:setVisible(false)
		self.m_effectNode4:setVisible(false)
		self:initSubscibeViewDressLiBao()
	end
end

function LuaSubscribeView:cellSizeForTable(tab, idx)
    return 450,118
end

function LuaSubscribeView:tableCellAtIndex(tab, idx)
    Dprint('LuaSubscribeView:tableCellAtIndex', idx)
    if (idx >= self:numberOfCellsInTableView()) then 
        return 
    end
    local dict = self.tblDataDressPkgItems[idx+1]
    if not dict then
        return
    end
    local cell = tab:dequeueCell()
    if (cell) then
        local node = cell:getChildByTag(666)
        if node then node:setData(dict) end
    else
        local node = DressPkgListViewCell:create(dict)
        node:setTag(666)
        cell = cc.TableViewCell:create()
        cell:addChild(node)
    end
    return cell
end

function LuaSubscribeView:numberOfCellsInTableView(tab)
	if not self.tblDataDressPkgItems then 
		return 0
	end
    return #(self.tblDataDressPkgItems)
end

function LuaSubscribeView:initDressLiBaoData(data)
	if self.isDressLiBaoDataInit and self.tblDataDressPkgItems and #self.tblDataDressPkgItems > 0 then 
		return 
	end
	if not data and (not self.exchangeItemDressPkg 
		or not self.exchangeItemDressPkg.para9 
		or self.exchangeItemDressPkg.para9 == "") then 
		self.tblDataDressPkgItems = {}
		return
	end
	self.isDressLiBaoDataInit = true
	self.tblDataDressPkgItems = {}
    local statusIds = data and data.state or self.exchangeItemDressPkg.para9
	local tblStatusIds = string.split(statusIds, ";")
	local cellData = {}
	for k,id in pairs(tblStatusIds) do
		local tmp = {}
		tmp.statusId = id
		tmp.itemId = CCCommonUtilsForLua:call("getPropById", id, "itemId")
		cellData[#cellData+1] = tmp
		if #cellData == 4 then 
			self.tblDataDressPkgItems[#self.tblDataDressPkgItems+1] = cellData
			cellData = {}
		end
	end
	if #cellData > 0 then 
		self.tblDataDressPkgItems[#self.tblDataDressPkgItems+1] = cellData
	end
end

--装扮礼包
function LuaSubscribeView:initSubscibeViewDressLiBao()
	dump("LuaSubscribeView:initSubscibeViewDressLiBao+++")	
	self.m_buyNode:setVisible(true)
	CCCommonUtilsForLua:setButtonTitle(self.m_confirmBtn, getLang("9450197"))
	CCCommonUtilsForLua:setButtonTitle(self.m_restoreBtn, getLang("9400628"))
	self.m_priceLbl:setString(getLang("9400580", ""))
	self.m_confirmBtn:setEnabled(false)

	local xmlData = self:getLocalXmlData(2)
	-- utils.dump(xmlData,"initSubscibeViewDressLiBao~~~")
	local exchangeItem
	if not table.isNilOrEmpty(xmlData) then
		exchangeItem = LiBaoController.getInstance():getGoldExchangeItemById(xmlData.exchange_id)
	else
		exchangeItem = LiBaoController.getInstance():getExchangeItemByType("302")[1]
		if not exchangeItem then
			self.m_confirmBtn:setEnabled(false)
			CCCommonUtilsForLua:setButtonTitle(self.m_confirmBtn, getLang("9450197"))
			self.m_priceLbl:setString(getLang("9450197")) -- 9450197=立即订阅
			return
		end
	end
    self.exchangeItemDressPkg = exchangeItem
	self:initDressLiBaoData(xmlData)
	if not self.m_tableViewDressPkg then 
		local listSize = self.m_dressPackageListContent:getContentSize()
	    self.m_tableViewDressPkg = cc.TableView:create(listSize)
	    self.m_tableViewDressPkg:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	    self.m_tableViewDressPkg:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	    self.m_tableViewDressPkg:setDelegate()
	    self.m_tableViewDressPkg:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	    self.m_tableViewDressPkg:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	    self.m_tableViewDressPkg:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	    self.m_dressPackageListContent:addChild(self.m_tableViewDressPkg)
	    self.m_tableViewDressPkg:reloadData()
	end

    local monthcardList = GlobalDataCtr.getMonthCardInfoList()
	if not monthcardList then
		return
	end
	-- 对应月卡数据
	local exchangeId = xmlData and xmlData.exchange_id or exchangeItem.id
    local monthCardInfo = monthcardList[exchangeId]
	if not monthCardInfo then
		return
	end

	local mBuy = monthCardInfo:call("getBuy")
	if mBuy then
		self.m_confirmBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.m_confirmBtn, getLang("169108"))
		self.m_priceLbl:setString(getLang("169108")) --169108=已购买
	elseif not exchangeItem then
		self.m_confirmBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.m_confirmBtn, getLang("9450197"))
		self.m_priceLbl:setString(getLang("9450197")) -- 9450197=立即订阅
	else
		-- 未购买
		self.m_buyNode:setVisible(true)
		self.m_confirmBtn:setEnabled(true)
		local label = LuaController:call("getDollarString", exchangeItem.dollar, exchangeItem.product_id)
		self.m_priceLbl:setString(getLang("9400580", label))--9400580=订阅1个月 {0}
		CCCommonUtilsForLua:setButtonTitle(self.m_confirmBtn, label .. getLang( '9400581' ))
	end
	self:setMsg(getLang("9200628"))
	-- self.exchangeItemDressPkg.para9 = "510368;510368;510368;510368;510368;510368;510368;510368;510368;510368;510368"
end

-- 界面初始化数据
function LuaSubscribeView:initSubscibeView()
	-- 按照type取对应的礼包数据，实际上应该为300
	self.m_gotTitle:setString(getLang("9400579"))
	self.m_subScribeTitle:setString(getLang("9400581"))
	
	for i = 1, 4 do
		local baseNode = self["m_effectNode"..i]
		local effectLbl = baseNode:getChildByTag(2)
		effectLbl:setString(getLang(tostring(9400573+i)))
	end
	
	self.m_buyNode:setVisible(true)
	-- self.m_confirmBtn:setVisible(true)
	CCCommonUtilsForLua:setButtonTitle(self.m_confirmBtn, getLang("9450197"))
	CCCommonUtilsForLua:setButtonTitle(self.m_restoreBtn, getLang("9400628"))
	self.m_priceLbl:setString(getLang("9400580", ""))
	self.m_confirmBtn:setEnabled(false)

	local xmlData = self:getLocalXmlData(1)
	local exchangeItem
	if not table.isNilOrEmpty(xmlData) then
		exchangeItem = LiBaoController.getInstance():getGoldExchangeItemById(xmlData.exchange_id)
	else
		exchangeItem = LiBaoController.getInstance():getExchangeItemByType("300")[1]
	end
    if not exchangeItem then
		dump("LuaSubscribeView exchangeItem nile ~~~~~~~~")
    	return
    end
    local monthcardList = GlobalDataCtr.getMonthCardInfoList()
	if not monthcardList then
		dump("LuaSubscribeView monthcardList nile ~~~~~~~~")
		return
	end
    -- 对应月卡数据
    local monthCardInfo = monthcardList[exchangeItem.id]
	if not monthCardInfo then
		dump("LuaSubscribeView monthCardInfo nile ~~~~~~~~")
		return
	end
    dump(exchangeItem, "exchangeItem is: ")
    self.exchangeItem = exchangeItem
    dump(monthCardInfo, "monthCardInfo is: ")

    -- local times = monthCardInfo:getProperty("getTimes")
    local mBuy = monthCardInfo:call("getBuy")

    dump("mBuy is: "..tostring(mBuy).." 9400628 is: "..tostring(getLang("9400628")))

	-- local mBuy = true
	if not mBuy then
		-- 未购买
		self.m_buyNode:setVisible(true)
		self.m_confirmBtn:setEnabled(true)
		local label = LuaController:call("getDollarString", exchangeItem.dollar, exchangeItem.product_id)
		self.m_priceLbl:setString(getLang("9400580", label))--9400580=订阅1个月 {0}
		CCCommonUtilsForLua:setButtonTitle(self.m_confirmBtn, label .. getLang( '9400581' ) )
	else
		self.m_confirmBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.m_confirmBtn, getLang("169108"))
		self.m_priceLbl:setString(getLang("169108")) --169108=已购买

		-- 剩余时间
	end
	self:setMsg(getLang("9400643"))
end

function LuaSubscribeView:onTipBtnClick()
	local msgId = self.m_btnIndex == tab_index_property_package and "9400643" or "9200628"
	utils.showHelp(getLang(msgId),getLang("115885"))
	-- if self.descNode then
	-- 	self.descNodeShow = true
	-- 	self.descNode:setVisible(true)
	-- end
end

function LuaSubscribeView:getLocalXmlData(select_type)
	if not select_type then
		return
	end
	local xmlDataTbl = CCCommonUtilsForLua:getGroupByKey("subscribe")
	local data = table.find(xmlDataTbl, function(cur)
		return cur.type == tostring(select_type)
	end)
	return data
end

--------------------------------------------- 月卡模块End ---------------------------------------------------------
return LuaSubscribeView



