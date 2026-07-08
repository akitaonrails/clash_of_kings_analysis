local RacingRankRewardPreviewCell = class("RacingRankRewardPreviewCell", cc.Layer)

function RacingRankRewardPreviewCell:ctor()
end
   

function RacingRankRewardPreviewCell:create()
    local view = RacingRankRewardPreviewCell.new()
    Drequire("game.tournament.RacingRankRewardPreviewCell_ui"):create(view, 0)
    if view:initView() then return view end
end

function RacingRankRewardPreviewCell:onEnter()

end

function RacingRankRewardPreviewCell:onExit()
end

function RacingRankRewardPreviewCell:initView(info,idx)
    return true
end

function RacingRankRewardPreviewCell:refreshCell( info,idx )
	self.m_cur_season_awards = info.season_awards
	self.ui.m_text1:setString(getLang(info.name))
	-- local items = TournamentControllerInst:getRewardSetById(info.season_awards)
	local tData = info.season_awards_data or self.m_season_awards_data or {}
	self.m_season_awards_data = tData

	self.ui:setTableViewDataSource("m_contentTable", tData)
end


return RacingRankRewardPreviewCell