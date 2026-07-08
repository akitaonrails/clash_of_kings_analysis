--------------------------- 英雄复活 Start --------------------------------

local HeroQuickReliveCmd = class("HeroQuickReliveCmd", LuaCommandBase)

function HeroQuickReliveCmd:create( heroId )
	-- MyPrint("HeroQuickReliveCmd:create", heroId)
	-- dump(heroId,"HeroQuickReliveCmd:create")
	local ret = HeroQuickReliveCmd.new()
	ret:initWithName("robgeneral.quickrelive")
	ret:putParam("generalid", CCString:create(tostring(heroId)))
	return ret
end

function HeroQuickReliveCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "robgeneral.quickrelive" then
		return false
	end
	-- dump(heroId,"HeroQuickReliveCmd:handleReceive", dict)
	-- MyPrint("HeroQuickReliveCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		dump("HeroQuickReliveCmd.create no params...")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		dump("HeroQuickReliveCmd.create errorCode...")
		LuaController:flyHint("", "", getLang(tbl.errorCode))
		return true
	end	

	HeroManager.initHeroInfo(params)
	CCSafeNotificationCenter:call("postNotification", "hero_info_refresh")
	return true
end

return HeroQuickReliveCmd
--------------------------- 英雄复活 End ----------------------------------

