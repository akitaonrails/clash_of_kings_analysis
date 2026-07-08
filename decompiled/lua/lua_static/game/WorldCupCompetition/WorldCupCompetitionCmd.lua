
local WorldCupCompetitionCmd = class('WorldCupCompetitionCmd')
require("CommonLib.Network.NetworkConnector")

local function asResponseTable(tbl)
	if type(tbl) ~= "table" then
		return {}
	end
	return tbl
end

function WorldCupCompetitionCmd:ctor()
    self.control = OLegendItemController:getInstance()
end



function WorldCupCompetitionCmd:reqMsatchGuessInfo(type)
	utils.requestServer('fifa2026WorldCupGuess.match_guess_info', nil, nil, function ( tbl )
		tbl = asResponseTable(tbl)
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		gNotifierCenter:trigger("fifa2026WorldCupGuess.match_guess_info", tbl)
		--CCSafeNotificationCenter:postNotification("fifa2026WorldCupGuess.match_guess_info", luaTableToDict(tbl))
	end )
end

-- guess：matchId -> 选项（如 "HOME" / "DRAR" / "AWAY"）。requestServer 里会 put 到 CCDictionary。
-- luaTableToDict 底层 luaval_to_dictionary 只接受「字符串 key」，数字 key 会被丢弃，故在 Lua 侧先 tostring。
function WorldCupCompetitionCmd:reqMatchGuess(num, guess)
	local guessObj = guess
	if type(guess) == "table" then
		local t = {}
		for k, v in pairs(guess) do
			t[tostring(k)] = v
		end
		guessObj = luaTableToDict(t)
	elseif guessObj == nil then
		guessObj = luaTableToDict({})
	end
	utils.requestServer('fifa2026WorldCupGuess.match_guess', {{"num", CCInteger:create(tonumber(num) or 0)}, {"guess", guessObj}}, nil, function ( tbl )
		tbl = asResponseTable(tbl)
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		gNotifierCenter:trigger("fifa2026WorldCupGuess.match_guess", tbl)
		--CCSafeNotificationCenter:postNotification("fifa2026WorldCupGuess.match_guess", luaTableToDict(tbl))
	end )
end

function WorldCupCompetitionCmd:reqChampionInfo()
	utils.requestServer('fifa2026WorldCupGuess.champion_info', nil, nil, function ( tbl )
		tbl = asResponseTable(tbl)
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		gNotifierCenter:trigger("fifa2026WorldCupGuess.champion_info", tbl)
		
	end )
end

function WorldCupCompetitionCmd:reqChampionGuess(code)
	utils.requestServer('fifa2026WorldCupGuess.champion', {{"code", CCString:create(code)}}, nil, function ( tbl )
		tbl = asResponseTable(tbl)
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		gNotifierCenter:trigger("fifa2026WorldCupGuess.champion", tbl)
		
	end )
end

function WorldCupCompetitionCmd:reqChampionGuessbetRecord(code)
	utils.requestServer('fifa2026WorldCupGuess.betRecord', nil, nil, function ( tbl )
		tbl = asResponseTable(tbl)
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		gNotifierCenter:trigger("fifa2026WorldCupGuess.betRecord", tbl)
		
	end )
end

function WorldCupCompetitionCmd:reqChampionGuessbetRank(page,pageSize)
	utils.requestServer('fifa2026WorldCupGuess.rank', {{"page", CCInteger:create(page)},{"pageSize", CCInteger:create(pageSize)}}, nil, function ( tbl )
		tbl = asResponseTable(tbl)
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
		gNotifierCenter:trigger("fifa2026WorldCupGuess.rank", tbl)
		
	end )
end

function WorldCupCompetitionCmd:reqChampionGuessbetResults(code)
	utils.requestServer('fifa2026WorldCupGuess.showMatchResults', nil, nil, function ( tbl )
		tbl = asResponseTable(tbl)
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
	
		gNotifierCenter:trigger("fifa2026WorldCupGuess.showMatchResults", tbl)
		
	end )
end

function WorldCupCompetitionCmd:reqChampionGuessShop(mallId)
	utils.requestServer('mall.data', {{"mallId", CCString:create(mallId)}}, nil, function ( tbl )
		tbl = asResponseTable(tbl)
		if tbl.errorCode then
			CCCommonUtilsForLua:call("flyText", tbl.errorCode)
			return
		end
	
		gNotifierCenter:trigger("fifa2026WorldCupGuess.mall.data", tbl)
		
	end )
end


return WorldCupCompetitionCmd

