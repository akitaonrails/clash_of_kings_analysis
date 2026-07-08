local MSG_BUY_CELL = "msg.buy.cell"
local MSG_TOOL_CHANGE = "msg.tool.change"
local MSG_REFREASH_DRAGONTOOL_DATA = "msg_refreash_dragontool_data"
local MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN = "buy.confirm.ok.without.tween"
BagExchangeView = class("BagExchangeView", function()
        return PopupBaseView:create()
    end
)
BagExchangeView.__index = BagExchangeView

local BagExchangeCellSize = CCSize(610, 145)
local BagExchangeCellHDSize = CCSize(1476, 290)
local cellButtonNumPosY = 22

------------------------------------------ BagExchangeCell Start --------------------------------------------
local BagExchangeCell = class("BagExchangeCell", function()
    return CCTableViewCell:new()
end)

function BagExchangeCell:create(param)
    --初始化界面
	MyPrint("BagExchangeCell create start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/BagExchangeCell.ccbi"
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
  	self.m_bIsPad = m_bIsPad
  	if self.m_bIsPad then
  		ccbiURL = "hdccbi/BagExchangeCell.ccbi"
  		cellButtonNumPosY = 40
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("BagExchangeCell loadccb error")
		return nil
	end
	self:setContentSize(nodeccb:getContentSize())
  	self:addChild(nodeccb)
  	if param then
		dump(param,"BagExchangeCell param:")
		self:refresh(param)
  	end
    return self
end

function BagExchangeCell:refresh(param)
	if not param.m_id or not param.m_itemId then
		return
	end
	MyPrint("BagExchangeCell m_itemId is "..param.m_id)
	self.m_id = param.m_id
	self.m_itemId = param.m_itemId
	self.m_buyBtnGray:setVisible(false)
	self.m_buyBtn:setVisible(true)
	self.m_todayBuy = 0
	if param.m_buy_times_daily and param.m_todayBuy and tonumber(param.m_buy_times_daily) ~= 0 then--购买受限
		self.m_todayBuy = param.m_todayBuy
		if tonumber(param.m_todayBuy) >= tonumber(param.m_buy_times_daily) then--超过限制，显示灰色按钮
			self.m_buyBtnGray:setVisible(true)
			self.m_buyBtn:setVisible(false)
		end
		self.m_numLabel:setString((param.m_todayBuy).."/"..(param.m_buy_times_daily))--购买次数
		self.m_numLabel:setVisible(true)
	else
		self.m_numLabel:setVisible(false)
	end
	if not param.m_value_item then
		return
	end
	local name = CCCommonUtilsForLua:call("getNameById", tostring(param.m_value_item))
	self.m_value_item = param.m_value_item
	self.m_name = tostring(name)
	self.m_buyCount = tonumber(param.m_todayBuy)
	self.m_count = tonumber(param.m_buy_times_daily)
	self.m_buy_times_daily = tonumber(param.m_buy_times_daily)
	self.m_nameLabel:setString(name)
	local desc = CCCommonUtilsForLua:call("getPropById", tostring(param.m_value_item), "description")
	self.m_desLabel:setString(getLang(desc))
	self.m_picNode:removeAllChildren()
	local iconSize = CCSize(95, 95)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		iconSize = CCSize(115, 115)
	end
	CCCommonUtilsForLua:call("createGoodsIcon", tonumber(param.m_value_item), self.m_picNode, iconSize)
	self.node_btnImg:removeAllChildren()
	local pic = CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "icon")..".png"
    local spr = CCLoadSprite:call("createSprite", pic)
    if spr then
    	self.node_btnImg:addChild(spr)
    	spr:setScale(0.35)
    	if CCCommonUtilsForLua:isIosAndroidPad() then
    		spr:setScale(0.8)
    	end
    end
	self.m_btnMsgLabel:setString(getLang("164919"))
	self.m_inBtnGoldNum:setString(tostring(param.m_value_item_num))
	self.m_inBtnShowNum:setString(tostring(param.m_value_item_num))
	self.m_value_item_num = tonumber(param.m_value_item_num)
	self.m_hotLineSpr1:setContentSize(CCSize(self.m_inBtnGoldNum:getContentSize().width + 15,6))
	if 1 then
	--隐藏原价，待使用接口
		self.m_hotLineSpr1:setVisible(false)
		self.m_inBtnGoldNum:setString("")
		local offSetY = -10
		if CCCommonUtilsForLua:isIosAndroidPad() then
			offSetY = -20
		end
		-- self.m_inBtnShowNum:setPositionY(cellButtonNumPosY + offSetY)
	end
	--道具不足时显示红色
	local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(self.m_itemId))
	if info and info:call("getCNT") and tonumber(param.m_value_item_num) > tonumber(info:call("getCNT")) then
		self.m_inBtnShowNum:setColor(cc.c3b(255, 0, 0))
	end
end
function BagExchangeCell:onClickBuyGrayBtn( )
	if tonumber(self.m_todayBuy) >= tonumber(self.m_buy_times_daily) then
		LuaController:flyHint("", "", getLang("165106"))
	end
end
function BagExchangeCell:onClickBuyBtn()
	--道具不足时
	local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(self.m_itemId))
	if info and info:call("getCNT") and tonumber(self.m_value_item_num) > tonumber(info:call("getCNT")) then
		LuaController:flyHint("","",getLang("165105"))
		return
	end
	MyPrint("BagExchangeCell:onClickBuyBtn")
	local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(self.m_value_item))
	if not info then
		return
	end
	local p = self.m_picNode:convertToWorldSpace(ccp(-55, -55))
	local url = CCCommonUtilsForLua:call("getIcon", tostring(info:getProperty("itemId")))
	local title = info:call("getName")
	if not url or not title or not info:getProperty("des") or not info:getProperty("color") then
		return
	end
	local des = getLang(tostring(info:getProperty("des")))
	local price = self.m_value_item_num
	local color = info:getProperty("color")
	local function onYes(pObj) self:onYes(pObj)	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onYes)
	MyPrint("onYes handler", handler)
	local dialog = StoreBuyConfirmDialog:call("showForLua2", url, title, des, price, color, handler, p, tonumber(self.m_itemId))
	if dialog then
		local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(self.m_itemId))
		if not info or not info:call("getCNT") then
			return
		end
		local gold = tonumber(info:call("getCNT")) 
		local maxNum = math.floor(gold / tonumber(price))
		if self.m_buy_times_daily and tonumber(self.m_buy_times_daily) ~= 0 then--购买受限
			maxNum = math.min(maxNum,tonumber(self.m_buy_times_daily) - tonumber(self.m_todayBuy))
		end
		maxNum = math.max(1, maxNum)
		dialog:call("showSliderBar", maxNum)
	end
end
function BagExchangeCell:onClickUseBtn()
end
function BagExchangeCell:onYes(pObj)
	local num = 1
	if (pObj) then
		local cInt = tolua.cast(pObj, "CCInteger")
		if (cInt) then num = cInt:getValue() end
	end
	MyPrint("BagExchangeCell:onYes", num)
	CCSafeNotificationCenter:call("postNotification", MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN)
	ToolController:call("getInstance"):call("shopBuyTool",tostring(self.m_id),num,tonumber(self.m_value_item_num),nil)
	CCSafeNotificationCenter:call("postNotification", MSG_BUY_CELL)
end

------------------------------------------ BagExchangeCell End --------------------------------------------

------------------------------------------ BagExchangeView Start --------------------------------------------

function BagExchangeView:create(itemId)
	local view = BagExchangeView.new()
	if view:initView(itemId) == false then
		return nil
	end
  	return view
end

function BagExchangeView:initView(itemId)
	if self:init(true, 0) == false then
		MyPrint("BagExchangeView init error")
    	return false
	end
	self:setTitleName(getLang("165107"))
	self:setHDPanelFlag(true)
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
  	local addHeight = self:call("getExtendHeight")
    layer:setPositionY(layer:getPositionY() - addHeight)
    self:addChild(layer,-999)
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/BagExchangeView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	if self.m_bIsPad then
  		ccbiURL = "hdccbi/BagExchangeView.ccbi"
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("BagExchangeView loadccb error")
		return false
	end
	self:setContentSize(nodeccb:getContentSize())
  	self:addChild(nodeccb)
    local bgScaleX = 1
	if m_bIsPad then
		bgScaleX = 2.4
	end  
	self.node_gotoWar:setVisible(false)
    self.m_infoList:setPositionY(self.m_infoList:getPositionY() - addHeight)
    self.m_infoList:setContentSize(CCSize(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height + addHeight))    
    local count = math.ceil(cc.Director:getInstance():getIFWinSize().height/100) + 1
  	for i = 1, count do
  		local pic = CCLoadSprite:createSprite("technology_09.png")
  		pic:setAnchorPoint(cc.p(0.5, 1))
  		pic:setScaleX(bgScaleX)
  		pic:setPositionY((1-i) * 100)
  		self.m_bgNode:addChild(pic)
  	end
	self.ccbNode = nodeccb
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

        MyPrint("BagExchangeView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    CCCommonUtilsForLua:setButtonTitle(self.btn_changeWay, getLang("164950"))
    self.node_titlePic:removeAllChildren()
	local pic = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "icon")..".png"
    local spr = CCLoadSprite:call("createSprite", pic)
    if spr then
    	self.node_titlePic:addChild(spr)
    	spr:setScale(0.6)
    	if CCCommonUtilsForLua:isIosAndroidPad() then
    		spr:setScale(1.2)
    	end
    end
    local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(itemId))	
    self.m_tipLabel:setString(getLang("165108",info:call("getCNT")))
  	self.m_itemId = itemId
  	self:getSellData()
    return true
end

function BagExchangeView:onClickChangeWay( )
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:addPopupView(ItemGetMethodView:create(self.m_itemId))
end

function BagExchangeView:addWaitInterface()
	local touchSize = self.m_infoList:getContentSize()
	self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_infoList)
	self.m_waitInterface:setPosition(ccp(touchSize.width / 2, touchSize.height / 2))
end

function BagExchangeView:removeWaitInterface( )
	if (self.m_waitInterface ~= nil) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
end
function BagExchangeView:getSellData(  )
	local sellMap = ToolController:call("getInstance"):toTable("m_SellItemInfoMap")
	if not sellMap then
		return
	end
  	self.m_sellMap = sellMap["m_SellItemInfoMap"]
  	if not self.m_sellMap then
  		return
  	end
	self.m_data = {}
  	for k,v in pairs(self.m_sellMap) do
  		if v:getProperty("m_sale_type") and v:getProperty("m_sale_type")=="16" and v:getProperty("m_value_item") and tonumber(v:getProperty("m_value_item")) == tonumber(self.m_itemId) then 
	    	table.insert(self.m_data, 
	    	{
	  			--itemid   m_value_item   m_value_item_num    m_buy_times_daily    m_todayBuy
	  			--货币id    商品id        价格                  购买限制            已购买次数
	    		m_itemId = self.m_itemId, 
	    		m_value_item = tostring(v:getProperty("m_item_id")), 
	    		m_value_item_num = v:getProperty("m_value_item_num"), 
	    		m_buy_times_daily = v:getProperty("m_buy_times_daily"),
	    		m_todayBuy = v:getProperty("m_todayBuy"),
	    		m_display = v:getProperty("m_display"),
	    		m_id = tostring(v:getProperty("m_id"))
	    	})
  		end
  	end
  	table.sort(self.m_data, 
  		function (data1, data2)
			return tonumber(data1.m_display) < tonumber(data2.m_display)
		end 
	)
	dump(self.m_data,"self.m_data: ")
	if self.m_data and #self.m_data > 0 then
		self:setTableViewData()
	end
end

function BagExchangeView:setTableViewData()
	self:removeWaitInterface()
	if self._tableviewList then
		self._tableviewList:reloadData()
	else
		local listViewSize = self.m_infoList:getContentSize()
		local cellSize = BagExchangeCellSize
		if self.m_bIsPad then
			cellSize = BagExchangeCellHDSize
		end 
		local function createFunc(index)
	        local item = BagExchangeCell.new()
	        return item:create({
	        	m_id = self.m_data[index + 1].m_id,
	    		m_itemId = self.m_itemId, 
	    		m_value_item = self.m_data[index + 1].m_value_item, 
	    		m_value_item_num = self.m_data[index + 1].m_value_item_num, 
	    		m_buy_times_daily = self.m_data[index + 1].m_buy_times_daily,
	    		m_todayBuy = self.m_data[index + 1].m_todayBuy
	        })
	    end
	    local function refreshFunc(cell, index)
	        cell:refresh({
	        	m_id = self.m_data[index + 1].m_id,
	    		m_itemId = self.m_itemId, 
	    		m_value_item = self.m_data[index + 1].m_value_item, 
	    		m_value_item_num = self.m_data[index + 1].m_value_item_num, 
	    		m_buy_times_daily = self.m_data[index + 1].m_buy_times_daily,
	    		m_todayBuy = self.m_data[index + 1].m_todayBuy
	        })
	    end
		self._tableviewList = require("game.utility.TableViewExt").new({
	        size        = listViewSize,
	        direction   = kCCScrollViewDirectionVertical,
	        createFunc  = createFunc,
	        refreshFunc = refreshFunc,
	        cellNum     = #self.m_data,
	        cellSize    = cellSize,
	    })
	    self.m_infoList:addChild(self._tableviewList)
	    self.listViewSize = listViewSize
	end
end

function BagExchangeView:onEnter()
	local function onRefresh( ref )
  		self:getSellData()
		local info = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(self.m_itemId))	
		self.m_tipLabel:setString(getLang("165108",info:call("getCNT")))
	end	
    local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_TOOL_CHANGE)
	local function onRemoveWaitRefresh( ref )
  		if self.m_data and #self.m_data > 0 then
			self:setTableViewData()
		end
	end	
	local handler2 = t:registerHandler(onRemoveWaitRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_REFREASH_DRAGONTOOL_DATA)
	local function onBuyCellRefresh( ref )
  		self:addWaitInterface()
	end	
	local handler3 = t:registerHandler(onBuyCellRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, MSG_BUY_CELL)
end

function BagExchangeView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_REFREASH_DRAGONTOOL_DATA)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUY_CELL)
end

function BagExchangeView:onTouchBegan(x, y)
	return false
end

function BagExchangeView:onTouchMoved(x, y)
end

function BagExchangeView:onTouchEnded(x, y)

end

function BagExchangeView:onClickBuyBtn( )

end

return BagExchangeView







