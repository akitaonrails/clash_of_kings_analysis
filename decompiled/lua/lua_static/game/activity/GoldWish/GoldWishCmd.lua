
GOLD_WISH_CMD_INFO = 'goldwish.getInfo'
GOLD_WISH_CMD_CLAIM = 'goldwish.reward'

Drequire('game.activity.GoldWish.GoldWishController')

--server 请求数据命令
-- local GoldWishCmd = class("GoldWishCmd", LuaCommandBase)
-- function GoldWishCmd:ctor ()
-- 	self.super.ctor(self, GOLD_WISH_CMD_INFO)

-- 	MyPrint("GoldWishCmd new")
-- end

local GoldWishCmd = class("GoldWishCmd", LuaCommandBase)
function GoldWishCmd.create()
    local ret = GoldWishCmd.new()
    ret:initWithName(GOLD_WISH_CMD_INFO)
	MyPrint("GoldWishCmd new")

    return ret
end

--[[
	"remainGold":long,	奖池剩余金币
	"maxGold":long,		最大
	"costGold":long,	许愿了多少
	"getGold":long,		获得了多少
]]
function GoldWishCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= GOLD_WISH_CMD_INFO then
		return false
	end
	local retData = dictToLuaTable(dict)
	if nil == retData then
		MyPrint("ERROR: GoldWishCmd:handleReceive nil == retData")
		return true
	end	
	GoldWishController.getInstance():onInfoRet(retData.params)
	return true
end

-- 许愿
local GoldWishClaimCmd = class("GoldWishClaimCmd", LuaCommandBase)

function GoldWishClaimCmd:ctor (gold)
	MyPrint("GoldWishClaimCmd new", gold)
	self.super.ctor(self, GOLD_WISH_CMD_CLAIM)
	self:putParam("costGold", CCInteger:create(tonumber(gold)))
end

--[[
	"resultCode":int, // 0 成功 1 已无剩余 2 已许过
	"remainGold":long,
	"wishGold":long
	"costGold":long,	实际许愿了多少
	"getGold":long,		获得了多少
]]
function GoldWishClaimCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= GOLD_WISH_CMD_CLAIM then
		return false
	end
	-- GameController:call("getInstance"):call("removeWaitInterface")
	local retData = dictToLuaTable(dict)
	if nil == retData then
		MyPrint("ERROR: GoldWishClaimCmd:handleReceive nil == retData")
		return true
	end
	
	GoldWishController.getInstance():onClaimRet(retData.params)
	return true
end

function createCmd (type ,param1)
	if type =="cmdGoldWish" then
		return GoldWishCmd.create()
	elseif type =="cmdGoldWishClaim" then
		return GoldWishClaimCmd.new(param1)
	else
		MyPrint("createCmd Error: not cmdType", type)
	end
end

return createCmd

