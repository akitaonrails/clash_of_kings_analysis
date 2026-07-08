local TGKDonateItemCell = class("TGKDonateItemCell", function()
    return cc.Layer:create()
end)
local  ThemeGuideKingCtl = require("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingCtl").getInstance()

function TGKDonateItemCell:ctor()
end

function TGKDonateItemCell:create()
    local view = TGKDonateItemCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"TGKDonateItemCell.ccbi",0,nil,true,{})
    view:initView()
    return view
end
function TGKDonateItemCell:initView()
    
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end

function TGKDonateItemCell:onTouchBegan(x, y) 
    
    if (isTouchInside(self.ui.itmeBg, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 


function TGKDonateItemCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    
    if self.setSelectDelegate then
        -- body
        self.setSelectDelegate(self.index)
    end
    self:updateSelect(true)
end

function TGKDonateItemCell:setSelectFun(setSelect)
    -- body
    self.setSelectDelegate = setSelect
    -- self.ui.m_pSpriteSelect:setVisible(true)
end

function TGKDonateItemCell:updateSelect(isView)
    self.ui.m_pSpriteSelect:setVisible(isView)
end 
function TGKDonateItemCell:refreshCell(info,idx,isSelect)

    
    self.ui.m_iconSpNode:removeAllChildren()
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(info.itemId))
    if toolInfo then
        local count = toolInfo:call("getCNT")
        self.ui.m_iconNumLabel:setString(CC_ITOA_K(count))
    end 
    
    local spr = CCCommonUtilsForLua:call("createGoodsIcon", tonumber(info.itemId) ,self.ui.m_iconSpNode, CCSize(80, 80))
    self.index = idx
    if isSelect then
        -- body
       self.ui.m_pSpriteSelect:setVisible(true)
    else 
        self.ui.m_pSpriteSelect:setVisible(false)
    end

end
function TGKDonateItemCell:updateByData(info)
    
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(info.itemId))
    if toolInfo then
        local count = toolInfo:call("getCNT")
        self.ui.m_iconNumLabel:setString(count)
    end 
end 
return TGKDonateItemCell