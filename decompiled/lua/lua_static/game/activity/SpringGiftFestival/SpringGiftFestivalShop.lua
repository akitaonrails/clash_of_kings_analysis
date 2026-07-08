-- @Author:fenghaibin 
-- @Date: 2021-01-11
-- @Description: COK年货节 商店
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local SpringGiftFestivalShop = class("SpringGiftFestivalShop", cc.Layer)

local NODE_NUM = 3
function SpringGiftFestivalShop:ctor(params)
	local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"SpringGiftFestivalShop.ccbi",0,viewSize,true,
    {'onClickBtnFaq'})
    self:initView(params)
end

function SpringGiftFestivalShop:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.SpringGiftFestival.SpringGiftFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SpringGiftFestivalShop:initView(params)
    self.shopCtl = Drequire("game.shop.ShopMallController").new(121)
    self.m_data = params.data
    self:getMgrIns():getRefreshViewEvent():add(self.updateView,self)
    self:initTableView()
end

function SpringGiftFestivalShop:onEnter()
    registerScriptObserver(self, self.onBuyClicked, "on_spring_gift_festival_shop_buy")
    registerScriptObserver(self, self.updateView, self.shopCtl.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.updateView, self.shopCtl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.refreshCount, MSG_TOOL_CHANGE)
    self.shopCtl:getSellItem()
end

function SpringGiftFestivalShop:onExit()
    unregisterScriptObserver(self, "on_spring_gift_festival_shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function SpringGiftFestivalShop:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.updateView,self)
end

function SpringGiftFestivalShop:updateView(tbl)
    local shopTbl = self.shopCtl:getShopItemInfo()
    local allRowData = {}
    if not table.isNilOrEmpty( shopTbl ) then
        local tmpSaveTbl1 = {}
        local tmpSaveTbl2 = {}
        for _,v in ipairs(shopTbl) do
            if v.m_info.alreadyBuyTimes ~= v.m_info.buyTimes then
                table.insert(tmpSaveTbl1, v)
            else
                table.insert(tmpSaveTbl2, v)
            end
        end
        table.append(tmpSaveTbl1, tmpSaveTbl2)
        shopTbl = tmpSaveTbl1
        self.m_currency = shopTbl[1].m_info.currId
        local rowCount = math.ceil(#shopTbl / NODE_NUM)
        for i = 1, rowCount do
            local startIdx = (i - 1) * NODE_NUM + 1
            local endIdx = i * NODE_NUM
            endIdx = endIdx > #shopTbl and #shopTbl or endIdx
            local rowData = table.sub(shopTbl, startIdx, endIdx)
            table.insert(allRowData, rowData)
        end
        local offset = self.ui.m_contentTable:getContentOffset()
        self:setTableViewDataSource("m_contentTable", allRowData)
        if not self.m_hadInit then
            self.m_hadInit = true
        else
            self.ui.m_contentTable:setContentOffset(offset)
        end
    end
    self:refreshCount()
end

function SpringGiftFestivalShop:refreshCount()
    if self.m_currency then
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_currency))
        local count = tinfo and tinfo:call("getCNT") or 0
        self.ui.m_countNum:setString(count)
    end
end

function SpringGiftFestivalShop:onSwitch3Click()
    self:toggleIdx(3)
end

function SpringGiftFestivalShop:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.SpringGiftFestival.SpringGiftFestivalShopCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "SpringGiftFestivalShopCell")
end

function SpringGiftFestivalShop:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function SpringGiftFestivalShop:onBuyClicked( dict )
    local shopId = dict:objectForKey("shopId"):getCString()
    local count = dict:objectForKey("count"):getValue()
    if shopId and count and count > 0 then
		self.shopCtl:buyShopItem(shopId, count)
	end
end

return SpringGiftFestivalShop