local DHBossDonateItemCell = class("DHBossDonateItemCell", function()
    return cc.Layer:create()
end)
local DHBossController =  require("game.activity.DunHuangBoss.DHBossController")
function DHBossDonateItemCell:ctor()
end

function DHBossDonateItemCell:create()
    local view = DHBossDonateItemCell.new()
	Drequire("game.activity.DunHuangBoss.DHBossDonateItemCell_ui"):create(view,0)
    view:initView()
    return view
end
function DHBossDonateItemCell:initView()
    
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

function DHBossDonateItemCell:onTouchBegan(x, y) 
    
    if (isTouchInside(self.ui.itmeBg, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 


function DHBossDonateItemCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    
    if self.setSelectDelegate then
        -- body
        self.setSelectDelegate(self.index)
    end
    self:updateSelect(true)
end

function DHBossDonateItemCell:setSelectFun(setSelect)
    -- body
    self.setSelectDelegate = setSelect
    -- self.ui.m_pSpriteSelect:setVisible(true)
end

function DHBossDonateItemCell:updateSelect(isView)
    self.ui.m_pSpriteSelect:setVisible(isView)
end 
function DHBossDonateItemCell:refreshCell(info,idx,isSelect)

    
    self.ui.m_iconSpNode:removeAllChildren()
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(info.itemId))
    if toolInfo then
        local count = toolInfo:call("getCNT")
        self.ui.m_iconNumLabel:setString(count)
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
function DHBossDonateItemCell:updateByData(info)
    
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(info.itemId))
    if toolInfo then
        local count = toolInfo:call("getCNT")
        self.ui.m_iconNumLabel:setString(count)
    end 
end 
return DHBossDonateItemCell