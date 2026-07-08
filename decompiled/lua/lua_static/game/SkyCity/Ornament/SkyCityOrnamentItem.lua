

local SkyCityOrnamentItem = class("SkyCityOrnamentItem", cc.Node)

function SkyCityOrnamentItem:create(clickCallback)
    local view = SkyCityOrnamentItem.new()
    Drequire("game.SkyCity.Ornament.SkyCityOrnamentItem_ui"):create(view, 0)
	view:initView(clickCallback)
  	return view
end

function SkyCityOrnamentItem:initView(clickCallback)
    self.ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
    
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

function SkyCityOrnamentItem:updateData(data)
    self.data = data

    self.ui.m_selectedBg:setVisible( self.data.uidata.selected)
    local config = data.config --self.ctl:findConfigById(data.itemId)
    -- 等级
    local levelStr = CCCommonUtilsForLua:isFunOpenByKey("decoration_stack") and ("Lv.".. data.level) or ""
    self.ui.m_levelLabel:setString(levelStr)
    --物品数量
    if data.count == nil then 
        self.ui.m_numBg:setVisible(false)
        self.ui.m_numLabel:setVisible(false)
    else
        self.ui.m_numBg:setVisible(true)
        self.ui.m_numLabel:setVisible(true)
        self.ui.m_numLabel:setString(data.count)
    end
    local limit = self.ctl:getDecorationStackMaxNum()
    local numColor = (data.count and atoi(data.count)>limit) and cc.c3b(213, 43, 43) or cc.c3b(255, 255, 255)
    self.ui.m_numLabel:setColor(numColor)

    --使用标记
    self.ui.m_isUse:setVisible(data.landIndex ~= nil and data.landIndex > 0)

    --背景品质
    local curQuality = 1
    if config ~= nil and config.quality ~= nil then 
        curQuality = config.quality
    end
    local bgName = self.ctl:getOrnamentBgByQuality(curQuality)
    self.ui.m_bgQuality:setDisplayFrame(CCLoadSprite:call('loadResource', bgName))

    --图标
    if self.icon == nil then 
        self.icon = cc.Sprite:create()
        self.ui.m_icon:addChild(self.icon)
    end
    if config ~= nil and config.icon ~= nil then 
        self.icon:setDisplayFrame(CCLoadSprite:call('loadResource', config.icon .. ".png"))
        self.icon:setVisible(true)
    else
        self.icon:setVisible(false)
    end

    self.config = config
end

function SkyCityOrnamentItem:setSelected(selected)
    self.data.uidata.selected = selected
    self.ui.m_selectedBg:setVisible(selected)
end

function SkyCityOrnamentItem:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
		self.onTouch = true
        self.m_touchPoint = ccp(x, y)
	else
		self.onTouch = false
	end
	return self.onTouch
end

function SkyCityOrnamentItem:onTouchEnded(x, y)
    if self.m_touchPoint==nil then return end
    if type(x)~="number" then return end
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if self.onTouch and isTouchInside(self.ui.m_touchLayer, x, y) then
		if self.clickCallback ~= nil then 
            self.clickCallback(self.data)
        end
	end
end

return SkyCityOrnamentItem