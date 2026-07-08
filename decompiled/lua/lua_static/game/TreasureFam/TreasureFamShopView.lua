local ShopItemController = Drequire("game.shop.ShopItemController").new()
local message = "Civilization_ShopBuy_Message"


local TreasureFamShopView = class("TreasureFamShopView", 
    function()
        return PopupBaseView:create()            
    end
)

TreasureFamShopView.__index = TreasureFamShopView
function TreasureFamShopView:create()
    local view = TreasureFamShopView.new()
    Drequire("game.TreasureFam.TreasureFamShopView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function TreasureFamShopView:initView(  )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer, -1)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	-- TreasureFamManager:getShopInfo()
	-- self:setShopData()
	self.ui.m_tipsLabel:setString(getLang("4512178"))
end

function TreasureFamShopView:refreshView(  )
	self:setTitleName(getLang("4512004")) 
end
function TreasureFamShopView:setShopData(  )
	local shopTbl = ShopItemController:getShopItemInfo()
	dump(shopTbl, "TreasureFamShopView:setShopData111" )
	local beginTime = tonumber(shopTbl[1].m_beginTime)/1000
	self.m_addTime = tonumber(shopTbl[1].m_times_refresh)*3600*24
	self.m_endTime = beginTime + self.m_addTime
	local now = getTimeStamp()
	for i=1, 10000 do
		if self.m_endTime < now then
			self.m_endTime = self.m_endTime + self.m_addTime
		else 
			break	
		end
	end
    local dataTbl = {}
    if shopTbl then
	    for k,v in pairs(shopTbl) do
	    	if v.m_sale_type and tonumber(v.m_sale_type) == 25 then
	    		table.insert(dataTbl , v)
	    	end
	    end
	    if dataTbl then 
		    table.sort(dataTbl, function(a, b) return a.m_display > b.m_display end)
		    self.ui:setTableViewDataSource("m_shopListView", dataTbl)
		end
	end
	local tinfo = ToolController:call("getToolInfoForLua", tonumber("213368"))
	if tinfo then
		local count = tinfo:call("getCNT")
		self.ui.m_moneyLabel:setString(count)
	end
end

function TreasureFamShopView:onConfirmBuy( params )
    local tbl = dictToLuaTable(params)
    dump(tbl, "TreasureFamShopView:onConfirmBuy")
    if tbl.shopId and tbl.count then
        ShopItemController:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
    end
end

function TreasureFamShopView:update( dt )
	local now = getTimeStamp()
	local remainTime = self.m_endTime - now
	if remainTime > 0 then
		self.ui.m_timeLabel:setString(CC_SECTOA(remainTime))
	else 
		self.m_endTime = self.m_endTime + self.m_addTime
	end
end

function TreasureFamShopView:onEnter(  )
	ShopItemController:getSellItem("25")
	self:refreshView()
    registerScriptObserver(self, self.setShopData, ShopItemController.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.setShopData, ShopItemController.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.onConfirmBuy, "TreasureFam_BuyConfirm")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	-- registerScriptObserver(self, self.setShopData, "treasure_fam_shop_refresh")
	registerScriptObserver(self, self.setManagerData, "treasure_fam_shopView_refresh")

end

function TreasureFamShopView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	unregisterScriptObserver(self, ShopItemController.m_getShopItemnotifyKey)
	unregisterScriptObserver(self, ShopItemController.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, "TreasureFam_BuyConfirm")
	unregisterScriptObserver(self, "treasure_fam_shopView_refresh")

end

--从获取途径打开商店时需要获取部分数据
function TreasureFamShopView:setManagerData(params)
	local tbl = dictToLuaTable(params)
	local maxLevel = tbl.maxLevel
	local currentLevel = tbl.currentLevel
	local totalCollection = tbl.totalCollection
	local totalRob = tbl.totalRob
	TreasureFamManager:setMaxLevel(tonumber(maxLevel))
	TreasureFamManager:setCurResetTimes(tonumber(tbl.resetTimes))
	TreasureFamManager:setCollectionEndTime(tonumber(tbl.collectionEndTime))
end

function TreasureFamShopView:onTouchBegan( x,y )
	return true	
end

function TreasureFamShopView:onTouchMoved( x,y )
	
end

function TreasureFamShopView:onTouchEnded( x,y )
	
end

return TreasureFamShopView