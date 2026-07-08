
local SkyCityTradeItem = class("SkyCityTradeItem", cc.Node)

function SkyCityTradeItem:create(params,showClear)
    local view = SkyCityTradeItem.new()
    Drequire("game.SkyCity.Trade.SkyCityTradeItem_ui"):create(view, 0)
	if view:initView(params,showClear) == false then
		return nil
	end
  	return view
end

function SkyCityTradeItem:initView(params,showClear)
    self.ctl = require("game.SkyCity.Trade.SkyCityTradeController").getInstance()
    self.ctlOrnament = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
    
    self:updateData(params,showClear)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
        elseif eventType == "ended" then
            return self:onTouchEnded(x, y)  
        end
    end

    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setSwallowsTouches(false)
    return true
end

function SkyCityTradeItem:updateData(data,showClear)
    self.data = data
    self.showClear = showClear
    self.scItemType = data.scItemType
    self.clickCallback = data.clickCallback
    self.onClearCb = data.onClearCb

    local isAdd = data.isAdd or self.scItemType == self.ctl.SCTradeItemType.None
    self.ui.m_addNode:setVisible(isAdd)
    self.ui.m_itemNode:setVisible(not isAdd)
    if isAdd then return end

    local selectState = self.data.uidata and self.data.uidata.selected or false
    selectState = data.showSelectBg and selectState 
    self.ui.m_selectedBg:setVisible(selectState)
    --图标
    if self.icon == nil then 
        self.icon = cc.Sprite:create()
        self.ui.m_icon:addChild(self.icon)
    end
    -- 删除
    self.ui.m_btnClear:setVisible(self.showClear)
    if self.scItemType == self.ctl.SCTradeItemType.Good then
        self:updateItemGoods(data)
    elseif self.scItemType == self.ctl.SCTradeItemType.Ornament then
        self:updateItemOrnament(data)
    end
end

function SkyCityTradeItem:updateItemOrnament(data)
    local config = data.config
    -- 等级
    local levelStr = CCCommonUtilsForLua:isFunOpenByKey("decoration_stack") and ("Lv.".. data.level) or ""
    self.ui.m_levelLabel:setString(levelStr)
    --物品数量
    local count = data.showNumCount or (data.count or 0)
    self.ui.m_numNode:setVisible(count>0)
    self.ui.m_numLabel:setString(count)
    local limit = self.ctlOrnament:getDecorationStackMaxNum()
    local numColor = (count>limit and CCCommonUtilsForLua:isFunOpenByKey("decoration_stack")) and cc.c3b(213, 43, 43) or cc.c3b(255, 255, 255)
    self.ui.m_numLabel:setColor(numColor)
    --使用标记
    self.ui.m_isUse:setVisible(data.landIndex ~= nil and data.landIndex > 0)
    --背景品质
    local curQuality = 1
    if config ~= nil and config.quality ~= nil then 
        curQuality = config.quality
    end
    local bgName = self.ctlOrnament:getOrnamentBgByQuality(curQuality)
    self.ui.m_bgQuality:setDisplayFrame(CCLoadSprite:call('loadResource', bgName))
    --图标
    if config ~= nil and config.icon ~= nil then 
        self.icon:setDisplayFrame(CCLoadSprite:call('loadResource', config.icon .. ".png"))
        self.icon:setVisible(true)
    else
        self.icon:setVisible(false)
    end

    self.config = config
end

function SkyCityTradeItem:updateItemGoods()
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.data.id))
    local count = self.data.showNumCount or (toolInfo:call("getCNT") or 0)
    self.ui.m_numNode:setVisible(count>0)
    self.ui.m_numLabel:setString(count)
    self.ui.m_isUse:setVisible(false)
    --背景品质
    local color = toolInfo:getProperty("color")
    local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", color)
    self.ui.m_bgQuality:setDisplayFrame(CCLoadSprite:call('loadResource', bgPath))
    --图标
    local iconPath = toolInfo:getProperty("icon") .. ".png"
    self.icon:setDisplayFrame(CCLoadSprite:call('loadResource', iconPath))
end

function SkyCityTradeItem:onClickClear()
    if self.onClearCb then 
        self.onClearCb(self.data)
    end
end

function SkyCityTradeItem:setSelected(selected)
    self.data.uidata.selected = selected
    local selectState = self.data.showSelectBg and selected 
    self.ui.m_selectedBg:setVisible(selectState)
end

function SkyCityTradeItem:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
		self.onTouch = true
        self.m_touchPoint = ccp(x, y)
	else
		self.onTouch = false
	end
	return self.onTouch
end

function SkyCityTradeItem:onTouchEnded(x, y)
    if self.m_touchPoint==nil then return end
    if type(x)~="number" then return end
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if self.onTouch and isTouchInside(self.ui.m_touchLayer, x, y) then
		if self.clickCallback ~= nil then 
            self.clickCallback(self.data)
        end
	end
end

return SkyCityTradeItem