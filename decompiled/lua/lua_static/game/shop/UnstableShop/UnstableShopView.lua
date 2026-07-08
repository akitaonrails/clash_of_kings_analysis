-- @Author:fenghaibin 
-- @Date: 2022-07-05
-- @Description: 不稳定智慧商店view

local UnstableShopView = class("UnstableShopView", PopupBaseView)
local AllianceStoreIconCell = class(" AllianceStoreIconCell", cc.Layer) --页签icon

-- 10：上古神器 11：装备 12：科技 13：英雄 14：战技书
-- 15：外来文明 16：龙技能 17：通用
local UnstableTabIcon = {
    ["10"] = {name = "53110402",pic = "newAStore_icon_sgsq_94.png"}, 
    ["11"] = {name = "672286",pic = "newAStore_icon_wuzhuang94.png"}, 
    ["12"] = {name = "672291",pic = "newAStore_icon_zhihuidianshu.png"},            
    ["13"] = {name = "672285",pic = "newAStore_icon_chuanqi_94.png"},            
    ["14"] = {name = "672288",pic = "newAStore_icon_chuancheng02.png"},              
    ["15"] = {name = "52247191",pic = "newAStore_icon_wlwm_94.png"},     
    ["16"] = {name = "672287",pic = "newAStore_icon_kongyudianshu.png"},                 
    ["17"] = {name = "169956",pic = "newAStore_icon_tongyong.png"},      
}

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function UnstableShopView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"UnstableShopView.ccbi",0,nil,true,{
        "onCloseButtonClick", "onAddClick1", "onAddClick2"
    })
    CCLoadSprite:call("loadDynamicResourceByName", "NewAStore_face")
	self:initView()
end

function UnstableShopView:initView()
	-- 子页实例
	self.m_contentRoots = nil
    self.tabIndex = 1
    self.m_openTab = {} 
    --132：不稳定智慧商店id
    self.shopCtl = Drequire("game.shop.ShopMallController").new(132)
    self.ui.m_titleTxt:setString(getLang('52045668'))
    self.ui.m_timeTxt:setString(getLang('52045672'))
    self:initItems()
    self:initTittleView()
	return true
end

function UnstableShopView:getDataBack()
    local shopTbl = self.shopCtl:getShopItemInfo()
    self:splitShopData(shopTbl)
end

function UnstableShopView:splitShopData(shopTbl)
    self.m_itemDataArr = {}
    table.sort(shopTbl, function(a,b)
        return atoi(a.m_info.order) < atoi(b.m_info.order)
    end)
    for _,v in pairs(shopTbl) do 
       if not self.m_itemDataArr[v.m_info.groupid] then 
         self.m_itemDataArr[v.m_info.groupid] = {}
       end
       table.insert(self.m_itemDataArr[v.m_info.groupid],v)
    end 
    self:updateTime()
    self:refreshView()
end

function UnstableShopView:refreshView()
    local data = self.m_itemDataArr[self.tabId]
    self.m_data = data
    local v_sz = self.ui.m_pNodeListItem:getContentSize()
    local param = {data = data, viewSize = v_sz}
    local content_node = self.m_contentRoots
	if not content_node then
		content_node = Drequire("game.shop.UnstableShop.UnstableShopLayer"):create(param)
		self.m_contentRoots = content_node
		content_node:setScale(1)
		self.ui.m_pNodeListItem:addChild(content_node)
    else
        content_node:refreshView(param)
	end
end
-- 创建顶部页签list
function UnstableShopView:initTittleView()
    if not self.m_tittleTableView then 
        self.m_tittleTableView = cc.TableView:create(self.ui.m_iconListNode:getContentSize())
        self.m_tittleTableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tittleTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tittleTableView:setDelegate()
        self.m_tittleTableView:registerScriptHandler(function(tab, idx) return self:tittle_cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tittleTableView:registerScriptHandler(function(tab, idx) return self:tittle_tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tittleTableView:registerScriptHandler(function(tab) return self:tittle_numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_iconListNode:addChild(self.m_tittleTableView)
    end 
	self.m_tittleTableView:reloadData()  
end 

function UnstableShopView:tittle_tableCellAtIndex(tabView, idx)
	if (idx >= #self.m_openTab) then return end
    
    local luaIndex  = idx +1 
    local tabId = self.m_openTab[luaIndex]
	local tabInfo = UnstableTabIcon[tabId]
	local cell = tabView:dequeueCell()
	if not cell then
            local function setSelect(index)
                if (index) == self.tabIndex then
                    return 
                end
                local cell =  self.m_tittleTableView:cellAtIndex(self.tabIndex - 1)
                if cell then
                    cell:updateSelect(false) 
                end
                local tabId = self.m_openTab[index]
                self.tabId = tabId
                self.tabIndex = index
                CCSafeNotificationCenter:postNotification("unstableStore_updateTab_index")  
            end
		cell = AllianceStoreIconCell:create(setSelect) --默认为0
	end
	cell:updateView(tabInfo,luaIndex,luaIndex == self.tabIndex )
	return cell
end

function UnstableShopView:tittle_numberOfCellsInTableView(tabView)
	return #self.m_openTab
end

function UnstableShopView:tittle_cellSizeForTable(tabView, idx)
	return 135, 185
end

function UnstableShopView:switchTabView()
    if self.m_contentRoots then
        local data = self.m_itemDataArr[self.tabId]
        local v_sz = self.ui.m_pNodeListItem:getContentSize()
        local param = {data = data, viewSize = v_sz}
        self.m_contentRoots:switchPageData(param)
        self.m_data = data
    end 
end

function UnstableShopView:initItems()
    local itemStr = luaXmlController:getPropByIdGroup("data_config", "unstable_shop", "k1")
    if not string.isNilOrEmpty(itemStr) then
        self.m_itemTbl = string.split(itemStr, ';')
    end
    local tabStr = luaXmlController:getPropByIdGroup("data_config", "unstable_shop", "openTab")
    if not string.isNilOrEmpty(tabStr) then
        self.m_openTab = string.split(tabStr, ';')
        self.tabId = self.m_openTab[1]
    end
    if not CCCommonUtilsForLua:isFunOpenByKey("unstable_atom_mall_skip") then
        self.ui.m_addBtn1:setVisible(false)
        self.ui.m_addBtn2:setVisible(false)
    end
    if self.m_itemTbl then
        utils.resetItemIcon(self.ui.m_itemSpr1,self.m_itemTbl[1])
        utils.resetItemIcon(self.ui.m_itemSpr2,self.m_itemTbl[2])
    end
    self:resetTicketNum()
end

function UnstableShopView:resetTicketNum()
    if self.m_itemTbl then
        local curNum1 = utils.getItemNum(self.m_itemTbl[1])
        self.ui.m_coinNum1:setString('x'..curNum1)
        self.ui.m_addBtn1:setPositionX(self.ui.m_coinNum1:getContentSize().width + 10)

        local curNum2 = utils.getItemNum(self.m_itemTbl[2])
        self.ui.m_coinNum2:setString('x'..curNum2)
        self.ui.m_addBtn2:setPositionX(self.ui.m_coinNum2:getContentSize().width + 10)
    end
end

function UnstableShopView:updateTime()
    local _stamp = GlobalData:call("getTimeStamp")
    self.v_endTime = math.ceil(self.shopCtl:getShopRefreshTime() / 1000) + 3
    if self.v_endTime > _stamp then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function UnstableShopView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        local str = getLang("52661112")..CC_SECTOA(_time)
        self.ui.m_timeTxt:setString(str)
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            self.shopCtl:getSellItem()-- 跨天刷新
        end
    end
end

function UnstableShopView:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onBuyClicked, "on_unstable_shop_buy")
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getDataBack, self.shopCtl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.resetTicketNum, MSG_TOOL_CHANGE)
    registerScriptObserver(self, self.switchTabView, "unstableStore_updateTab_index")
    
    self.shopCtl:getSellItem()
end

function UnstableShopView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self, "on_unstable_shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    unregisterScriptObserver(self, "unstableStore_updateTab_index")
end


function UnstableShopView:onAddClick1()
    local itemId = self.m_itemTbl[1]
    if not string.isNilOrEmpty(itemId) then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
        PopupViewController:addPopupView(view)
    end
end

function UnstableShopView:onAddClick2()
    local itemId = self.m_itemTbl[2]
    if not string.isNilOrEmpty(itemId) then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
        PopupViewController:addPopupView(view)
    end
end 

function UnstableShopView:onBuyClicked( dict )
    local shopId = dict:objectForKey("shopId"):getCString()
    local count = dict:objectForKey("count"):getValue()
    if shopId and count and count > 0 then
        local function confirmBuy(  )
            self.shopCtl:buyShopItem(shopId, count)
        end
        local shopData = table.find(self.m_data, function(cur)
            return cur.m_info.targetId == shopId
        end)
        local itemName = utils.getItemNameByItemId(shopData:getCurrencyId())
        local costNum = count * tonumber(shopData:getItemSellPrice())
        local _tips = getLang("52045671", costNum, itemName)
        YesNoDialog:call("showYesNoFun", _tips, cc.CallFunc:create(confirmBuy),getLang("confirm"), nil, getLang("cancel_btn_label"))
    end
end

function UnstableShopView:onCloseButtonClick()
    self:closeSelf()
end

function UnstableShopView:closeSelf()
    PopupViewController:call("removePopupView", self)
end


-----------------tabIcon cell-----------
function AllianceStoreIconCell:create(params)
    local view = AllianceStoreIconCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NewAStoreIconCell.ccbi",0,nil,true,nil)
    if  view:initView(params) then  return view end 
end 

function AllianceStoreIconCell:initView(params) 
    self.selectFun = params
  
    self:registerTouch()
    return true
end 

function AllianceStoreIconCell:updateView(data,luaIndex,isView)
     
     self.ui.m_beSelectSpr:setVisible(isView)
     self.ui.m_pMarquee2:setString( getLang(data.name) )
     if isView then 
        self.ui.m_pMarquee2:setColor(cc.c3b(218,166,86))
     else 
        self.ui.m_pMarquee2:setColor(cc.c3b(177,176,176))
     end
    

     self.ui.m_iconNode:removeAllChildren()

     local spr = CCLoadSprite:call("createSprite", data.pic)

     self.ui.m_iconNode:addChild(spr)

    self.tableViewIndex = luaIndex
end 


function AllianceStoreIconCell:updateSelect(isView)
    self.ui.m_beSelectSpr:setVisible(isView)
     if isView then 
        self.ui.m_pMarquee2:setColor(cc.c3b(218,166,86))
     else 
        self.ui.m_pMarquee2:setColor(cc.c3b(177,176,176))
     end
end 

function AllianceStoreIconCell:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else 
            return self:onTouchEnded(x, y)  
        end
     end
     self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self:registerScriptTouchHandler(touchHandle)
     self:setTouchEnabled(true)
     self:setSwallowsTouches(false)
end

function AllianceStoreIconCell:onTouchBegan( x,y )
    if  touchInside(self.ui.m_pLayerTouch, x, y) then
        self.touchPos = ccp(x,y)
        return true
    end
    return false 
end 

function AllianceStoreIconCell:onTouchMoved(x, y)

end
   
function AllianceStoreIconCell:onTouchEnded(x, y)
    
    local  dx = math.abs(self.touchPos.x  - x ) 
    local  dy = math.abs(self.touchPos.y  - y ) 

    if dx > 10 or dy > 10 then
        return  
    end

    if self.selectFun then 
        self.selectFun(self.tableViewIndex)
    end 
    self.ui.m_beSelectSpr:setVisible(true)
    self.ui.m_pMarquee2:setColor(cc.c3b(218,166,86))
end
return UnstableShopView