---新海域排行控制类
local TGKRankMgr = class("TGKRankMgr",require("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeMgr"))

local _instance = _instance or nil
function TGKRankMgr.getInstance()
	if _instance == nil then
		_instance = TGKRankMgr.new()
	end
	return _instance
end

function TGKRankMgr:ctor()
	self.m_refreshViewEvent = utils.getEventClass():new()
    self.m_refreshPageDataEvent = utils.getEventClass():new()
    self.m_setAnonymousStateEvent = utils.getEventClass():new()
end

function TGKRankMgr:requestInfo( params )

	
		utils.requestServer("theme_activity_score_competition.rank", {{"npc",CCString:create(params.spePara.npcId)},{"page",CCInteger:create(params.page)}}, nil, function ( tbl )
			self.m_refreshViewEvent:emit(tbl)
		end ) 
	
end

function TGKRankMgr:requestPageInfo(params)

	utils.requestServer("theme_activity_score_competition.rank", {{"npc",CCString:create(params.spePara.npcId)},{"page",CCInteger:create(params.page)}}, nil, function ( tbl )
		self.m_refreshViewEvent:emit(tbl)
	end ) 
end

function TGKRankMgr:reqSetAnonymousState(params, show_state)
    -- utils.requestServer( 'syncRank.anonymous', { 
    --     {"rankKey",CCString:create(params.type)},
    --     {"selfId",CCString:create(params.selfId)},
    --     {"rankType",CCString:create(params.group)},
    --     {"state",CCBool:create(show_state)},}, nil, function ( tbl )
	-- 	self.m_setAnonymousStateEvent:emit(tbl)
	-- end )
end

return TGKRankMgr