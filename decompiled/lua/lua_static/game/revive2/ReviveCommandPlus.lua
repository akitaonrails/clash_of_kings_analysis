require("lua_static.initLib")
require("game.revive2.RevivePlus")

ReviveGetInfoCmd = class("ReviveGetInfoCmd", LuaCommandBase)

function ReviveGetInfoCmd.create()
	MyPrint("ReviveGetInfoCmd.create")
	local ret = ReviveGetInfoCmd.new()
	ret:initWithName("cemetery.get.info")
	ret:putParam("aaa", CCString:create("bbb"))
	return ret
end

function ReviveGetInfoCmd:handleReceive(dict)
	MyPrint("ReviveGetInfoCmd:handleReceive")
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "cemetery.get.info" then
		return false
	end
	local params = dict:objectForKey("params")

	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	if nil ~= params:objectForKey("errorCode") then
		return true
	end

	praseCemetery(params)

	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("CemeteryInfoBack"), "1")
	CCSafeNotificationCenter:comFunc("postNotification", dic1)
	return true
end

KingOpenCemeteryCmd = class("KingOpenCemeteryCmd", LuaCommandBase)

function KingOpenCemeteryCmd.create()
	MyPrint("KingOpenCemeteryCmd.create")
	local ret = KingOpenCemeteryCmd.new()
	ret:initWithName("king.open.cemetery")
	return ret
end

function KingOpenCemeteryCmd:handleReceive(dict)
	MyPrint("KingOpenCemeteryCmd:handleReceive")
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "king.open.cemetery" then
		return false
	end
	local params = dict:objectForKey("params")

	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	if nil ~= params:objectForKey("errorCode") then
		local dic1 = CCDictionary:create()
		local err = params:valueForKey("errorCode"):getCString()
		dic1:setObject(CCString:create(tostring(err)), "1")
		local perrstr = LuaController:comFunc("getLang", dic1)
		dic1:setObject(perrstr, "1")
		CCCommonUtilsForLua:comFunc("flyText", dic1)
		return true
	end

	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("KingOpenCemeteryBack"), "1")
	dic1:setObject(params, "2")
	CCSafeNotificationCenter:comFunc("postNotification", dic1)
	return true
end

-- cemetery.get.ranking
CemeteryGetRankingCmd = class("CemeteryGetRankingCmd", LuaCommandBase)

function CemeteryGetRankingCmd.create()
	MyPrint("CemeteryGetRankingCmd.create")
	local ret = CemeteryGetRankingCmd.new()
	ret:initWithName("cemetery.get.ranking")
	return ret
end

function CemeteryGetRankingCmd:handleReceive(dict)
	MyPrint("CemeteryGetRankingCmd:handleReceive")
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "cemetery.get.ranking" then
		return false
	end
	local params = dict:objectForKey("params")

	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	if nil ~= params:objectForKey("errorCode") then
		local dic1 = CCDictionary:create()
		local err = params:valueForKey("errorCode"):getCString()
		dic1:setObject(CCString:create(tostring(err)), "1")
		local perrstr = LuaController:comFunc("getLang", dic1)
		dic1:setObject(perrstr, "1")
		CCCommonUtilsForLua:comFunc("flyText", dic1)
		return true
	end

	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("CemeteryGetRankingBack"), "1")
	dic1:setObject(params, "2")
	CCSafeNotificationCenter:comFunc("postNotification", dic1)
	return true
end


-- cemetery.bless
CemeteryBlessCmd = class("CemeteryBlessCmd", LuaCommandBase)

function CemeteryBlessCmd.create()
	MyPrint("CemeteryBlessCmd.create")
	local ret = CemeteryBlessCmd.new()
	ret:initWithName("cemetery.bless")
	return ret
end

function CemeteryBlessCmd:handleReceive(dict)
	MyPrint("CemeteryBlessCmd:handleReceive")
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "cemetery.bless" then
		return false
	end
	local params = dict:objectForKey("params")

	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	if nil ~= params:objectForKey("errorCode") then
		local dic1 = CCDictionary:create()
		local err = params:valueForKey("errorCode"):getCString()
		dic1:setObject(CCString:create(tostring(err)), "1")
		local perrstr = LuaController:comFunc("getLang", dic1)
		dic1:setObject(perrstr, "1")
		CCCommonUtilsForLua:comFunc("flyText", dic1)
		return true
	end

	praseCemetery(params)

	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("CemeteryBlessBack"), "1")
	dic1:setObject(params, "2")
	CCSafeNotificationCenter:comFunc("postNotification", dic1)
	return true
end

--cemetery.king.revive
CemeteryKingReviveCmd = class("CemeteryKingReviveCmd", LuaCommandBase)

function CemeteryKingReviveCmd.create()
	MyPrint("CemeteryKingReviveCmd.create")
	local ret = CemeteryKingReviveCmd.new()
	ret:initWithName("cemetery.king.revive")
	return ret
end

function CemeteryKingReviveCmd:handleReceive(dict)
	MyPrint("CemeteryKingReviveCmd:handleReceive")
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "cemetery.king.revive" then
		return false
	end
	local params = dict:objectForKey("params")

	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	if nil ~= params:objectForKey("errorCode") then
		local dic1 = CCDictionary:create()
		local err = params:valueForKey("errorCode"):getCString()
		dic1:setObject(CCString:create(tostring(err)), "1")
		local perrstr = LuaController:comFunc("getLang", dic1)
		dic1:setObject(perrstr, "1")
		CCCommonUtilsForLua:comFunc("flyText", dic1)
		return true
	end

	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("CemeteryKingReviveBack"), "1")
	dic1:setObject(params, "2")
	CCSafeNotificationCenter:comFunc("postNotification", dic1)
	return true
end

-- cemetery.player.contribution
CemeteryPlayerContributionCmd = class("CemeteryPlayerContributionCmd", LuaCommandBase)

function CemeteryPlayerContributionCmd.create()
	MyPrint("CemeteryPlayerContributionCmd.create")
	local ret = CemeteryPlayerContributionCmd.new()
	ret:initWithName("cemetery.player.contribution")
	return ret
end

function CemeteryPlayerContributionCmd:handleReceive(dict)
	MyPrint("CemeteryPlayerContributionCmd:handleReceive")
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "cemetery.player.contribution" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	if nil ~= params:objectForKey("errorCode") then
		local dic1 = CCDictionary:create()
		local err = params:valueForKey("errorCode"):getCString()
		dic1:setObject(CCString:create(tostring(err)), "1")
		local perrstr = LuaController:comFunc("getLang", dic1)
		dic1:setObject(perrstr, "1")
		CCCommonUtilsForLua:comFunc("flyText", dic1)
		return true
	end

	praseCemetery(params)

	local used = false
	local dic0 = CCDictionary:create()
	local propId = 212068
    dic0:setObject(CCInteger:create(tonumber(propId)),"1");
    local tInfo = ToolController:comFunc("getToolInfoForLua",dic0)
    if tInfo ~= nil then
        local cnt = tInfo:comFunc("getCNT",0):getValue()
        if cnt > 0 then
            cnt = cnt - 1
            dic0:setObject(CCInteger:create(tonumber(cnt)),"1")
            tInfo:comFunc("setCNT",dic0)
            used = true
        end
    end

    if not used then
    	local dic0 = CCDictionary:create()
		local propId = 200066
		dic0:setObject(CCInteger:create(tonumber(propId)),"1");
		local tInfo = ToolController:comFunc("getToolInfoForLua",dic0)
		if tInfo ~= nil then
		    local cnt = tInfo:comFunc("getCNT",0):getValue()
		    if cnt > 0 then
		        cnt = cnt - 1
		        dic0:setObject(CCInteger:create(tonumber(cnt)),"1")
		        tInfo:comFunc("setCNT",dic0)
		    end
		end
    end

	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("CemeteryPlayerContributionBack"), "1")
	dic1:setObject(params, "2")
	CCSafeNotificationCenter:comFunc("postNotification", dic1)
	return true
end

-- cemetery.player.click.revive
CemeteryPlayerClickReviveCmd = class("CemeteryPlayerClickReviveCmd", LuaCommandBase)

function CemeteryPlayerClickReviveCmd.create()
	MyPrint("CemeteryPlayerClickReviveCmd.create")
	local ret = CemeteryPlayerClickReviveCmd.new()
	ret:initWithName("cemetery.player.click.revive")
	return ret
end

function CemeteryPlayerClickReviveCmd:handleReceive(dict)
	MyPrint("CemeteryPlayerClickReviveCmd:handleReceive")
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "cemetery.player.click.revive" then
		return false
	end
	local params = dict:objectForKey("params")

	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	if nil ~= params:objectForKey("errorCode") then
		local dic1 = CCDictionary:create()
		local err = params:valueForKey("errorCode"):getCString()
		dic1:setObject(CCString:create(tostring(err)), "1")
		local perrstr = LuaController:comFunc("getLang", dic1)
		dic1:setObject(perrstr, "1")
		CCCommonUtilsForLua:comFunc("flyText", dic1)
		return true
	end

	praseCemetery(params)

	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("CemeteryPlayerClickReviveBack"), "1")
	dic1:setObject(params, "2")
	CCSafeNotificationCenter:comFunc("postNotification", dic1)
	return true
end
--召回免费流亡者
ReviveFreeCmd = class("ReviveFreeCmd", LuaCommandBase)
function ReviveFreeCmd.create()
	MyPrint("ReviveFreeCmd.create")
	local ret = ReviveFreeCmd.new()
	ret:initWithName("cemetery.revivefree")
	return ret
end

function ReviveFreeCmd:handleReceive(dict)
	MyPrint("ReviveFreeCmd:handleReceive")
	if nil == dict then
		MyPrint("ReviveFreeCmd:handleReceive 1")
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "cemetery.revivefree" then
		MyPrint("ReviveFreeCmd:handleReceive 2")
		return false
	end
	local params = dict:objectForKey("params")

	if nil == params then
		MyPrint("ReviveFreeCmd:handleReceive 3")
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	if nil ~= params:objectForKey("errorCode") then
		MyPrint("ReviveFreeCmd:handleReceive 4")
		return true
	end
	MyPrint("ReviveFreeCmd:handleReceive 5")

	praseCemetery(params)

	local tmpData1 = dictToLuaTable(params)
    if tmpData1["armyObject"] ~= nil then
    	MyPrint("ReviveFreeCmd:handleReceive 6")
        for k1,v1 in pairs(tmpData1["armyObject"]) do
            MyPrint("player.click.revive army " .. k1 .. " , " .. v1)
            if tonumber(v1) > 0 then
            	local dic0  = CCDictionary:create()
                dic0:setObject(CCString:create(tostring(k1)),"1")
                local armyInfo = GlobalData:comFunc("getArmyInfoById",dic0)
                -- local armyInfo = GlobalData:shared():getArmyInfoById(tostring(k1))
                MyPrint("armyInfo .... ")
                MyPrint(armyInfo)
                if armyInfo ~= nil then
                    armyInfo.free = tonumber(v1)
                end
            end
        end
    end
    MyPrint("ReviveFreeCmd:handleReceive 7")

	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("ReviveFreeBack"), "1")
	dic1:setObject(params, "2")
	CCSafeNotificationCenter:comFunc("postNotification", dic1)
	return true
end

-------------------------一键召回-------------------------
ReviveQuick = class("ReviveQuick", LuaCommandBase)
function ReviveQuick.create()
	MyPrint("ReviveQuick.create")
	local ret = ReviveQuick.new()
	ret:initWithName("cemetery.revivequick")
	return ret
end

function ReviveQuick:handleReceive(dict)
	MyPrint("ReviveQuick:handleReceive")
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "cemetery.revivequick" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	if nil ~= params:objectForKey("errorCode") then
		local dic1 = CCDictionary:create()
		local err = params:valueForKey("errorCode"):getCString()
		dic1:setObject(CCString:create(tostring(err)), "1")
		local perrstr = LuaController:comFunc("getLang", dic1)
		dic1:setObject(perrstr, "1")
		CCCommonUtilsForLua:comFunc("flyText", dic1)
		return true
	end

	praseCemetery(params)

	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create("CemeteryPlayerClickReviveBack"), "1")
	dic1:setObject(params, "2")
	CCSafeNotificationCenter:comFunc("postNotification", dic1)
	return true
end

