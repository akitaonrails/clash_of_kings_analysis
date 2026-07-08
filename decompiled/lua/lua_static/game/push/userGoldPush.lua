local function handleUserGoldPush( dict )
	if nil == dict then
		return
	end

	if dict:objectForKey("gold") == nil then
		return
	end

	local gold = dict:valueForKey("gold"):intValue()
	GlobalData:call("shared"):getProperty("playerInfo"):setProperty("gold", gold)
	CCSafeNotificationCenter:postNotification("city_resources_update")
end

return handleUserGoldPush