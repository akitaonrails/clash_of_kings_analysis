-- @Author:fenghaibin 
-- @Date: 2022-02-14
-- @Description: 砸金币活动 礼包页
local SmashGoldCoinsLibao = class("SmashGoldCoinsLibao", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function SmashGoldCoinsLibao:ctor(params)
    local viewSize = params.viewSize
    CCLoadSprite:call("loadDynamicResourceByName", "FlopGift_face")
    utils.getExtendClass( "Template_ui" ):create(self,"SmashGoldCoinsLibao.ccbi",0,viewSize,true,
    {'onCloseButtonClick'})
    self:initView(params)
    self:registerTouchFuncs()
end

function SmashGoldCoinsLibao:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SmashGoldCoins.SmashGoldCoinsMgr").getInstance()
    end
    return self.m_mgrIns
end

function SmashGoldCoinsLibao:initView(params)
    if table.isNilOrEmpty(params) then
        return
    end

    local size =    self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))
    
    self.ui.m_titleTxt:setString(getLang('52511225'))
    self.m_data = params
    self:initTableView()
    self:updateView(params)
end

function SmashGoldCoinsLibao:updateView(data)
    self:setTableViewDataSource("m_contentTable", data)
end

function SmashGoldCoinsLibao:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.SmashGoldCoins.SmashGoldCoinsLibaoCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        6, "SmashGoldCoinsLibaoCell")
end

function SmashGoldCoinsLibao:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function SmashGoldCoinsLibao:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end
    return true
end

function SmashGoldCoinsLibao:onTouchMoved(x, y)
end

function SmashGoldCoinsLibao:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end

function SmashGoldCoinsLibao:onCloseButtonClick()
    self:closeSelf()
end

function SmashGoldCoinsLibao:closeSelf()
    PopupViewController:call("removePopupView", self)
end

return SmashGoldCoinsLibao