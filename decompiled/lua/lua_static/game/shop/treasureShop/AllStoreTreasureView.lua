local ShopItemController = Drequire("game.shop.ShopItemController").new()
local message = "TreasureFam_BuyConfirm"

local AllStoreTreasureView = class("AllStoreTreasureView", function()
    return cc.Layer:create()
end)

function AllStoreTreasureView:create(viewSize)
    local view = AllStoreTreasureView.new()
    Drequire("game.shop.treasureShop.AllStoreTreasureView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function AllStoreTreasureView:initView(  )
	TreasureFamManager:getTreasureFamInfo()
	return true
end

function AllStoreTreasureView:setShopData(  )
	local shopTbl = ShopItemController:getShopItemInfo()
	if not shopTbl[1] then return end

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
	for k,v in pairs(shopTbl) do
		if v.m_sale_type and tonumber(v.m_sale_type) == 25 then
			table.insert(dataTbl , v)
		end
	end
	if dataTbl then 
		table.sort(dataTbl, function(a, b) return a.m_display > b.m_display end)
		self.ui:setTableViewDataSource("m_listTableView", dataTbl)
	end

	local tinfo = ToolController:call("getToolInfoForLua", tonumber("213368"))
	if tinfo then
		local count = tinfo:call("getCNT")
		self.ui.m_moneyLabel:setString(count)
	end
end

function AllStoreTreasureView:onConfirmBuy( params )
    local tbl = dictToLuaTable(params)
    if tbl.shopId and tbl.count then
        ShopItemController:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
    end
end

function AllStoreTreasureView:update( dt )
	if self.m_endTime then
		local now = getTimeStamp()
		local remainTime = self.m_endTime - now
		if remainTime > 0 then
			self.ui.m_timeLabel:setString(CC_SECTOA(remainTime))
		else 
			self.m_endTime = self.m_endTime + self.m_addTime
		end
	end
end

function AllStoreTreasureView:onEnter(  )
	ShopItemController:getSellItem("25")
    registerScriptObserver(self, self.setShopData, ShopItemController.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.setShopData, ShopItemController.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.onConfirmBuy, message)
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	registerScriptObserver(self, self.setManagerData, "treasure_fam_shopView_refresh")

end

function AllStoreTreasureView:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	unregisterScriptObserver(self, ShopItemController.m_getShopItemnotifyKey)
	unregisterScriptObserver(self, ShopItemController.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, message)
	unregisterScriptObserver(self, "treasure_fam_shopView_refresh")

end

--从获取途径打开商店时需要获取部分数据
function AllStoreTreasureView:setManagerData(params)
	local tbl = dictToLuaTable(params)
	local maxLevel = tbl.maxLevel
	local currentLevel = tbl.currentLevel
	local totalCollection = tbl.totalCollection
	local totalRob = tbl.totalRob
	TreasureFamManager:setMaxLevel(tonumber(maxLevel))
	TreasureFamManager:setCurResetTimes(tonumber(tbl.resetTimes))
	TreasureFamManager:setCollectionEndTime(tonumber(tbl.collectionEndTime))
end

function AllStoreTreasureView:onTouchBegan( x,y )
	return true	
end

function AllStoreTreasureView:onTouchMoved( x,y )
	
end

function AllStoreTreasureView:onTouchEnded( x,y )
	
end

return AllStoreTreasureView