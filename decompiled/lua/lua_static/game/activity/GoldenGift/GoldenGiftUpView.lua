-- @Author:fenghaibin 
-- @Date: 2021-05-26
-- @Description: 金币献宝活动 升级奖池

local GoldenGiftUpView = class("GoldenGiftUpView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function GoldenGiftUpView:ctor(param)
    utils.getExtendClass( "Template_ui" ):create(self,"GoldenGiftUpView.ccbi",0,nil,true,
    {'onCloseButtonClick','onClickBuy'})
    self:initView(param)
end

function GoldenGiftUpView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.GoldenGift.GoldenGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function GoldenGiftUpView:initView(param)
    self.m_data = param
    self:registerTouchFuncs()
    self:initTableView()
    self:initStaticTxt()
    self:refreshData(param)
	return true
end

function GoldenGiftUpView:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_titleTxt,getLang('9461648') },
		{self.ui.m_headTxt,getLang('9461650') },
        {self.ui.m_headTxt1,getLang('9461649') },
        {self.ui.m_desTxt1,getLang('9461661') },
        {self.ui.m_desTxt2,getLang('9461662') },
        {self.ui.m_desTxt3,getLang('9461663', self:getMgrIns():getCurDataMem('payRefresh')) },
        {self.ui.m_btnTxt,getLang('9461648') },
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
end

function GoldenGiftUpView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable1", 
		"game.activity.GoldenGift.GoldenGiftUpNode", 
		cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 
		5, "GoldenGiftUpNode")
    TableViewSmoker:createView(self.ui, 
		"m_contentTable2", 
		"game.activity.GoldenGift.GoldenGiftUpNode", 
		cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 
		5, "GoldenGiftUpNode")
end

function GoldenGiftUpView:refreshData(param)
    local generalInfo = {}
    for k,v in ipairs(param.generalItemTbl) do
        table.insert(generalInfo, {
            rwdTbl = self:getMgrIns():getRewards(v),
            general = true,
        })
    end
    self:sortTableByRare(generalInfo)

    local highInfo = {}
    for k,v in ipairs(param.highItemTbl) do
        table.insert(highInfo, {
            rwdTbl = self:getMgrIns():getRewards(v),
            general = false,
        })
    end
    self:sortTableByRare(highInfo)

    self.m_generalInfo = generalInfo
    self.m_highInfo = highInfo
    self:refreshView()
end

function GoldenGiftUpView:sortTableByRare(infoList)
    local rareItem = self:getMgrIns():getCurDataMem('rareItem')
    table.sort(infoList, function(a, b)
        local isARare = string.find(rareItem, a.rwdTbl.id)
        local isBRare = string.find(rareItem, b.rwdTbl.id)
        if not isARare or not isBRare then
            return atoi(isARare) > atoi(isBRare)
        else
            return atoi(a.rwdTbl.id) < atoi(b.rwdTbl.id)
        end
    end)
end

function GoldenGiftUpView:refreshView()
    local exchangeId = self:getMgrIns():getCurDataMem('exchangeId')
    local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(exchangeId)
    if table.isNilOrEmpty(exchangeData) then
        self.ui.m_btnBuy:setEnabled(false)
        self.ui.m_priceNode:setVisible(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, getLang('9461651')) --9461651=已购买
    else
        local newPrice = LuaController:call("getDollarString", exchangeData.dollar, exchangeData.product_id)
        self.ui.m_newPriceLabel:setString(newPrice)
    end
    if self.m_hadInit and self.m_exchangeData ~= exchangeData then
        self.m_hadBuyUpgrade = true
    end
    self.m_hadInit = true
    self.m_exchangeData = exchangeData

    self:setTableViewDataSource("m_contentTable2", self.m_generalInfo)
    self:setTableViewDataSource("m_contentTable1", self.m_highInfo)
end

function GoldenGiftUpView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function GoldenGiftUpView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function GoldenGiftUpView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchBg, x, y) then
        self.touchType = 1
    end
    return true
end

function GoldenGiftUpView:onTouchMoved(x, y)
end

function GoldenGiftUpView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchBg, x, y)==false then
        self:closeSelf()
    end
end

function GoldenGiftUpView:onCloseButtonClick()
    self:closeSelf()
end

function GoldenGiftUpView:onClickBuy()
	if not table.isNilOrEmpty(self.m_exchangeData) then
		LiBaoController.getInstance():callPayment(self.m_exchangeData.id)
	end
end

function GoldenGiftUpView:onEnter()
    registerScriptObserver(self, self.onPayFinished, GOLDEXCHANGE_LIST_CHANGE)
end

function GoldenGiftUpView:onExit()
    unregisterScriptObserver(self, GOLDEXCHANGE_LIST_CHANGE)
end

function GoldenGiftUpView:onPayFinished()
    self:refreshView()
end

function GoldenGiftUpView:onCleanup()
    if self.m_hadBuyUpgrade and self.m_data.callbackFun then
        self.m_data.callbackFun()
    end
end

return GoldenGiftUpView