local TournamentControllerInst = TournamentControllerInst
local superClass =  utils.getReqMultiRewardClass()
local RacingRankRewardPreview = class("RacingRankRewardPreview",  superClass)

function RacingRankRewardPreview:create(previewData,ctr)
	TournamentControllerInst = ctr
    local view = RacingRankRewardPreview.new()
    Drequire("game.tournament.RacingRankRewardPreview_ui"):create(view, 0)
    if view:initView(previewData) then return view end
end

function RacingRankRewardPreview:onEnter()
	superClass.onEnter(self)
end

function RacingRankRewardPreview:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function RacingRankRewardPreview:onExit()
  	superClass.onExit(self)
end

function RacingRankRewardPreview:initView(previewData)
	

	local tType = previewData.type
	local tData = previewData.data
	self.m_localData = tData

	local ids = {}
	for _,v in ipairs(tData) do
		table.insertUnique(ids,v.season_awards)
	end
	self:startReqIds(ids)

	local stringTbl = TournamentControllerInst:getStringTbl()
	local title = tType == 1 and stringTbl.MeiRiYuLan or stringTbl.SaiJiYuLan
	self.ui.m_titleTxt:setString(getLang(title))
	
	self.ui:setTableViewDataSource("m_contentTable", tData)
	self:registerTouchFuncs()
    return true
end

function RacingRankRewardPreview:onGetRewardDetailBack( data,call_type )
	for _,v in ipairs(data) do
		local f = table.findAll(self.m_localData,function ( cur )
			return cur.season_awards == v.id
		end)
		for _,v1 in ipairs(f) do
			v1.season_awards_data = v.data
		end
	end
	self.ui:setTableViewDataSource("m_contentTable", self.m_localData)
end

function RacingRankRewardPreview:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function RacingRankRewardPreview:onTouchMoved(x, y)

end

function RacingRankRewardPreview:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

return RacingRankRewardPreview