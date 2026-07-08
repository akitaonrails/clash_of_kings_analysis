--十大王国 王国榜 排行榜
local superClass = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local TenKingdomsRankRealTimeView = class("TenKingdomsRankRealTimeView", superClass)

function TenKingdomsRankRealTimeView:create(params)
    local view = TenKingdomsRankRealTimeView.new()
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(view,"CommonRankRealTimeView.ccbi", 0, viewSize, true,
        {'onSwitchBtnClick', 'onAnonymousClick', 'onRefreshButtonClick', 'onSearchButtonClick'})
    view.ctl = require("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeMgr").getInstance()
	if view:initView(params) then 
    	return view 
    end
end

function TenKingdomsRankRealTimeView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_tableNode", 
        "game.TenKingdoms.TenKingdomsRankPlayerCell",
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 10, 
		"CommonRankPlayerTblCell")

	self.m_cellDataList = {
		self:createTop3CellData(),
		self:createTitleCellData()
	}
	self:setTableViewDataSource("m_tableNode", self.m_cellDataList)
	
	
end

function TenKingdomsRankRealTimeView:createTop3CellData(tbl)
	local top3Data = {
		type = 4,
		parent = self,
		data = {
			rankList = tbl,
			luaFile = "game.TenKingdoms.TenKingdoms3PlayerNode",
		},
		config = self.config
	}
	return top3Data
end
function TenKingdomsRankRealTimeView:createTitleCellData()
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

function TenKingdomsRankRealTimeView:showRewardView(rewardTab, index, titleName, tipsDes)
	local ctl = require("game.TenKingdoms.TenKingdomsController").getInstance()
	local isDonateEnd = ctl.sendEndTime <= getTimeStamp()
	--领奖按钮可见条件：开关开启 and 捐献阶段结束 and 王国排名<=10
    local isBtnVisible = CCCommonUtilsForLua:isFunOpenByKey("ten_kingdoms_rank") and isDonateEnd  and (self.myRank > 0 and self.myRank <= 10)
    local extraParam = {btnCallBack = function ()
         ctl:reqBoxReward(2)
    end, isBtnEnabled = ctl.isRankReward == 0 ,isBtnVisible = isBtnVisible }
    local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, index, titleName, tipsDes,extraParam)
    view:setExtraPram(extraParam)
    PopupViewController:call("addPopupView", view)
    
end

return TenKingdomsRankRealTimeView