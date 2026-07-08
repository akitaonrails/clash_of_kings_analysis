--厉兵秣马活动 王国榜 排行榜
local superClass = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local TroopsTranningRankRealTimeView = class("TroopsTranningRankRealTimeView", superClass)

function TroopsTranningRankRealTimeView:create(params)
    local view = TroopsTranningRankRealTimeView.new()
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(view,"CommonRankRealTimeView.ccbi", 0, viewSize, true,
        {'onSwitchBtnClick', 'onAnonymousClick', 'onRefreshButtonClick', 'onSearchButtonClick',"onClickRankReward"})
    view.ctl = require("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeMgr").getInstance()
	if view:initView(params) then 
    	return view 
    end
end

function TroopsTranningRankRealTimeView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_tableNode", 
        "game.troopsTranningRank.TroopsTranningRankPlayerCell",
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 10, 
		"CommonRankPlayerTblCell")

	self.m_cellDataList = {
		self:createTop3CellData(),
		self:createTitleCellData()
	}
	self:setTableViewDataSource("m_tableNode", self.m_cellDataList)
	 self.controller = require("game.troopsTranningRank.TroopsTranningRankController").getInstance()
	self.ui.m_btnReward:setVisible(self.controller:isCanGetReward())
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnReward,getLang("623211"))
end


function TroopsTranningRankRealTimeView:createTop3CellData(tbl)
	local top3Data = {
		type = 4,
		parent = self,
		data = {
			rankList = tbl,
			luaFile = "game.troopsTranningRank.TroopsTranning3PlayerNode",
		},
		config = self.config
	}
	return top3Data
end
function TroopsTranningRankRealTimeView:createTitleCellData()
	local titleInfo = string.split(self.config:getColumnTitle() or "108101;182091;102139", ";")
	local dialogId1 = titleInfo[1] or "108101" -- 108101=领主
	local dialogId2 = titleInfo[2] or "182091" -- 182091=本期积分
	local dialogId3 = titleInfo[3] or "102139" -- 102139=奖励

	local titleCellData = {
		type = 3,
		parent = self,
		data = {
			name = getLang(dialogId1),
			power = getLang(dialogId2),
			server = getLang(dialogId3),
			tips = ""
		},
		config = self.config
	}
	return titleCellData
end

function TroopsTranningRankRealTimeView:onClickRankReward()
	self.ui.m_btnReward:setEnabled(false)
	self.controller:reqGetRankReward(function ()
		self.ui.m_btnReward:setVisible(false)
	end)
end

return TroopsTranningRankRealTimeView