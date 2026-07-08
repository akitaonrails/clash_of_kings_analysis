PropRecyclingCancelConfirm = class("PropRecyclingCancelConfirm", function()
        return PopupBaseView:create()
    end
)
PropRecyclingCancelConfirm.__index = PropRecyclingCancelConfirm
------------------------------------------ ToolNumSelectView Start --------------------------------------------
local sliderMin = 1

local PropRecycCtl = require("game.activity.PropRecycling.PropRecyclingController").getInstance()

local FurnaceItemCell = class("FurnaceItemCell", cc.Node)

function PropRecyclingCancelConfirm:create(params,callback)
	local view = PropRecyclingCancelConfirm.new()
	if view:initView(params,callback) == false then
		return nil
	end
  	return view
end

function PropRecyclingCancelConfirm:initView(params,callback)
	MyPrint("PropRecyclingCancelConfirm:initView minNum maxNum",minNum, maxNum)
	if self:init(true, 0) == false then
		-- MyPrint("PropRecyclingCancelConfirm init error")
    	return false
	end
	self:setHDPanelFlag(true)
	--ccb
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/PropRecyclingCancelConfirm.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		-- MyPrint("PropRecyclingCancelConfirm loadccb error")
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
	self.itemId = params.itemId
	self.num = params.num
	--
    CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("190015"))
	CCCommonUtilsForLua:call("setButtonTitle", self.m_btnMax, getLang("221098"))
	self.m_pLabelTittle:setString(getLang("52802825"))
	
	self.m_numName:setString(getLang("52802824"))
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
        -- MyPrint("PropRecyclingCancelConfirm:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    return true
end




function PropRecyclingCancelConfirm:onEnter()
	
end

function PropRecyclingCancelConfirm:onExit()
   
end

function PropRecyclingCancelConfirm:onTouchBegan(x, y)
	return true
end

function PropRecyclingCancelConfirm:onTouchMoved(x, y)
end

function PropRecyclingCancelConfirm:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")						
	end
end

function PropRecyclingCancelConfirm:initItems()
    
	local item = ToolController:call("getToolInfoForLua", tonumber(self.itemId))

	 CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.itemId) , self.m_pNodeItem, CCSizeMake(92, 92))
	 
	 		
	local name = CCCommonUtilsForLua:call("getNameById", tostring(self.itemId))
	self.m_numLabel:setString(self.num)
    
	-- local nodeNum = #PropRecycCtl.m_selectItems
	-- local  gap = 20 
	-- local  nodeWidth = 120
	-- local totalWidth = (nodeWidth * nodeNum) + (gap * (nodeNum - 1))
	-- local startX = -totalWidth / 2 + nodeWidth / 2  -- 相对于父节点中心的左侧起始位置
    
	-- self.m_counst =  0
	-- for index = 1, #PropRecycCtl.m_selectItems or {} do
	-- 	local params = PropRecycCtl.m_selectItems[index]
	-- 	local node = FurnaceItemCell:create(params)
	-- 	if node then
	-- 		local xPos = startX + (index - 1) * (nodeWidth + gap)
	-- 		node:setPosition(ccp(xPos -  53.5,-60))
	-- 		self.m_pNodeItem:addChild(node)
	-- 	end 

	-- 	self.m_counst = self.m_counst + params.selectCount
	-- end 
    
	-- local time =  format_time(PropRecycCtl:getAllConstTime(self.m_counst)) 
	-- self.m_numCost:setString(getLang("52802821", time ))

end 


function PropRecyclingCancelConfirm:onClickBtnMax()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self = tolua.cast(self, "PopupBaseView")
	self:call("closeSelf")
end 

function PropRecyclingCancelConfirm:onUseClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if self.m_callback then
		self.m_callback()
	end 

    self = tolua.cast(self, "PopupBaseView")
    self:call("closeSelf")	
end 


return PropRecyclingCancelConfirm