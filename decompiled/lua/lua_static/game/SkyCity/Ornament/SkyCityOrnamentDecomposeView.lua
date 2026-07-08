
local SkyCityOrnamentDecomposeView = class("SkyCityOrnamentDecomposeView",
function()
    return PopupBaseView:create()
end
)

function SkyCityOrnamentDecomposeView:create(data, callback)
    local view = SkyCityOrnamentDecomposeView.new()
    Drequire("game.SkyCity.Ornament.SkyCityOrnamentDecomposeView_ui"):create(view, 0)
	if view:initView(data, callback) == false then
		return nil
	end
  	return view
end

function SkyCityOrnamentDecomposeView:initView(data, callback)
    self.data = data

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("672498"))
    self.ui.m_title:setString(getLang("672594"))
    self.ui.m_des3:setString(getLang("52645232")) 
    local iconNum = string.split(self.data.config.decompose_item, ";")
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(iconNum[1]))
    if toolInfo then
        local name = toolInfo:getProperty("name")
        local str = getLang(self.data.config.name)
        local itemNum = iconNum[2]
        if data.decomposeNum then
            str = string.format("%s*%d",str,data.decomposeNum)
            itemNum = itemNum *  data.decomposeNum
        end
        self.ui.m_des:setString(getLang("52645230", str))
        self.ui.m_des2:setString(getLang("52645231"))
        
        local itemData = {}
		itemData.type = 0
		itemData.itemId = tonumber(iconNum[1])
		-- itemData.desScale = 1
		itemData.num = itemNum
		LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconSpNode, 95, nil, nil, nil, true)

        self.ui.m_iconNumLabel:setString(tostring(itemNum))
    end
   
    self.callback = callback

    local function touchHandle (eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_touchLayer:setTouchEnabled(true)
	self.ui.m_touchLayer:setSwallowsTouches(false)
end

function SkyCityOrnamentDecomposeView:onBtnClick()
    self:call("closeSelf")
    if self.callback then 
        self.callback()
    end
end

function SkyCityOrnamentDecomposeView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function SkyCityOrnamentDecomposeView:onTouchEnded(x, y)
    if tonumber(x) == nil then 
        return 
    end

	if ( (not isTouchInside(self.ui.m_touchLayer, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:call("closeSelf")
	end
end

return SkyCityOrnamentDecomposeView