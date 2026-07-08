local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local baseView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
-- local baseView = cc.Layer
local FactionPlayerRankLayer = class('FactionPlayerRankLayer', baseView)
local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()

local REFRESH_LIMIT_TIME = 5
local REFRESH_LIMIT_TIME_TAIL = 5 * 60
local cellHeight = 92
function FactionPlayerRankLayer:create(params)
    local view = FactionPlayerRankLayer.new()
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(view,"CommonRankRealTimeView.ccbi", 0, viewSize, true,
        {'onSwitchBtnClick', 'onAnonymousClick', 'onRefreshButtonClick', 'onSearchButtonClick'})
    view.ctl = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeMgr").getInstance()
	if view:initView(params) then 
    	return view 
    end
end

function FactionPlayerRankLayer:onCleanup()
	self.ctl.m_refreshViewEvent:remove(self.onDataBack,self)
	self.ctl.m_refreshPageDataEvent:remove(self.parsePageData,self)
	self.ctl.m_setAnonymousStateEvent:remove(self.refreshAnonymousView,self)
end

function FactionPlayerRankLayer:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "AllServerRank_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
	self.m_switchSprTbl = {'rank_switch_icon.png', 'rank_trophy_icon.png'}
	local configTbl = {}
	local firstShowConfig = Drequire("game.CommonPopup.commonRank.CommonRankConfig"):create(params.id, params.name)
	table.insert(configTbl, firstShowConfig)
	self.m_configTbl = configTbl
	self.m_curConfigIdx = 1
	self.config = configTbl[self.m_curConfigIdx]

	self.rankCellNode = self.config:getRankCellNode()
	-- self.ui.m_serchNode:setVisible(true)
	self.m_pageIndex = 0
	self.m_curMaxRank = 0 -- 当前最大的排名
	self.m_isSearching = false -- 是否在查找排名
	self.m_searchingRank = 0 -- 要查找的排名
	self.pageSize = 0
	self.showSearch = true
	self.showMaxNum = true
	self.hideTop3 = params.hideTop3 or false 		-- 不显示top3模式
	self.hideRefreshBtn = params.hideRefreshBtn		-- 不显示刷新按钮
	self.hideMore = params.hideMore
	self.requestInfoCmd = params.requestInfoCmd
	self.rankType = params.rankType

	local titleTxtId = self.config:getRankTitleDialog()
	self.ui.m_titleLabel:setString(getLang(titleTxtId))
	self.ui.m_anonymousNode:setVisible(false)
	self.ui.m_refreshNode:setVisible(false)
	self.ui.m_swithNode:setVisible(false)

	self.ctl.m_refreshViewEvent:add(self.onDataBack,self)
	self.ctl.m_refreshPageDataEvent:add(self.parsePageData,self)
	self.ctl.m_setAnonymousStateEvent:add(self.refreshAnonymousView,self)
	self:initTableView()
	self:initParticle( )

	local reqParams = params.reqParams
	self.ctl:reqRankInfoWithParam(reqParams)

	self.ui.m_refreshBtn:setVisible(false)
    self.ui.m_refreshRankTxt:setVisible(false)
    -- self.ui.m_anonymousOpenLabel:setVisible(false)
	self.ui.m_searchTxt:setVisible(false)
	return true
end

function FactionPlayerRankLayer:onDataBack(tbl)
	if self.rankType ~= tbl.infoDic.rankType then
		return
	end
	if table.isNilOrEmpty(tbl) or table.isNilOrEmpty(tbl.userRanking) then
		LuaController:flyHint("", "", getLang("138130")) -- 138130=暂无记录
		GameController:call("removeWaitInterface")
		self.ui.m_anonymousNode:setVisible(false)
		return
	end
	self.ui.m_anonymousNode:setVisible(true)
	self.pageSize = 1
	self.totalPageNum = 1
	self.maxShowNum = #tbl.userRanking
	self.myRank = tonumber(tbl.selfRanking)
	self.m_isShowName = atoi(tbl.selfShowName)
	self:refreshAnonymousView()
	self:parsePageData(tbl.userRanking)

	self:refreshView()
end

function FactionPlayerRankLayer:onAnonymousClick(pSender)
	if utils.delayClickBtn( pSender, 1, true ) then
		return
	end
	if self.config and self.config:getAnonymousOpen() and self.config:getRankName() then
		local newState = self.m_isShowName == 0
		local reqParams = {
            requestInfoCmd = "clashKingdom.user.rank.anonymous",
            eventName = "m_setAnonymousStateEvent",
            rankType = self.rankType,
			state = newState,
        }
		self.ctl:reqRankInfoWithParam(reqParams)
	end
end

-- 获取奖励数据并打开奖励界面
function FactionPlayerRankLayer:getRewardDataAndOpenView()
	local myRank = self.myRank or 0
	local idx = self.m_idx or 1
	local found = false
	local index = 0
	local rewardTab = {}
	local rewardDouble = FactionCtrlIns:checkCurHasEffect("6955")--占领和杀敌双倍
	if not rewardDouble then
		if self.rankType == 0 then --杀敌
			rewardDouble = FactionCtrlIns:checkCurHasEffect("6953")
		elseif self.rankType == 1 then --占领
			rewardDouble = FactionCtrlIns:checkCurHasEffect("6954")
		end
	end

	if myRank > 0 then
		for i = 1, #(self.m_rewardIdTab or {}) do
			local left = self.m_rewardIdTab[i].left
			local right = self.m_rewardIdTab[i].right
			if left <= myRank and myRank <= right then
				if idx == myRank then
					found = true
					index = #rewardTab
				end
				local titleStr = getLang("221120") .. " (" .. getLang("170008") .. ": " .. myRank .. ")"
				rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
				local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
				local rwdData = arrayToLuaTable(rwd)
				for _, v in pairs(rwdData) do
					if rewardDouble and v.value then
						v.value.num = atoi(v.value.num) * 2
						v.cntColor = cc.c3b(33, 255, 6)
					end
					rewardTab[#rewardTab + 1] = v
				end
				break
			end
		end
	end
	for i = 1, #(self.m_rewardIdTab or {}) do
		local left = self.m_rewardIdTab[i].left
		local right = self.m_rewardIdTab[i].right
		if not found then
			if left <= idx and idx <= right then
				found = true
				index = #rewardTab
			end
		end
		local titleStr = ""
		if left ~= right then
			titleStr = getLang("221119", tostring(left), tostring(right))
		else
			titleStr = getLang("221121", tostring(left))
		end
		rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
		local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
		local rwdData = arrayToLuaTable(rwd)
		for _, v in pairs(rwdData) do
			if rewardDouble and v.value then
				v.value.num = atoi(v.value.num) * 2
				v.cntColor = cc.c3b(33, 255, 6)
			end
			rewardTab[#rewardTab + 1] = v
		end
	end

	local titleName = getLang(self.config:getRewardTitle())
	local tipsDes = getLang(self.config:getRewardTips() or "221122")
	self:showRewardView(rewardTab, index, titleName, tipsDes)
end

return FactionPlayerRankLayer