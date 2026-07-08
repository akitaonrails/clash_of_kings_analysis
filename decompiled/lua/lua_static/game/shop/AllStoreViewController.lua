local AllStoreViewController = class("AllStoreViewController")

function AllStoreViewController:isSubShopOpenByType(type)
	local ret = false
	local xmlDataRule = CCCommonUtilsForLua:getGroupByKey("mall_integration")
	for i, data in pairs(xmlDataRule) do
		if data.type == type then
			ret = true
		end
	end

	return ret
end

return AllStoreViewController