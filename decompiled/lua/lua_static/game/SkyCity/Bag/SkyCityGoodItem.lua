

local SkyCityGoodItem = class("SkyCityGoodItem", cc.Node)

function SkyCityGoodItem:create(clickCallback)
    local view = SkyCityGoodItem.new()
    Drequire("game.SkyCity.Bag.SkyCityGoodItem_ui"):create(view, 0)
	if view:initView( clickCallback) == false then
		return nil
	end
  	return view
end

function SkyCityGoodItem:initView(clickCallback)
    self.ctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
    
    self.clickCallback = clickCallback
    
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

function SkyCityGoodItem:updateData(data)
    self.data = data

    self.ui.m_selectedBg:setVisible( self.data.uidata.selected)

    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.data.id))
    if toolInfo then
        --物品数量
        local count = toolInfo:call("getCNT")
        self.ui.m_numBg:setVisible(true)
        self.ui.m_numLabel:setVisible(true)
        self.ui.m_numLabel:setString(count)
    else
        self.ui.m_numBg:setVisible(false)
        self.ui.m_numLabel:setVisible(false)
    end

    -- local config = self.ctl:findConfigById(data.itemId)

    --背景品质
    local color = toolInfo:getProperty("color")
    local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", color)
    -- local iconBg = CCLoadSprite:call("createSprite", bgPath)
    self.ui.m_bgQuality:setDisplayFrame(CCLoadSprite:call('loadResource', bgPath))

    -- local curQuality = 1
    -- if config ~= nil and config.quality ~= nil then 
    --     curQuality = config.quality
    -- end
    -- local bgName = self.ctl:getGoodBgByQuality(curQuality)
    -- self.ui.m_bgQuality:setDisplayFrame(CCLoadSprite:call('loadResource', bgName))

    --图标
    if self.icon == nil then 
        self.icon = cc.Sprite:create()
        self.ui.m_icon:addChild(self.icon)
    end
    
    local iconPath = toolInfo:getProperty("icon") .. ".png"
    self.icon:setDisplayFrame(CCLoadSprite:call('loadResource', iconPath))
    -- if config ~= nil and config.icon ~= nil then 
    --     self.icon:setDisplayFrame(CCLoadSprite:call('loadResource', config.icon .. ".png"))
    --     self.icon:setVisible(true)
    -- else
    --     self.icon:setVisible(false)
    -- end
    
    -- self.config = config
end

function SkyCityGoodItem:setSelected(selected)
    self.data.uidata.selected = selected
    self.ui.m_selectedBg:setVisible(selected)
end

function SkyCityGoodItem:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
		self.onTouch = true
        self.m_touchPoint = ccp(x, y)
	else
		self.onTouch = false
	end
	return self.onTouch
end

function SkyCityGoodItem:onTouchEnded(x, y)
    if self.m_touchPoint==nil then return end
    if type(x)~="number" then return end
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if self.onTouch and isTouchInside(self.ui.m_touchLayer, x, y) then
		if self.clickCallback ~= nil then 
            self.clickCallback(self.data)
        end
	end
end

return SkyCityGoodItem