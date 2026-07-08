local ShopItemController = Drequire("game.shop.ShopItemController").new()
local message = "ShaLuShopBuy_Message"

local AllStoreShaLuView = class("AllStoreShaLuView", function()
    return cc.Layer:create()
end)

function AllStoreShaLuView:create(viewSize)
 local view = AllStoreShaLuView.new()
    Drequire("game.shop.shaLuShop.AllStoreShaLuView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function AllStoreShaLuView:initView()
	self.ui.m_timeWords:setString(getLang("102164"))
    return true
end

function AllStoreShaLuView:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.onBuyClicked, message)
    registerScriptObserver(self, self.getDataBack, ShopItemController.m_getShopItemnotifyKey)
    registerScriptObserver(self, self.getDataBack, ShopItemController.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.updateView, MSG_TOOL_CHANGE)
    registerScriptObserver(self, self.updateView, "refresh_shalu_view")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    ShopItemController:getSellItem("26")
end

function AllStoreShaLuView:onExit()
    unregisterScriptObserver(self, message)
    unregisterScriptObserver(self, ShopItemController.m_getShopItemnotifyKey)
    unregisterScriptObserver(self, ShopItemController.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    unregisterScriptObserver(self, "refresh_shalu_view")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end


function AllStoreShaLuView:update(dt)
    if self.sourceData then
        local now = GlobalData:call("getTimeStamp")
        for k, v in ipairs(self.sourceData) do
            if v.m_nextFlushTime > 0 and v.m_totalBuy > 0 then
                local remain = v.m_nextFlushTime - now
                --延迟一秒请求数据
                local delay = 1
                if (math.floor(remain) + delay == 0) then
                -- self.m_info.m_nextFlushTime = self.m_info.m_nextFlushTime + self.m_info.m_times_refresh * 24 * 60 * 60
                    ShopItemController:getSellItem("26")
                    break
                end
            end
        end
    end
end

function AllStoreShaLuView:updateView()
    if not ShopItemController.m_shoppingMallCurrency then
        ShopItemController.m_shoppingMallCurrency = "214292;214293"
    end
    local costGoodsStr = string.split(ShopItemController.m_shoppingMallCurrency, ";")
    local num = 0
    for k,v in pairs(costGoodsStr) do
        local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", v, "icon")..".png"
        local goldSpr = CCLoadSprite:call("createSprite", iconName)
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(v))
        if goldSpr then
            CCCommonUtilsForLua:setSpriteMaxSize(goldSpr, 40, true)
            if num == 0 then
                self.ui.m_bPicNode:addChild(goldSpr)
                self.ui.m_bNumLabel:setString(tinfo and tinfo:call("getCNT") or 0)
            elseif num == 1 then
                self.ui.m_rPicNode:addChild(goldSpr)
                self.ui.m_rNumLabel:setString(tinfo and tinfo:call("getCNT") or 0)
            elseif num == 2 then
                self.ui.m_sPicNode:addChild(goldSpr)
                self.ui.m_sNumLabel:setString(tinfo and tinfo:call("getCNT") or 0)
            end
            num = num + 1
        end
    end
end

function AllStoreShaLuView:onBuyClicked( dict )
	local tbl = dictToLuaTable(dict)
	if tbl.shopId and tbl.count then
		ShopItemController:buyShopItem(tostring(tbl.shopId), tonumber(tbl.count))
	end
end

function AllStoreShaLuView:getDataBack( tbl )
	local shopTbl = ShopItemController:getShopItemInfo()
	dump(shopTbl, "AllStoreShaLuView:getDataBack+++")
    local dataTbl = {}
    if shopTbl then
	    for k,v in pairs(shopTbl) do
	    	if v.m_sale_type and tonumber(v.m_sale_type) == 26 then
	    		table.insert(dataTbl , v)
	    	end
	    end
	    if dataTbl then 
            table.sort(dataTbl, function(a, b) return a.m_display > b.m_display end)
            local offset
            if self.initdone then
                offset = self.ui.m_listTableView:getContentOffset()
            end
            self.ui:setTableViewDataSource("m_listTableView", dataTbl)
            if offset then
                self.ui.m_listTableView:setContentOffset(offset)
            end
            self.sourceData = dataTbl
            self.initdone = true
            local data = dataTbl[1]
		    if data and data.m_beginTime then 
		    	self.endTime = data.m_beginTime + 7*24*60*60*1000
		    	self:update()
		    end
		end
	end
end

return AllStoreShaLuView