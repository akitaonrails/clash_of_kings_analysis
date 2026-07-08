local VipStoreTipEventObj = {}

function VipStoreTipEventObj:canTipsEventShow( )
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local svipShop_level = playerInfo:getProperty("svipShop_level")
    if svipShop_level > 0 then
    	local SVIPPoint = playerInfo:getProperty("SVIPPoint") - VipUtil:call("getMaxSpoint")
    	if SVIPPoint == 0 then return false end

    	local maxPrice = 0
    	local tbl = ToolController:getSellItemsByScaleType("13")
		local itemList = {}
		for key, sellItem in pairs(tbl) do
			if sellItem.m_type2 == 0 then
				if sellItem.m_svip_shop_level ~= "" then
					local tmp = string.split(sellItem.m_svip_shop_level, "|")
					local down = tonumber(tmp[1])
					local up = tonumber(tmp[2]) or 666 ---666级的svip等级够了吧
        			if svipShop_level <= up or svipShop_level >= down then
        				local price = sellItem.m_value1
        				local maxCount = sellItem.m_buy_times_daily 
			            if sellItem.m_buy_times > 0 then
			                maxCount = sellItem.m_buy_times
			            end
			            local allPrice = atoi(price) * atoi(maxCount)
			            if allPrice > maxPrice then maxPrice = allPrice end
					end
				end
			end
		end
		Dprint("SVIPPoint, maxPrice", SVIPPoint, maxPrice)
		return SVIPPoint >= maxPrice
	else
		return false
	end
end

function VipStoreTipEventObj:tipsEventGoto()
	local view = Drequire("game.Vip.VipStoreView"):create(2)
	PopupViewController:addPopupInView(view)
end

return VipStoreTipEventObj