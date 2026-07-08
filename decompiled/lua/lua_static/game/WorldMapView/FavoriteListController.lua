-- local SACRIFICE_GET = "user.pray.info"
-- local SACRIFICE_BUY = "user.pray"
FavoriteListController = {}
FavoriteListController.FavoriteList = {}
FavoriteListController.MSG_WORLD_FAVO_GET = "world_favo_get"
FavoriteListController.MSG_CHECK_BTN_CHANGE = "msg_check_btn_change"

--------------------------- 拉取初始信息 Start ---------------------------
local FavoriteFetInfoCmd = class("FavoriteFetInfoCmd", LuaCommandBase)
local WORLD_GET_FAVORITE_COMMAND = "world.favo.get"
function FavoriteFetInfoCmd.create()
	local ret = FavoriteFetInfoCmd.new()
	ret:initWithName(WORLD_GET_FAVORITE_COMMAND)
	ret:putParam("server", CCInteger:create(GlobalDataCtr.getCurServerId()))
	return ret
end

function FavoriteFetInfoCmd:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	FavoriteListController.getInfoCallBack(tbl)
	return true
end
--------------------------- 拉取初始信息 End ---------------------------

-- --------------------------- 购买信息 Start ---------------------------
local FavoriteDelItemCmd = class("FavoriteDelItemCmd", LuaCommandBase)
local WORLD_DEL_FAVOR_MULTI_COMMAND = "world.favo.delme"
function FavoriteDelItemCmd.create(pArray, dArray)
	local ret = FavoriteDelItemCmd.new()
	ret:initWithName(WORLD_DEL_FAVOR_MULTI_COMMAND)
	ret:putParam("point", pArray)
	ret:putParam("server", dArray)

	return ret
end

function FavoriteDelItemCmd:handleReceive(dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	FavoriteListController.getDelItemCallBack(tbl)

	return true
end
------------------------- 购买信息 End ---------------------------
function FavoriteListController.favoriteListMsg(newKey, dict)
	if newKey == "initFavoriteInfo" then
		FavoriteListController.getInfo()
	elseif newKey == "isInFavorite" then
		local tbl = dictToLuaTable(dict)
		if tbl.FavoriteKey then
			local flag = false
			if FavoriteListController.FavoriteList[tbl.FavoriteKey] then
				flag = true
			end
			dict:setObject(CCBool:create(flag), "flag")
		end
	elseif newKey == "addFavorite" then
		local tbl = dictToLuaTable(dict)
		FavoriteListController.parseFavoriteItem(tbl)
		CCSafeNotificationCenter:call("postNotification", FavoriteListController.MSG_WORLD_FAVO_GET)
	elseif newKey == "MoveToViewcreate" then
		local view = Drequire("game.WorldMapView.MoveToView"):create()
		PopupViewController:addPopupView(view)
	end
end

function FavoriteListController.getFavoriteKey(serverId, index)
	return serverId * 10000000 + index;
end

function FavoriteListController.getInfo(callBack)
	local cmd = FavoriteFetInfoCmd.create()
	cmd:send()
end

function FavoriteListController.purge()
	FavoriteListController.FavoriteList = {}
end

function FavoriteListController.parseFavoriteItem(info)
	local tbl = {}
	local index = tonumber(info.point)
	tbl.point = WorldController:call("getPointByIndex", index)
	tbl.name = info.name
	tbl.type = tonumber(info.type)
	tbl.index = index
	tbl.isNew = false
	tbl.serverId = tonumber(info.server) or 0
	tbl.createTime = tonumber(info.createTime) or 0
	tbl.cityType = tonumber(info.cityType) or 0
	tbl.resType = tonumber(info.resType) or 0
	tbl.serverType = tonumber(info.serverType) or 0
	local key = FavoriteListController.getFavoriteKey(tbl.serverId, index)
	FavoriteListController.FavoriteList[key] = tbl
end

function FavoriteListController.getInfoCallBack(data)
	--dump(data)
	FavoriteListController.FavoriteList = {}
	for _, info in pairs(data.favo) do
		FavoriteListController.parseFavoriteItem(info)
	end
	
	CCSafeNotificationCenter:call("postNotification", FavoriteListController.MSG_WORLD_FAVO_GET)
end

function FavoriteListController.getFavoriteList()
	return FavoriteListController.FavoriteList
end

function FavoriteListController.delItems(pArray, dArray)
	local cmd = FavoriteDelItemCmd.create(pArray, dArray)
	cmd:send()
end

function FavoriteListController.getDelItemCallBack(data)
	-- dump(FavoriteListController.FavoriteList, " tmp getDelItemCallBack ")
	for i, index in pairs(data.pointArray) do
		local serverId = tonumber(data.serverArray[i]) or 0
		local key = FavoriteListController.getFavoriteKey(serverId, tonumber(index) or 0)
		if FavoriteListController.FavoriteList[key] then
			FavoriteListController.FavoriteList[key] = nil
		end
	end
	CCSafeNotificationCenter:call("postNotification", FavoriteListController.MSG_WORLD_FAVO_GET)
end

function FavoriteListController.checkIsFavorite(tbl)
	local key = tbl.FavoriteKey
	if not key then
		key = FavoriteListController.getFavoriteKey(tbl.serverId, tbl.index)
	end
	local flag = false
	if FavoriteListController.FavoriteList[key] then
		flag = true
	end
	return flag
end

return FavoriteListController




