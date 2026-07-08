local TradeCaravanExplainView = class("TradeCaravanExplainView", PopupBaseView)

function TradeCaravanExplainView:create() 
    local view = TradeCaravanExplainView.new()
    Drequire("game.TradeCaravan.TradeCaravanExplainView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function TradeCaravanExplainView:initView()
    self.ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()
    return true
end

function TradeCaravanExplainView:onEnter()
    self:onLeftClick()
end

function TradeCaravanExplainView:onExit()
    
end

function TradeCaravanExplainView:switchGroup(showIndex)
    if self.m_curShowIndex ~= nil and self.m_curShowIndex == showIndex then 
        return
    end
      
    self.m_curShowIndex = showIndex
   
    self.ui.m_btnLeft:setEnabled(self.m_curShowIndex == 2)
    self.ui.m_btnRight:setEnabled(self.m_curShowIndex == 1)

    self.ui.m_node1:setVisible(self.m_curShowIndex == 1)
    self.ui.m_node2:setVisible(self.m_curShowIndex == 2)

    if showIndex == 1 then
        self.ui.m_lbRight:setColor(cc.c3b(166, 171, 176))
        self.ui.m_lbLeft:setColor(cc.c3b(251, 235, 187))
        self:initNode1()
    else
        self.ui.m_lbLeft:setColor(cc.c3b(166, 171, 176))
        self.ui.m_lbRight:setColor(cc.c3b(251, 235, 187))
        self:initNode2()
    end
end

function TradeCaravanExplainView:initNode1()
    if self.m_array then
        return
    end
    local array = self.ctrl:getFaqK1()
    self.m_array = {}
    for index, value in ipairs(array) do
        local temp = string.split(value, ";")
        table.insert(self.m_array, temp)
    end
    
    local scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_node1:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
	scrollView:setBounceable(false)
    self.ui.m_node1:addChild(scrollView)

    local height = 0
    local width = 0
    for i=#self.m_array, 1, -1 do
        local cell = Drequire("game.TradeCaravan.TradeCaravanExplainCell"):create(self.m_array[i])
        local size = cell:getCellSize()
        cell:setPositionY(height)
        scrollView:addChild(cell)
        height = height + size.height
        width = size.width
    end
    scrollView:setContentSize(cc.size(width, height))
    scrollView:setContentOffset(ccp(0, viewSize.height - height))
end

function TradeCaravanExplainView:initNode2()
    if self.m_probArray then
        return
    end
    self.m_probArray = self.ctrl:getCaravanRefreshInfo()
    local texture_config = self.ctrl:getCaravanTextureConfig()
    for i=1,4 do
        local config = texture_config[i]
        self.ui["m_spIcon"..i]:setSpriteFrame(CCLoadSprite:call("getSF", config.icon))
    end
    self.ui:setTableViewDataSource("m_tableView", self.m_probArray)

    self.ui.m_lbRefreshTime:setString(getLang("53109978", self.ctrl:getSetConfigByName("convoy_cart_refresh_same").k1))
end

function TradeCaravanExplainView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function TradeCaravanExplainView:onTouchMoved(x, y)
end

function TradeCaravanExplainView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function TradeCaravanExplainView:onLeftClick()
    self:switchGroup(1)
end

function TradeCaravanExplainView:onRightClick()
    self:switchGroup(2)
end

function TradeCaravanExplainView:onClickClose()
	self:call("closeSelf")
end

function TradeCaravanExplainView:cellSizeForTable(tab, idx)
    return 526, 60
end

return TradeCaravanExplainView