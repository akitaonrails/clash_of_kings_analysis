local ProductionResCellForLua = class("ProductionResCellForLua",
	function()
		return CCNode:create()
	end
)
ProductionResCellForLua.__index = ProductionResCellForLua

function ProductionResCellForLua:create(type, isSoldierView)
	local view = ProductionResCellForLua.new()

	Drequire("game.productionSoldier.ProductionResCellForLua_ui"):create(view,1)
	if view:initView(type, isSoldierView) then
		return view 
	end
end


function ProductionResCellForLua:initView(num_Type, isSoldierView)
	self.m_type = num_Type
    self.m_isSoldierView = isSoldierView
	local iconstr = CCCommonUtilsForLua:call("getResourceIconByType",self.m_type)
	--dump(iconstr,"hanxiao iconstr is")
	local iconSize = 90
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		iconSize = 130
	end

	if iconstr == nil or iconstr == "" then
		CCCommonUtilsForLua:call("createGoodsIcon",tonumber(self.m_type),self.ui.m_iconNode,CCSizeMake(iconSize,iconSize))
	else
		local spr = CCLoadSprite:call("createSprite",iconstr)	
		CCCommonUtilsForLua:call("setSpriteMaxSize",spr,iconSize,true)
		self.ui.m_iconNode:addChild(spr)
	end
	self:updateGoodsInfo()

	local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        -- print("touchHandle", eventType, x, y)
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


    if CCCommonUtilsForLua:isFunOpenByKey("SoldierViewOptimize") and self.m_isSoldierView then
        self.ui.m_sumLabel:setVisible(false)
        self.ui.m_needLabel:setPositionY(self.ui.m_needLabel:getPositionY() + 27)
        self.ui.m_needLuckLabel:setPositionY(self.ui.m_needLuckLabel:getPositionY() + 27)
        self.ui.m_luckySprite:setPositionY(self.ui.m_luckySprite:getPositionY() + 27)
    end

	return true
end

function ProductionResCellForLua:setData(num,sum,luckyReduceValue,isSpeicalResReduce)
	self.m_num = num
	self.m_sum = sum
	local isEnough = true
	local tmpResNum = self.m_num
	if luckyReduceValue > 0 then
		self.ui.m_luckySprite:setVisible(true)
		self.ui.m_needLuckLabel:setVisible(true)
		tmpResNum = self.m_num * (1 - luckyReduceValue)
	else
		self.ui.m_luckySprite:setVisible(false)
		self.ui.m_needLuckLabel:setVisible(false)
	end
	if tmpResNum > self.m_sum then
		self.ui.m_needLabel:setColor(cc.c3b(255,0,0))
		isEnough = false
	else
		self.ui.m_needLabel:setColor(cc.c3b(254,251,0))
	end

	if luckyReduceValue > 0 and ((self.m_type==WorldResourceType.Wood or self.m_type==WorldResourceType.Food or self.m_type==WorldResourceType.Iron or self.m_type==WorldResourceType.Stone) or isSpeicalResReduce )then
		self.ui.m_needLabel:setString(CC_ITOA_K(self.m_num))
		local txt = tostring(CC_ITOA_K(math.floor(tmpResNum)))
		self.ui.m_needLuckLabel:setString(txt)
		local scaleX = (self.ui.m_needLabel:getContentSize().width+6)/self.ui.m_luckySprite:getContentSize().width
		self.ui.m_luckySprite:setScaleX(scaleX)
		self.ui.m_luckySprite:setOpacity(200)
	else
		self.ui.m_needLabel:setString(CC_ITOA_K(math.floor(self.m_num)))
		self.ui.m_luckySprite:setVisible(false)
		--CActivityPopupUIManager:call("setLabelReduce", self.ui.m_needLabel, 0)
	end
	self:updateGoodsInfo()
end

function ProductionResCellForLua:updateGoodsInfo()
	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")
	local num_type = self.m_type
	if num_type ==0 then
		self.ui.m_sumLabel:setString(CC_ITOA_K(totalWood))
	elseif num_type ==1 then
		self.ui.m_sumLabel:setString(CC_ITOA_K(totalStone))
	elseif num_type ==2 then
		self.ui.m_sumLabel:setString(CC_ITOA_K(totalIron))
	elseif num_type ==3 then
		self.ui.m_sumLabel:setString(CC_ITOA_K(totalFood))
	else
		local toolInfo = ToolController:call("getToolInfoByIdForLua", num_type)
		local total_fine_iron = toolInfo:call("getCNT")
		self.ui.m_sumLabel:setString(CC_ITOA_K(total_fine_iron))
	end
end

function ProductionResCellForLua:onTouchBegan(x, y)
	if self:isVisible() and isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_touchPoint = ccp(x, y)
		return true
	end
end

function ProductionResCellForLua:onTouchEnded(x, y)
	if ccpDistance(self.m_touchPoint, ccp(x, y)) < 10 then
		if self.m_num > self.m_sum and self.m_type > WorldResourceType.Gold then
			local toolInfo = ToolController:call("getToolInfoByIdForLua", self.m_type)
			if toolInfo then
				local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
			    PopupViewController:addPopupView(ItemGetMethodView:create(self.m_type))
			end
		end
	end
end

function ProductionResCellForLua:onEnter()

end

function ProductionResCellForLua:onExit()
	-- body
end

return ProductionResCellForLua