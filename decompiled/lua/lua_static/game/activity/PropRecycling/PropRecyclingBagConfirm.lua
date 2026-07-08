PropRecyclingBagConfirm = class("PropRecyclingBagConfirm", function()
        return PopupBaseView:create()
    end
)
PropRecyclingBagConfirm.__index = PropRecyclingBagConfirm
------------------------------------------ ToolNumSelectView Start --------------------------------------------
local sliderMin = 1

local PropRecycCtl = require("game.activity.PropRecycling.PropRecyclingController").getInstance()

local FurnaceItemCell = class("FurnaceItemCell", cc.Node)

function PropRecyclingBagConfirm:create(itemId,num,callback)
	local view = PropRecyclingBagConfirm.new()
	if view:initView(temId,num,callback) == false then
		return nil
	end
  	return view
end

function PropRecyclingBagConfirm:initView(temId,num,callback)
	MyPrint("PropRecyclingBagConfirm:initView minNum maxNum",minNum, maxNum)
	if self:init(true, 0) == false then
		-- MyPrint("PropRecyclingBagConfirm init error")
    	return false
	end
	self:setHDPanelFlag(true)
	--ccb
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/PropRecyclingBagConfirm.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		-- MyPrint("PropRecyclingBagConfirm loadccb error")
		return false
	end
	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	--data
     
	self.m_callback = callback
	self.m_itemId = temId
	self.m_num = num
	--
    CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("52802823"))
	self.m_pLabelTittle:setString(getLang("190015"))
	-- local goodUuid = ""
	-- if self.m_itemId ~= nil then
	-- 	local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemId))
	-- 	if toolInfo == nil then
	-- 		MyPrint("PropRecyclingBagConfirm getToolInfo fail with itemId "..tostring(self.m_itemId))
	-- 	else
	-- 		goodUuid = toolInfo:getProperty("uuid")
	-- 	end
	-- end
	-- self.m_goodUuid = goodUuid

	-- local item = PropRecycCtl:getItemData(itemId)
    
	--  CCCommonUtilsForLua:call("createGoodsIcon", tonumber(itemId) , self.m_pNodeItem, CCSizeMake(100, 100))
	 
	 		
	-- local name = CCCommonUtilsForLua:call("getNameById", tostring(itemId))
    -- self.m_pLabelTittle:setString(name)
   
	-- CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("190015"))
	-- self:initUI()
    self:initItems()
	--event
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)
  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
	local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        -- MyPrint("PropRecyclingBagConfirm:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    return true
end




function PropRecyclingBagConfirm:onEnter()
	
end

function PropRecyclingBagConfirm:onExit()
   
end

function PropRecyclingBagConfirm:onTouchBegan(x, y)
	return true
end

function PropRecyclingBagConfirm:onTouchMoved(x, y)
end

function PropRecyclingBagConfirm:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")						
	end
end

function PropRecyclingBagConfirm:initItems()

	local nodeNum = #PropRecycCtl.m_selectItems
	local  gap = 20 
	local  nodeWidth = 120
	local totalWidth = (nodeWidth * nodeNum) + (gap * (nodeNum - 1))
	local startX = -totalWidth / 2 + nodeWidth / 2  -- 相对于父节点中心的左侧起始位置
    
	self.m_counst =  0
	for index = 1, #PropRecycCtl.m_selectItems or {} do
		local params = PropRecycCtl.m_selectItems[index]
		local node = FurnaceItemCell:create(params)
		if node then
			local xPos = startX + (index - 1) * (nodeWidth + gap)
			node:setPosition(ccp(xPos -  53.5,-60))
			self.m_pNodeItem:addChild(node)
		end 

		self.m_counst = self.m_counst + params.selectCount
	end 
    
	local time =  format_time(PropRecycCtl:getAllConstTime(self.m_counst)) 
	self.m_numCost:setString(getLang("52802821", time ))

end 
function PropRecyclingBagConfirm:onUseClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
   --	PropRecycCtl:requestSmelt()
    
    self = tolua.cast(self, "PopupBaseView")
    self:call("closeSelf")	
end 


function FurnaceItemCell:create(params)
    local view = FurnaceItemCell:new()
    utils.getExtendClass("Template_ui"):create(view, "FurnaceItemCell.ccbi", 0, nil, true, {"onControlClean"})
    if view:initView(params) then
        return view
    end

    return nil
end


function FurnaceItemCell:initView(params)
	self.params = params
    self.ui.m_pControlButtonClean:setVisible(false)
	self.ui.m_pSpriteAdd:setVisible(false)
	self.ui.m_picNode:removeAllChildren()
	CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.params.itemId), self.ui.m_picNode, CCSizeMake(92, 92))
	self.ui.m_numLabel:setString(self.params.selectCount)
    return true
end


return PropRecyclingBagConfirm