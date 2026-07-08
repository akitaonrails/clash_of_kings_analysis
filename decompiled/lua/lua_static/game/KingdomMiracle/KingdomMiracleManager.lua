KingdomMiracleManager = KingdomMiracleManager or {}

-- 奇迹数据结构：
-- name        奇迹名字 默认为空
-- level       奇迹等级
-- maxdef      奇迹最大建筑值
-- curdef      奇迹当前建筑值
-- state       奇迹状态 对应KingdomMiracleManager的KingdomMiracleState
-- skin        奇迹皮肤 默认为空
-- speed       奇迹建筑值增减速度
-- updatetime  奇迹建筑值增减结束时间戳
-- owner       奇迹归属方服务器id
-- occupy      奇迹占领方服务器id
-- maxcontains 奇迹可容纳兵力最大上限
-- grid        奇迹地格范围

-- A/D建筑数据结构：
-- state       奇迹状态 对应KingdomMiracleManager的KingdomMiracleState
-- owner       奇迹归属方服务器id
-- grid        奇迹地格范围

-- 哨塔数据结构:
-- owner       哨塔归属方服务器id
-- allianceid  哨塔归属方联盟id

KingdomMiracleState = { -- 奇迹状态
	Initing = 0, -- 初始化状态：服务器发通知装备创建王国奇迹(客户端不需要用到此状态)
	Creating = 1, -- 创建中：如果开关关闭奇迹也处于此状态
	Defending = 2, -- 防御中：奇迹内没有兵或者奇迹内有兵且建筑值已满(类似联盟建筑的驻守中和未驻守状态合二为一)
	Fixing = 3, -- 修理中
	Destroying = 4, -- 摧毁中
	Protecting = 5, -- 保护中：奇迹处于保护状态，恢复部分建筑值，远征期到非远征期的过渡状态
}

-------------------------------------------- 获取奇迹详情协议 --------------------------------------------
local MIRACLE_DETAIL_COMMAND = "miracle.detail"
local MIRACLE_GETDATA = "miracle_get_data"
local MiracleDetailCommand = class("MiracleDetailCommand", LuaCommandBase)

function MiracleDetailCommand.create(worldId)
    local ret = MiracleDetailCommand.new()
    ret:putParam("worldid", CCInteger:create(worldId))
    ret:initWithName(MIRACLE_DETAIL_COMMAND)
    return ret
end

function MiracleDetailCommand:handleReceive(dict)
	MyPrint("MiracleDetailCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MIRACLE_DETAIL_COMMAND then
    	MyPrint("MiracleDetailCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("MiracleDetailCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"MiracleDetailCommand tbl")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    CCSafeNotificationCenter:call("postNotification", MIRACLE_GETDATA, params)
    return true
end
-------------------------------------------- 获取奇迹详情协议 --------------------------------------------

-------------------------------------------- 奇迹内驻守玩家遣返协议 --------------------------------------------
local MIRACLE_MEMBER_RETREAT_COMMAND = "kingdom.member.retreat.building"
local MiracleMemberRetreatCommand = class("MiracleMemberRetreatCommand", LuaCommandBase)

function MiracleMemberRetreatCommand.create(uuid)
    local ret = MiracleMemberRetreatCommand.new()
    ret:putParam("uuid", CCString:create(uuid))
    ret:initWithName(MIRACLE_MEMBER_RETREAT_COMMAND)
    return ret
end

function MiracleMemberRetreatCommand:handleReceive(dict)
	MyPrint("MiracleMemberRetreatCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MIRACLE_MEMBER_RETREAT_COMMAND then
    	MyPrint("MiracleMemberRetreatCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("MiracleMemberRetreatCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"MiracleMemberRetreatCommand tbl")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    return true
end
-------------------------------------------- 奇迹内驻守玩家遣返协议 --------------------------------------------

-------------------------------------------- 奇迹改名检查协议 --------------------------------------------
local MIRACLE_CHECK_NAME_COMMAND = "pvp.kingdom.miracle.name.check"
local MiracleCheckNameCommand = class("MiracleCheckNameCommand", LuaCommandBase)

function MiracleCheckNameCommand.create(name,worldId)
    local ret = MiracleCheckNameCommand.new()
    ret:putParam("nickName", CCString:create(name))
    ret:putParam("worldid", CCInteger:create(worldId))
    ret:initWithName(MIRACLE_CHECK_NAME_COMMAND)
    return ret
end

function MiracleCheckNameCommand:handleReceive(dict)
	MyPrint("MiracleCheckNameCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MIRACLE_CHECK_NAME_COMMAND then
    	MyPrint("MiracleCheckNameCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("MiracleCheckNameCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"MiracleCheckNameCommand tbl")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    CCSafeNotificationCenter:call("postNotification", "msg_nickname_checked", params)
    return true
end
-------------------------------------------- 奇迹改名检查协议 --------------------------------------------

-------------------------------------------- 奇迹改名协议 --------------------------------------------
local MIRACLE_CHANGE_NAME_COMMAND = "pvp.kingdom.miracle.name.set"
local MiracleChangeNameCommand = class("MiracleChangeNameCommand", LuaCommandBase)

function MiracleChangeNameCommand.create(name,worldId)
    local ret = MiracleChangeNameCommand.new()
    ret:putParam("nickName", CCString:create(name))
    ret:putParam("worldid", CCInteger:create(worldId))
    ret:initWithName(MIRACLE_CHANGE_NAME_COMMAND)
    return ret
end

function MiracleChangeNameCommand:handleReceive(dict)
	MyPrint("MiracleChangeNameCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MIRACLE_CHANGE_NAME_COMMAND then
    	MyPrint("MiracleChangeNameCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("MiracleChangeNameCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"MiracleChangeNameCommand tbl")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    if tbl.gold ~= nil then
    	dump(tbl.gold, "MiracleChangeNameCommand refresh gold ")
		local nowGold = tonumber(tbl.gold)
		local playerInfo = GlobalData:call("getPlayerInfo")
		if playerInfo ~= nil then
			playerInfo:setProperty("gold", nowGold)
			CCSafeNotificationCenter:postNotification("city_resources_update")
		end
	end
    CCSafeNotificationCenter:call("postNotification", "msg_nickname_changed", params)
    return true
end
-------------------------------------------- 奇迹改名协议 --------------------------------------------

-------------------------------------------- 其他服拆除详情 --------------------------------------------
local MiracleOtherDetailCommand = class("MiracleOtherDetailCommand", LuaCommandBase)

function MiracleOtherDetailCommand.create(worldId)
    local ret = MiracleOtherDetailCommand.new()
    ret:putParam("worldId", CCInteger:create(atoi(worldId)))
    ret:initWithName("miracle.otherDetail")
    return ret
end

function MiracleOtherDetailCommand:handleReceive(dict)
    Dprint("MiracleOtherDetailCommand:handleReceive")
	
	local tbl, params = self:parseMsg(dict, true)
    Dprint("MiracleOtherDetailCommand:handleReceive | parse tbl=", tbl)
    if type(tbl) == "boolean" then
        return tbl
    end
    
    CCSafeNotificationCenter:call("postNotification", "OtherDetailView:updateView", params)
    return true
end
-------------------------------------------- 其他服拆除详情 --------------------------------------------

function KingdomMiracleManager.getMiracleDetail(worldId)
	local MiracleDetailCommand = MiracleDetailCommand.create(worldId)
    MiracleDetailCommand:send()
end

function KingdomMiracleManager.retreatMiracleMember(uuid)
	local MiracleMemberRetreatCommand = MiracleMemberRetreatCommand.create(uuid)
	MiracleMemberRetreatCommand:send()
end

function KingdomMiracleManager.checkMiracleName(name,worldId)
    local MiracleCheckNameCommand = MiracleCheckNameCommand.create(name,worldId)
    MiracleCheckNameCommand:send()
end

function KingdomMiracleManager.changeMiraclName(name,worldId)
    local MiracleChangeNameCommand = MiracleChangeNameCommand.create(name,worldId)
    MiracleChangeNameCommand:send()
end

function KingdomMiracleManager.getOtherDetail(worldId)
    local MiracleOtherDetailCmd = MiracleOtherDetailCommand.create(worldId)
    MiracleOtherDetailCmd:send()
end

return KingdomMiracleManager