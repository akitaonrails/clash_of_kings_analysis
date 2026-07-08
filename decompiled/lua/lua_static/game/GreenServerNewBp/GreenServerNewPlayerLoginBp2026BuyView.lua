local GreenServerNewPlayerLoginBp2026BuyView = class("GreenServerNewPlayerLoginBp2026BuyView", PopupBaseView)

function GreenServerNewPlayerLoginBp2026BuyView:create() 
    local view = GreenServerNewPlayerLoginBp2026BuyView.new()
    Drequire("game.anniversary11.FestivalSignIn.FestivalSignInBuyView_ui"):create(view, 1)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function GreenServerNewPlayerLoginBp2026BuyView:initView()
    self.ctrl = require("game.GreenServerNewBp.GreenServerNewPlayerLoginBp2026Controller").getInstance()
    self.m_data = self.ctrl.m_activityData
    self.m_array = {}

    local func = function()
        self:onCloseBtnClick(  )
    end
    local size =    self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66), func)

    self.m_payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pNodePay2 ,hideNodeName = "m_pNodePay2",parent = self.ui})

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    self:initNode()

    local map = {}
    local array = self.m_data.rewards
    for index, value in ipairs(array) do
        local payReward = value.payReward
        local rwd = GlobalData:call("getCachedRewardData", payReward)
        local rwdData = arrayToLuaTable(rwd)
        for i2, v2 in ipairs(rwdData) do
            if not map[v2.value.id] then
                map[v2.value.id] = v2
            else
                map[v2.value.id].value.num = map[v2.value.id].value.num + v2.value.num
            end
        end
    end
    self.m_array = {}
    for index, value in pairs(map) do
        table.insert(self.m_array, value)
    end
    self.m_tableView:reloadData()

    self.ui.m_titleLabel:setString(getLang("53119948"))
    self.ui.m_lbDes:setString(getLang("53119949"))
    self.ui.m_lbTitle2:setString(getLang("52630106"))

    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(self.m_data.exchangeId)
    local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
    -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn1Cell, newPrice)
    self.ui.m_labelPrice:setString(newPrice)
    if self.m_payButton then 
        self.m_payButton:setString( math.ceil(tonumber(itemData.dollar or 0)))
    end 
    
    return true
end

function GreenServerNewPlayerLoginBp2026BuyView:initNode()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
    self.ui.m_listNode:addChild(self.m_tableView)
end

function GreenServerNewPlayerLoginBp2026BuyView:onEnter()
    
end

function GreenServerNewPlayerLoginBp2026BuyView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function GreenServerNewPlayerLoginBp2026BuyView:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function GreenServerNewPlayerLoginBp2026BuyView:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onCloseBtnClick()
end

function GreenServerNewPlayerLoginBp2026BuyView:onCloseBtnClick(  )
	self:call("closeSelf")
end

function GreenServerNewPlayerLoginBp2026BuyView:onBuyClick()
    LiBaoController.getInstance():callPayment(self.m_data.exchangeId)
    self:call("closeSelf")
end

function GreenServerNewPlayerLoginBp2026BuyView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_array then return end
    
    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        cell:setAnchorPoint(ccp(0.5, 0.5))
    end
    cell:refreshCell(self.m_array[luaIdx])
	return cell
end

function GreenServerNewPlayerLoginBp2026BuyView:numberOfCellsInTableView()
    return math.ceil(#self.m_array / 6)
end

function GreenServerNewPlayerLoginBp2026BuyView:numberOfGridsInCell()
    return 6
end

function GreenServerNewPlayerLoginBp2026BuyView:gridSizeForTable()
    return 86, 94
end

return GreenServerNewPlayerLoginBp2026BuyView
