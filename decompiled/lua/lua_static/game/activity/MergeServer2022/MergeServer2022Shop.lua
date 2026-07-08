--合服活动2022 商店
local MergeServer2022Shop = class("MergeServer2022Shop", cc.Layer)
local superCell = Drequire("game.shop.ShopMallCell")
local MergeServer2022ShopCell = class("MergeServer2022ShopCell", superCell)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local MergeServer2022Ctr = require("game.activity.MergeServer2022.MergeServer2022Ctr").getInstance()
function MergeServer2022Shop:ctor(size,mallId)
    CCLoadSprite:call("loadDynamicResourceByName", "57687_face") 
   utils.getExtendClass( "Template_ui" ):create(self,"MergeServer2022ShopNode.ccbi",0,size,false,
    {"onAddClick"})
	self:initView(mallId)
  
end

function MergeServer2022Shop:initView(mallId)
    mallId = mallId or 135
    self.shopCtl = Drequire("game.shop.ShopMallController").new(mallId)
    local pClass = Drequire("utils.arrangeHorrizenCenter")
	self.m_adaptCenterCp = pClass.create(self.ui.m_numRoot,6,640,2)
    self:initTableView()
    
end
function MergeServer2022Shop:refreshItem()
    local infoData =  self.shopCtl:getLastInfoRespData()
    self.itemId = infoData and infoData.goodsArray and infoData.goodsArray[1] and infoData.goodsArray[1].currId or "36002124"
    self.ui.m_juantxt:setString("x"..getToolCount( self.itemId))
    utils.resetItemIcon(self.ui.m_juanSpr,self.itemId)
    self.m_adaptCenterCp:refreshLayout()
end

function MergeServer2022Shop:refreshUI( ... )
    -- body
    local shopTbl = self.shopCtl:getShopItemInfo()
    if  table.isNilOrEmpty( shopTbl ) then
       return
    end
    self:refreshItem()
    self:makeCdTime()
    self.m_data = shopTbl
    local offset = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.m_tableView:setContentOffset(offset)
    end   
  
end
function MergeServer2022Shop:makeCdTime(  )
	local et = ActivityController.getInstance():getActRangeTime(MergeServer2022Ctr.actId)
    if et and et  > 0 then
		et = et - GlobalDataCtr.timeZone*60*60
		utils.attachCDForLabel( self.ui.m_lbTime, et,nil,nil,nil,'681942' )
    end
end
function MergeServer2022Shop:onAddClick()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView") 
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self.itemId))
end


function MergeServer2022Shop:onBuyClicked( dict )
    local shopId = dict:objectForKey("shopId"):getCString()
    local count = dict:objectForKey("count"):getValue()
    if shopId and count and count > 0 then
		self.shopCtl:buyShopItem(shopId, count)
	end
end

function MergeServer2022Shop:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_nodeContent:removeAllChildren()
    local size = self.ui.m_nodeContent:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_nodeContent:addChild(self.m_tableView)
end

function MergeServer2022Shop:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = MergeServer2022ShopCell:create() 
    end
    cell:refreshCell(curShopData[luaIdx], idx)
    return cell
end

function MergeServer2022Shop:numberOfCellsInTableView()
    local shopItemList = self.m_data
    return shopItemList and math.ceil(#shopItemList / 2) or 2
end

function MergeServer2022Shop:numberOfGridsInCell()
    return 2
end

function MergeServer2022Shop:gridSizeForTable()
    return 320, 218
end

function MergeServer2022Shop:onEnter()
   
    registerScriptObserver(self, self.onBuyClicked, "on_MergeServer2022Shop_buy")
    registerScriptObserver(self, self.refreshUI, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.refreshUI, self.shopCtl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.refreshItem, MSG_TOOL_CHANGE)
    self.shopCtl:getSellItem()
end

function MergeServer2022Shop:onExit()
    unregisterScriptObserver(self, "on_MergeServer2022Shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end


---MergeServer2022ShopCell-------


function MergeServer2022ShopCell:create()
    return MergeServer2022ShopCell:new()
end

function MergeServer2022ShopCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"RacingExchangeStoreCell.ccbi",0,nil,true,
    {"onBuyButtonClick"})
    self.messagePosted = 'on_MergeServer2022Shop_buy'
    self.ui.m_numNode:setPositionY(-30)
end

function MergeServer2022ShopCell:showOther()
    local info = self.m_info.m_info
    local itemNumTxt = table.concat({'x',atoi(info.itemNum)})
    self.ui.m_itemNum:setString(itemNumTxt)
    self.ui.m_desLabel:setVisible(false)
end
return MergeServer2022Shop