local GoldGroupBuyController = class("GoldGroupBuyController")

function GoldGroupBuyController:ctor()
end

function GoldGroupBuyController:getCouponData()
    if self.itemListTbl == nil then
        local itemListStr = CCCommonUtilsForLua:getPropById("99038", "k1")
        local tbl = {}
        local tmp = string.split(itemListStr, "|")
        for _, str in pairs(tmp) do
        	if str ~= "" then
        		local tmp1 = string.split(str, ";")
        		tbl[tmp1[1]] = tonumber(tmp1[2])
        	end
        end
        self.itemListTbl = tbl
    end

    self.couponTbl = {}
    if table_is_empty(self.itemListTbl or {}) then
        return nil
    end
    for itemId, value in pairs(self.itemListTbl) do
    	local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
		if tinfo then
			local count = tinfo:call("getCNT")
			if count > 0 then
				self.couponTbl[itemId] = {
					value = value,
					num = count,
				}
			end
		end
    end
    return self.couponTbl
end

function GoldGroupBuyController:getLevelDayInfo()
    self.m_showLevel = CCCommonUtilsForLua:getPropById("99038", "k2")
    self.m_showDay = CCCommonUtilsForLua:getPropById("99038", "k3")
end

return GoldGroupBuyController