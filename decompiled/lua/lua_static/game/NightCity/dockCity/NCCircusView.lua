--永夜马戏团主界面
local NCCircusView = class('NCCircusView', PopupBaseView)
local NCCircusShopCell = class("NCCircusShopCell",  cc.TableViewCell)
local Utils = Drequire('game.formationTrain.utils.Utils')
local NCCircusCtl = require('game.NightCity.dockCity.NCCircusCtl').getInstance()

function NCCircusView:create()
    local view = NCCircusView.new()
    
    local winSize =  GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.NightCity.dockCity.NCCircusView_ui"
	GlobalDataCtr.LoadLayerByCokPayment(path,view,0,winSize,66,"m_RootNode")
    UiCompoentControoller.layer:setBullionPaymentTittleView(true)
    --Drequire("game.NightCity.dockCity.NCCircusView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function NCCircusView:onCleanup()
    UiCompoentControoller.layer:setBullionPaymentTittleView(false)
end 
function NCCircusView:initView()
    self:setLibao()
    self:setNpc()
    self.curIdx = 1
    self:initTableView()
    NCCircusCtl:reqData()
    return true
end
function NCCircusView:setLibao()
    local libaoIds  = {}
    local libaoData = NCCircusCtl:getLibao()
    if not table.isNilOrEmpty(libaoData) then
        for i,v in ipairs(libaoData) do
            table.insert(libaoIds,v.id)
        end
    end
    self.ui.m_nodeLibao:setVisible( not table.isNilOrEmpty(libaoData))
    if not table.isNilOrEmpty(libaoIds) then
        self.libaoPart = self:getLibaoPart(libaoIds)
        self.ui.m_nodeLibao:removeAllChildren()
        self.ui.m_nodeLibao:addChild(self.libaoPart)
        local libaoPartSize = self.libaoPart:getContentSize()
        local clipSize = self.ui.m_nodeLibao:getContentSize()
        self.libaoPart:setPositionY(clipSize.height - libaoPartSize.height + 180)
    end
    self:refreshSpine()
end
function NCCircusView:setNpc()
    local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","NCCircus_config", "k1")
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","NCCircus_config", "k2")
    local dialogs = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","NCCircus_config", "k3")
    dialogs = string.split(dialogs,";")
    self.ui.m_sprNPC:setSpriteFrame(CCLoadSprite:call("getSF", pic .. ".png"))
    local idx = math.random(1,#dialogs)
    self.ui.m_lbNPCDialog:setString(getLang(dialogs[idx]))
    self.ui.m_lbNPCName:setString(getLang(name))
end
function NCCircusView:refreshUI()
    --道具等部分
    local data =  NCCircusCtl.data
    self.ui.m_lbLeftTimes:setString(getLang("113070",data.curNum,data.refreshLimit))
    utils.attachCDForLabel( self.ui.m_lbTime, tonumber(data.nextRefreshTime)/1000,nil,nil,nil,"52237596")
    self.ui.m_lbCost:setString(data.refreshCurrNum)
    NCCircusCtl:setMoneyIcon(data.refreshCurrType,data.refreshCurrId,self.ui.m_refreshMoney,30)
    self:setShopMoneyNode()
    self:refreshShop()
    self.ui.m_btnRefresh:setEnabled(tonumber(data.curNum) < tonumber(data.refreshLimit))
end

function NCCircusView:getLibaoPart( libaoIds )
	local tl = Drequire("game.NightCity.dockCity.NCCircusLibaoNode"):create(libaoIds,self)
   
	return tl
end
function NCCircusView:refreshSpine(isPayFinish)
 
    local libaodata = NCCircusCtl:getLibao()
    local aniname = ""
   -- aniname = "2_open"
    if table.isNilOrEmpty(libaodata) and not isPayFinish then
        aniname = "1_static"
        self.ui.m_nodeLibao:setVisible(false)
    elseif  NCCircusCtl:isHaveNewLibao(true) then
        aniname = "2_open"
    end
    self.ui.m_sprSpine:setVisible(table.isNilOrEmpty(libaodata) and isPayFinish)
    
    if  aniname == "" then
        return
    end
   
    if not self.spine then
        local Utils = Drequire('game.formationTrain.utils.Utils')
        local ani = Utils.createSpine( "NCCircus_spine","")
        if ani then
            self.ui.m_nodeSpine:addChild(ani)
            self.spine = ani
            local function animationCallBack( event )
                if event.type == "complete" and event.animation == "2_open" then
                   self.libaoPart:setSomeUIVisible(true)
                   self.spine:setVisible(false)
                end
            end   
            ani:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
        end
    end
    
    if aniname == "2_open" then
        self.libaoPart:setSomeUIVisible(false)
       
    end
    if self.spine then
       self.spine:setVisible(true)
       self.spine:setAnimation(0, aniname, false) 
    end

end

function NCCircusView:refreshShop(idx)
    
    if idx then
        if idx ==  self.curIdx then return end
        self:setShopSelect(self.curIdx,false)
        
        self.curIdx = idx
    end
    self:setShopSelect(self.curIdx,true)
    local offset = self.m_tableView:getContentOffset()
  
    if self.m_tableView then
        self.m_tableView:reloadData()
    end
    if offset.y <= 0 then
        self.m_tableView:setContentOffset(cc.p(0,offset.y))
    end
    local shopData = self:getShopData()
    local selectGood = shopData[ self.curIdx]
    self.ui.m_btnBuy:setEnabled(not NCCircusCtl:getIsGoodsSelOut(selectGood))
    
end
function NCCircusView:getItemCount(itemId)
    local _,info1 = utils.getItemNameByItemId(itemId)
    return info1 and info1:call("getCNT") or 0
end
function NCCircusView:initTableView( )
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.curIdx = 1
end
function NCCircusView:setShopSelect(idx,isSelect)
    local goodsArray = self:getShopData()
    local goods = goodsArray[idx]
    if goods then
        goods.isSelect = isSelect
    end
end
function NCCircusView:getShopData()
    return NCCircusCtl.data.goodsArray
end
function NCCircusView:setShopMoneyNode()
    self.ui.m_nodeMoney:removeAllChildren()
    local goodsArray = self:getShopData()
    local data =  NCCircusCtl.data
    local moneyData = {{type = data.refreshCurrType,itemId = data.refreshCurrId,num = NCCircusCtl:getHaveMoney(data.refreshCurrType,data.refreshCurrId)}}
    local money = {}
    money[data.refreshCurrId] = 1
    for i,v in ipairs(goodsArray) do
        if not money[v.currId] then
            money[v.currId] = 1
           table.insert(moneyData,{type = v.currType,itemId = v.currId,num = NCCircusCtl:getHaveMoney(v.currType,v.currId)})
        end
    end
    local function createMoney(data)
        local node = cc.Node:create()
        NCCircusCtl:setMoneyIcon(data.type,data.itemId,node,30)
        local numLb = cc.Label:createWithSystemFont(data.num, "Helvetica", 16) 
        numLb:setColor(cc.c3b(122, 134, 166))
        numLb:setAnchorPoint(cc.p(0, 0.5))
        node:addChild(numLb)
        numLb:setPositionX(20)
        return node,numLb:getContentSize().width + 35
    end
    local x = 0
    for i,v in ipairs(moneyData) do
        local node,width = createMoney(v)
        self.ui.m_nodeMoney:addChild(node)
        x = x - width
        node:setPositionX(x)
    end
end

function NCCircusView:onPaySuccess()
    self:refreshSpine(true)
    self:setShopMoneyNode()
end
function NCCircusView:gridAtIndex(tab, idx)
    local shopData = self:getShopData()
    if table.isNilOrEmpty(shopData) then
        return
    end
    local luaIdx = idx + 1
    
    if luaIdx > #shopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = NCCircusShopCell:create() 
    end
   
    cell:refreshCell(shopData[luaIdx], luaIdx)
    return cell
end

function NCCircusView:numberOfCellsInTableView()
    
    local shopData = self:getShopData()
    if table.isNilOrEmpty(shopData) then
        return 0
    end
    return shopData and math.ceil(#shopData / 5) 
end

function NCCircusView:numberOfGridsInCell()
    return 5
end

function NCCircusView:gridSizeForTable()
    return 90, 105
end
function NCCircusView:onClickBtnRefresh()
    local data = NCCircusCtl.data
    if NCCircusCtl:isCostEnough(data.refreshCurrType,data.refreshCurrId,data.refreshCurrNum) then
      self.ui.m_btnRefresh:setEnabled(false)
      NCCircusCtl:reqRefresh()
    end
end

function NCCircusView:onClickBtnBuy()
   local shopData = self:getShopData()
   if table.isNilOrEmpty(shopData) then
    return
end
   local goods = shopData[self.curIdx]
   local price = NCCircusCtl:getPrice(goods)
   if NCCircusCtl:isCostEnough(goods.currType,goods.currId,price) then
      self.ui.m_btnBuy:setEnabled(false)
      NCCircusCtl:reqBuy(goods.uuid,self.curIdx)
   end
end
function NCCircusView:onEnter()
    self:setTitleName(getLang("52237594"))
    self.ui.m_titleTxt:setString(getLang("52237594"))
    NCCircusCtl:getEvent('msg_NCCircusShopCell_touch'):add(self.refreshShop,self)
    NCCircusCtl:getEvent('NCCircusCtl_refresh'):add(self.refreshUI,self)
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():add(self.onPaySuccess,self)
end

function NCCircusView:onExit()
    NCCircusCtl:getEvent('msg_NCCircusShopCell_touch'):remove(self.refreshShop,self)
    NCCircusCtl:getEvent('NCCircusCtl_refresh'):remove(self.refreshUI,self)
    LiBaoController.getInstance():getLibaoPayedOkViewEvent():remove(self.onPaySuccess,self)
    self:setShopSelect(self.curIdx,false)
end
----------------------------
function NCCircusShopCell:create()
    return NCCircusShopCell:new()
end
function NCCircusShopCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"NCCircusShopCell.ccbi",0,nil,true,
    {})
    self:registerTouch()
end
function NCCircusShopCell:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
		end
     end
     self.ui.m_layerTouch:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self.ui.m_layerTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_layerTouch:setTouchEnabled(true)
     self.ui.m_layerTouch:setSwallowsTouches(false)
end
function NCCircusShopCell:onTouchBegan( x,y )
    if  self.ui.m_layerTouch:isVisible(true) and touchInside( self.ui.m_layerTouch, x, y) then
      
        NCCircusCtl:getEvent('msg_NCCircusShopCell_touch'):emit( self.idx)
		return true
    end
    return false

end
function NCCircusShopCell:refreshCell(info,idx)
      --选中框
    self.ui.m_sprSelect:setVisible(info.isSelect == true)
    self.idx = idx
    self.ui.m_nodeItem:removeAllChildren()
	LibaoCommonFunc.createItemInfoShow({type = 0,itemId = info.itemId }, self.ui.m_nodeItem, 76, nil, nil, nil, true)
    --self.ui.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.ui.m_itemNum:setString("x"..info.itemNum)
    local discount = tonumber(info.discount or 100)
    self.ui.m_lbDiscount:setString(info.discount.."%")
    self.ui.m_nodeDiscount:setVisible( discount ~= 100 )
    local color = discount ~= 100 and ccc3(255,0,0) or ccc3(173,191,251)
    self.ui.m_lbPrice:setColor(color)
    --是否售罄
    local isSellOut = NCCircusCtl:getIsGoodsSelOut(info)
    self.ui.m_nodePrice:setVisible(not isSellOut)
    self.ui.m_lbSellOut:setVisible(isSellOut)
    self.ui.m_lbSellOut:setString(getLang("52237599"))
    self.ui.m_lbPrice:setVisible(not isSellOut)
    self.ui.m_sprPrice:setVisible(not isSellOut)
    --价格
    self.ui.m_lbPrice:setString(NCCircusCtl:getPrice(info))
    local iconName = ""
    if info.currType == "1" then
        iconName = "ui_gold.png"
    elseif info.currType == "3" then
        iconName = CCCommonUtilsForLua:call("getIcon", info.currId)
    end
    
    self.ui.m_sprPrice:setSpriteFrame(CCLoadSprite:call("getSF", iconName))
    CCCommonUtilsForLua:call("setSpriteMaxSize",  self.ui.m_sprPrice, 25, true)
    self:setGray( self.ui.m_nodeItem,isSellOut)
end
function NCCircusShopCell:setGray( node,isGray )
    -- body
      local spritebg =node:getChildByTag(GOODS_BG_TAG)
      local spriteicon =node:getChildByTag(GOODS_ICON_TAG)
      if spritebg then
         CCCommonUtilsForLua:call("setSpriteGray", spritebg, isGray)
      end

      if spriteicon then
          CCCommonUtilsForLua:call("setSpriteGray", spriteicon, isGray)
      end
end
return NCCircusView
