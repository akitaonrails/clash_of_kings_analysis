--新海域排行界面
local TGKRankView = class("TGKRankView", Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView"))

function TGKRankView:create(params)
    local view = TGKRankView.new()
    local viewSize = params.viewSize

	CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuideKing1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuideKing2_face")
    utils.getExtendClass( "Template_ui" ):create(view,"TGKRankView.ccbi", 0, viewSize, true,
        {'onSwitchBtnClick', 'onAnonymousClick', 'onRefreshButtonClick', 'onSearchButtonClick'})
    view.ctl = require("game.ThemeGuide.ThemeGuideKing.TGKRankMgr").getInstance()
	if view:initView(params) then 
    	return view 
    end
end

function TGKRankView:initView(params)

	CCLoadSprite:call("loadDynamicResourceByName", "AllServerRank_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
	self.m_switchSprTbl = {'rank_switch_icon.png', 'rank_trophy_icon.png'}
	local configTbl = {}
	local firstShowConfig = Drequire("game.CommonPopup.commonRank.CommonRankConfig"):create(params.id, params.name)
	table.insert(configTbl, firstShowConfig)
	if not string.isNilOrEmpty(params.secondShowId) then
		local secondShowConfig = Drequire("game.CommonPopup.commonRank.CommonRankConfig"):create(params.secondShowId, params.name)
		table.insert(configTbl, secondShowConfig)
	end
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
	self.showSearch = false
	self.showMaxNum = false
	self.hideTop3 = false

	local titleTxtId = self.config:getRankTitleDialog()
	self.ui.m_titleLabel:setString(getLang(titleTxtId))
    self.ui.m_anonymousOpenLabel:setString(getLang('9461492'))	--9461492=隐藏名字
    self.ui.m_refreshRankTxt:setString(getLang('9461493'))		-- 9461493=刷新榜单
	self.ui.m_searchTxt:setString(getLang('221128'))
	self.ui.m_anonymousNode:setVisible(false)
	self.ui.m_refreshNode:setVisible(false)
	self.ui.m_swithNode:setVisible(false)

	self.ctl.m_refreshViewEvent:add(self.onDataBack,self)
	self.ctl.m_refreshPageDataEvent:add(self.parsePageData,self)
	self.ctl.m_setAnonymousStateEvent:add(self.refreshAnonymousView,self)
	self:initTableView()
	self:initParticle( )

	self.params = params
	local reqParams = self.config:getReqParams(self.m_pageIndex)
    reqParams.spePara = params
	self.ctl:requestInfo(reqParams)
	return true
end

function TGKRankView:refreshView()
	if self.m_configTbl and #self.m_configTbl > 1 then
		self.ui.m_swithNode:setVisible(true)
		local titleTxtId = self.config:getRankTitleDialog()
		self.ui.m_titleLabel:setString(getLang(titleTxtId))
		local switchTxtId = self.config:getSwitchTextDialog()
		self.ui.m_switchTxt:setString(getLang(switchTxtId))
		local sf = CCLoadSprite:call("getSF", self.m_switchSprTbl[self.m_curConfigIdx])
		if sf then
			self.ui.m_sprSwitchRank:setSpriteFrame(sf)
		end		
	end
	if not table.isNilOrEmpty( self.m_cellDataList ) then
		local innerContainer = self.ui.m_tableNode:getChildren()[1]
		local prevePosY = innerContainer:getPositionY()
        self:setTableViewDataSource("m_tableNode", self.m_cellDataList)
		if not self.m_hadInit then
			self.m_hadInit = true
			self.ui.m_refreshNode:setVisible(false)
		else
			innerContainer:setPositionY( prevePosY )
			self.ui.m_tableNode:scrollViewDidScroll(self.ui.m_tableNode)
		end
	end
end

-- -- 解析奖励
-- function TGKRankView:parseRewardId()
-- 	if not self.m_rewardIdTab then
-- 		self.m_rewardIdTab = {}
-- 		local xmlName = self.config:getRewardTbl()
-- 		local rewardId = self.swCtrl:getRankRewardIdByGroup(self.config.id)

-- 		local reward = CCCommonUtilsForLua:call("getPropByIdGroup", xmlName, rewardId, "reward")
-- 		local rwdTab = string.split(reward, "|")
-- 		for i = 1, #rwdTab do
-- 			local rwdItem = string.split(rwdTab[i], ";")
-- 			if #rwdItem >= 2 then
-- 				local rwdIdx = string.split(rwdItem[1], "-")
-- 				if #rwdIdx >= 2 then
-- 					self.m_rewardIdTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[2]), rewardId = rwdItem[2]}
-- 				elseif #rwdIdx >= 1 then
-- 					self.m_rewardIdTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[1]), rewardId = rwdItem[2]}
-- 				end
-- 			end
-- 		end
-- 	end
-- end

function TGKRankView:reqData()
	GameController:call("showWaitInterface")
	local reqParams = self.config:getReqParams(self.m_pageIndex)
    reqParams.spePara = self.params
	self.ctl:requestPageInfo(reqParams)
end

return TGKRankView