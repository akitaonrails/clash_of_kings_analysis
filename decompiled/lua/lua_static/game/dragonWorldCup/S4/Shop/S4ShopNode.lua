-- 巨龙s8商店 S4ShopNode

local RacingExchangeStoreNode = Drequire("game.tournament.RacingExchangeStoreNode")
local S4ShopImpl = class("S4ShopImpl", RacingExchangeStoreNode)
local S4ShopCell = Drequire("game.dragonWorldCup.S4.Shop.S4ShopCell")

local S4ShopNode = class("S4ShopNode", cc.Layer)
S4ShopNode.CellClass = S4ShopCell

function S4ShopNode:create(size)
    local node = S4ShopNode.new()
    Drequire("game.dragonWorldCup.S4.Shop.S4ShopNode_ui"):create(node, 0, size)
    if node:initNode() then
        return node
    end
end

function S4ShopNode:initNode()
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")

    self.m_shopMgrIns = self:getShopMgrIns()
    registerTouchHandler(self)

    local size = self.ui.m_content:getContentSize()
    local shopNode = S4ShopImpl:create(size, self.m_shopMgrIns, self:getCellClass())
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
    self:setAdImage()
    
    return true
end

function S4ShopNode:onEnter()
    self.m_shopMgrIns:getSellItem(126)
    registerScriptObserver(self, self.refreshCurrence, MSG_TOOL_CHANGE)
end

function S4ShopNode:onExit()
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function S4ShopNode:getShopMgrIns()
    return require("game.dragonWorldCup.S4.Shop.S4ShopController").getInstance()
end

function S4ShopNode:getCellClass()
    return nil
end

-- 界面顶部单独显示的内容
function S4ShopNode:setAdImage()
    local picName = "DBSE_bg_shop_1.png"
    local spr = CCLoadSprite:call("getSF", picName)
    if spr then 
        spr = CCLoadSprite:call("createSprite",picName)
        spr:setAnchorPoint(0.5,0)
        self.ui.m_showPicNode:addChild(spr)
    else
        spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        spr:setAnchorPoint(0.5,0)
        spr:setScaleY(0.84)
        self.ui.m_showPicNode:addChild(spr)
    end
end

function S4ShopNode:trySetIconAndNum()
    local function callback()
        self.m_retryCnt = (self.m_retryCnt or 0) + 1
        local shopIns = self.ui.m_shopNode:getShopCtrl()
        local t_icon = shopIns:getCurrenceIcon()
        local t_count = shopIns:getCurrenceCount()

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

function S4ShopNode:setCurrencyIcon()
	local currId = self.ui.m_shopNode:getShopCtrl():getCurrenceIcon()
	utils.resetItemIcon(self.ui.m_juanSpr,currId)
end

function S4ShopNode:onHelpClick()
	
end

function S4ShopNode:onAddClick()
    self.ui.m_shopNode:getShopCtrl():showItemGetMethodView()
end

function S4ShopNode:onCleanup()
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function S4ShopNode:refreshCurrence()
	local t_count = self.ui.m_shopNode:getShopCtrl():getCurrenceCount()
	self.ui.m_juantxt:setString('x' .. CC_CMDITOA(t_count))
	self.m_adaptCenterCp:refreshLayout()
end

function S4ShopNode:checkBuyCondition()
    local price = tonumber(self.m_specialInfo:getItemSellPrice())
    local count = self:getNowHave()
    return count >= price
end

function S4ShopNode:getNowHave()
    return self.m_shopMgrIns:getCurrenceCount()
end


--[[
    S4ShopImpl
    商店列表部分
]]
function S4ShopImpl:create(viewSize, mgrIns, tCellCls)
    S4ShopImpl.s_mgrIns = mgrIns
    S4ShopImpl.s_cellClass = tCellCls
    local node = S4ShopImpl.new(viewSize)
    if node:initNode() then
    	return node 
    end
end

function S4ShopImpl:setParentView(parentView)
    self.m_parentView = parentView
end

function S4ShopImpl:getShopCtrl()
	local tIns = self.m_curIns
	if not tIns then
		tIns = S4ShopImpl.s_mgrIns
		self.m_curIns = tIns
	end
	return tIns
end

function S4ShopImpl:gridAtIndex(tabView, idx)
	if idx >= #self.itemData then return end

	local cell = tabView:dequeueGrid()

	if cell then
        cell:refreshCell(self.itemData[idx + 1], idx)
	else
        cell = self:getCellClass():create(self:getShopCtrl())
        cell:refreshCell(self.itemData[idx + 1], idx)
	end

	return cell
end

function S4ShopImpl:getCellClass()
    return S4ShopImpl.s_cellClass or S4ShopCell
end

function S4ShopImpl:updateNode()
    RacingExchangeStoreNode.updateNode(self)
    local _ = self.m_parentIns and self.m_parentIns:trySetIconAndNum()
end


return S4ShopNode