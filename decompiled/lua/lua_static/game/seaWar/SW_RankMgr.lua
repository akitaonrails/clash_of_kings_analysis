---新海域排行控制类
local SW_RankMgr = class("SW_RankMgr",require("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeMgr"))

local _instance = _instance or nil
function SW_RankMgr.getInstance()
	if _instance == nil then
		_instance = SW_RankMgr.new()
	end
	return _instance
end

function SW_RankMgr:ctor()
	self.m_refreshViewEvent = utils.getEventClass():new()
    self.m_refreshPageDataEvent = utils.getEventClass():new()
    self.m_setAnonymousStateEvent = utils.getEventClass():new()
end

function SW_RankMgr:requestInfo( params )
	if params.spePara then
		local reqP = nil
		if params.spePara.pName then
			reqP = {{params.spePara.pName,CCString:create(params.spePara.pValue)}}
		end
		utils.requestServer( params.spePara.cmd, reqP, nil, function ( tbl )
			self.m_refreshViewEvent:emit(tbl)
		end ) 
	else
		utils.requestServer( 'syncRank.info', { 
			{"rankKey",CCString:create(params.type)},
			{"selfId",CCString:create(params.selfId)},
			{"rankType",CCString:create(params.group)},}, nil, function ( tbl )
			self.m_refreshViewEvent:emit(tbl)
		end )
	end
end

function SW_RankMgr:requestPageInfo(params)
	if params.spePara then
		local reqP = nil
		if params.spePara.pName then
			reqP = {{params.spePara.pName,CCString:create(params.spePara.pValue)},
					{"page",CCInteger:create(tonumber(params.page))}}
		end
		utils.requestServer( params.spePara.cmd, reqP, nil, function ( tbl )
			self.m_refreshViewEvent:emit(tbl)
		end ) 
	else
		utils.requestServer( 'syncRank.page', { 
			{"rankKey",CCString:create(params.type)},
			{"selfId",CCString:create(params.selfId)},
			{"rankType",CCString:create(params.group)},
			{"page",CCInteger:create(tonumber(params.page))},}, nil, function ( tbl )
			self.m_refreshPageDataEvent:emit(tbl.rank)
		end )
	end
end

function SW_RankMgr:reqSetAnonymousState(params, show_state)
    utils.requestServer( 'syncRank.anonymous', { 
        {"rankKey",CCString:create(params.type)},
        {"selfId",CCString:create(params.selfId)},
        {"rankType",CCString:create(params.group)},
        {"state",CCBool:create(show_state)},}, nil, function ( tbl )
		self.m_setAnonymousStateEvent:emit(tbl)
	end )
end

return SW_RankMgr