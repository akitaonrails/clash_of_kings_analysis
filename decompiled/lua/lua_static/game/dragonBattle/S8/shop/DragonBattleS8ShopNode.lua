-- 巨龙s8商店 DragonBattleS8ShopNode

local RacingExchangeStoreNode = Drequire("game.tournament.RacingExchangeStoreNode")
local DragonBattleS8ShopImpl = class("DragonBattleS8ShopImpl", RacingExchangeStoreNode)
local DragonBattleS8ShopCell = Drequire("game.dragonBattle.S8.shop.DragonBattleS8ShopCell")

local DragonBattleS8ShopNode = class("DragonBattleS8ShopNode", cc.Layer)
DragonBattleS8ShopNode.CellClass = DragonBattleS8ShopCell

function DragonBattleS8ShopNode:create(size, tab)
    local node = DragonBattleS8ShopNode.new()
    Drequire("game.dragonBattle.S8.shop.DragonBattleS8ShopNode_ui"):create(node, 0, size)
    if node:initNode(tab) then
        return node
    end
end

function DragonBattleS8ShopNode:initNode(tab)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
    
    self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
    self.m_tab = tab
    self.m_shopMgrIns = self:getShopMgrIns()
    registerTouchHandler(self)

    local size = self.ui.m_content:getContentSize()
    local shopNode = DragonBattleS8ShopImpl:create(size, self.m_shopMgrIns, self:getCellClass(), self.m_tab)
    shopNode:setParentView(self)
    self.ui.m_content:addChild(shopNode,-1)
    self.ui.m_shopNode = shopNode
    shopNode.m_parentIns = self

    self.ui.m_addBtn:addHandleOfControlEvent(handler(self,self.onAddClick), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    local pClass = Drequire("utils.arrangeHorrizenCenter")
	self.m_adaptCenterCp = pClass.create(self.ui.m_numRoot, 6, 640, 2)

    self.ui.m_juanSpr:setVisible( false )
    self.ui.m_addBtn:setVisible( false )
    self:trySetIconAndNum()
    
    return true
end

function DragonBattleS8ShopNode:onEnter()
    if self.m_tab == 1 then
        self.m_shopMgrIns:getSellItem(119)
    else
        self.m_shopMgrIns:getSellItem(120)
    end
    registerScriptObserver(self, self.refreshCurrence, MSG_TOOL_CHANGE)
end

function DragonBattleS8ShopNode:onExit()
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function DragonBattleS8ShopNode:getShopMgrIns()
    return require("game.dragonBattle.S8.shop.DragonBattleS8ShopController").getInstance()
end

function DragonBattleS8ShopNode:getCellClass()
    return nil
end

function DragonBattleS8ShopNode:trySetIconAndNum()
    local function callback()
        self.m_retryCnt = (self.m_retryCnt or 0) + 1
        local shopIns = self.ui.m_shopNode:getShopCtrl()
        local t_icon = shopIns:getCurrenceIcon(self.m_tab)
        local t_count = shopIns:getCurrenceCount(self.m_tab)

        if t_icon and t_count then
            self.ui.m_juanSpr:setVisible( true )
            self.ui.m_addBtn:setVisible( true )
            self:setCurrencyIcon()
            self:refreshCurrence()
        elseif self.m_retryCnt < 3 then
            self:trySetIconAndNum()
        end
    end

    self:runAction(utils.getDelayAction(0.2, callback))
end

function DragonBattleS8ShopNode:setCurrencyIcon()
	local currId = self.ui.m_shopNode:getShopCtrl():getCurrenceIcon(self.m_tab)
	utils.resetItemIcon(self.ui.m_juanSpr,currId)
end

function DragonBattleS8ShopNode:onHelpClick()
	
end

function DragonBattleS8ShopNode:onAddClick()
    if self.m_tab == 1 then
        -- self.ui.m_shopNode:getShopCtrl():showItemGetMethodView(self.m_tab)
        self.dbs11Ctrl:openDragonBattleCommonInfoView("115885","52525660")
    else
        self.dbs11Ctrl:openDragonBattleCommonInfoView("115885","10200670")
    end
end

function DragonBattleS8ShopNode:onCleanup()
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function DragonBattleS8ShopNode:refreshCurrence()
	local t_count = self.ui.m_shopNode:getShopCtrl():getCurrenceCount(self.m_tab)
	self.ui.m_juantxt:setString('x' .. CC_CMDITOA(t_count))
	self.m_adaptCenterCp:refreshLayout()
end

function DragonBattleS8ShopNode:checkBuyCondition()
    local price = tonumber(self.m_specialInfo:getItemSellPrice())
    local count = self:getNowHave()
    return count >= price
end

function DragonBattleS8ShopNode:getNowHave()
    return self.m_shopMgrIns:getCurrenceCount(self.m_tab)
end


--[[
    DragonBattleS8ShopImpl
    商店列表部分
]]
function DragonBattleS8ShopImpl:create(viewSize, mgrIns, tCellCls, tab)
    DragonBattleS8ShopImpl.s_mgrIns = mgrIns
    DragonBattleS8ShopImpl.s_cellClass = tCellCls
    DragonBattleS8ShopImpl.tab = tab
    local node = DragonBattleS8ShopImpl.new(viewSize)
    if node:initNode() then
    	return node 
    end
end

function DragonBattleS8ShopImpl:setParentView(parentView)
    self.m_parentView = parentView
end

function DragonBattleS8ShopImpl:getShopCtrl()
	local tIns = self.m_curIns
	if not tIns then
		tIns = DragonBattleS8ShopImpl.s_mgrIns
		self.m_curIns = tIns
	end
	return tIns
end

function DragonBattleS8ShopImpl:gridAtIndex(tabView, idx)
	if idx >= #self.itemData then return end

	local cell = tabView:dequeueGrid()

	if cell then
        cell:refreshCell(self.itemData[idx + 1], idx, DragonBattleS8ShopImpl.tab)
	else
        cell = self:getCellClass():create(self:getShopCtrl())
        cell:refreshCell(self.itemData[idx + 1], idx, DragonBattleS8ShopImpl.tab)
	end

	return cell
end

function DragonBattleS8ShopImpl:getCellClass()
    return DragonBattleS8ShopImpl.s_cellClass or DragonBattleS8ShopCell
end

function DragonBattleS8ShopImpl:updateNode()
    RacingExchangeStoreNode.updateNode(self)
    local _ = self.m_parentIns and self.m_parentIns:trySetIconAndNum()
end


return DragonBattleS8ShopNode