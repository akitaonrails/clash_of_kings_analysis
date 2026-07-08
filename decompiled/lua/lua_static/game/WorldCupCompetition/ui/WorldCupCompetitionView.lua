local WorldCupCompetitionView = class("WorldCupCompetitionView", function()
    return PopupBaseView:create()
end)
local WorldCupCompetitionCtl = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance()
local TournamentControllerInst = TournamentControllerInst

local MATCH_RESULT_TAGS_UD_PREFIX = "WorldCup26_matchSeenTags_"
local CHAMPION_SEEN_NAMES_UD_PREFIX = "WorldCup26_championSeenNames_"

function WorldCupCompetitionView:matchResultTagUserDefaultKey()
    local uid = cc.UserDefault:getInstance():getStringForKey("game_uid", "")
    if uid == nil or uid == "" then
        uid = "_nuid"
    end
    return MATCH_RESULT_TAGS_UD_PREFIX .. tostring(uid)
end

function WorldCupCompetitionView:championSeenNameUserDefaultKey()
    local uid = cc.UserDefault:getInstance():getStringForKey("game_uid", "")
    if uid == nil or uid == "" then
        uid = "_nuid"
    end
    return CHAMPION_SEEN_NAMES_UD_PREFIX .. tostring(uid)
end

function WorldCupCompetitionView:loadMatchResultTagCacheFromUserDefault()
    local raw = cc.UserDefault:getInstance():getStringForKey(self:matchResultTagUserDefaultKey(), "")
    local t = {}
    if raw ~= nil and raw ~= "" then
        for tag in string.gmatch(raw, "([^|]+)") do
            if tag ~= "" then
                t[tag] = true
            end
        end
    end
    self.m_matchResultTagCache = t
end

function WorldCupCompetitionView:saveMatchResultTagCacheToUserDefault()
    local parts = {}
    for tag, _ in pairs(self.m_matchResultTagCache or {}) do
        table.insert(parts, tostring(tag))
    end
    table.sort(parts)
    local raw = table.concat(parts, "|")
    cc.UserDefault:getInstance():setStringForKey(self:matchResultTagUserDefaultKey(), raw)
    cc.UserDefault:getInstance():flush()
end

function WorldCupCompetitionView:loadChampionSeenNamesFromUserDefault()
    local raw = cc.UserDefault:getInstance():getStringForKey(self:championSeenNameUserDefaultKey(), "")
    local t = {}
    if raw ~= nil and raw ~= "" then
        for name in string.gmatch(raw, "([^|]+)") do
            if name ~= "" then
                t[name] = true
            end
        end
    end
    self.m_championSeenNameCache = t
end

function WorldCupCompetitionView:saveChampionSeenNamesToUserDefault()
    local parts = {}
    for n, _ in pairs(self.m_championSeenNameCache or {}) do
        table.insert(parts, tostring(n))
    end
    table.sort(parts)
    cc.UserDefault:getInstance():setStringForKey(self:championSeenNameUserDefaultKey(), table.concat(parts, "|"))
    cc.UserDefault:getInstance():flush()
end

function WorldCupCompetitionView:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "WorldCupCompetition_face")
end
   

function WorldCupCompetitionView:create()
    local view = WorldCupCompetitionView.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionView_ui"):create(view, 0)
    if view:initView() then return view end
end

function WorldCupCompetitionView:onEnter()
	-- self.ui.m_notiTime:onEnterOuter()
	-- self.ui.m_notiTime:onEnter()
	self:setTitleName(getLang("150823"))
	self:loadMatchResultTagCacheFromUserDefault()
	self:loadChampionSeenNamesFromUserDefault()

	--registerScriptObserver(self, self.onMarchGuessInfo, "fifa2026WorldCupGuess.match_guess_info")
	gNotifierCenter:listen("fifa2026WorldCupGuess.match_guess_info", self.onMarchGuessInfo, self)
	gNotifierCenter:listen("fifa2026WorldCupGuess.match_guess", self.onMarchGuess, self)
	gNotifierCenter:listen("fifa2026WorldCupGuess.showMatchResults", self.onMarchResults, self)

	
end

function WorldCupCompetitionView:onMarchGuessInfo(param)
	local data = dictToLuaTable(param)
    if param then
		 self.m_subViews[1]:refreshData(param)
	end

end

function WorldCupCompetitionView:onMarchGuess(param)
	if param.flag then
		WorldCupCompetitionCtl:getInstance():getCmd():reqMsatchGuessInfo()
	end
end

--- 已展示过的赛果日期 tag（与 param.recordArr[].tag 对应），用于去重
function WorldCupCompetitionView:filterNewMatchRecords(recordArr)
	recordArr = recordArr or {}
	local filtered = {}
	self.m_matchResultTagCache = self.m_matchResultTagCache or {}
	for _, rec in ipairs(recordArr) do
		local tag = tostring(rec and rec.tag or "")
		if tag == "" or not self.m_matchResultTagCache[tag] then
			table.insert(filtered, rec)
		end
	end
	return filtered
end

--- 将本次推送里所有 tag 记入缓存（含仅重复的数据），避免后续重复弹窗
function WorldCupCompetitionView:mergeMatchResultTagsToCache(recordArr)
	recordArr = recordArr or {}
	self.m_matchResultTagCache = self.m_matchResultTagCache or {}
	for _, rec in ipairs(recordArr) do
		local tag = tostring(rec and rec.tag or "")
		if tag ~= "" then
			self.m_matchResultTagCache[tag] = true
		end
	end
	self:saveMatchResultTagCacheToUserDefault()
end

function WorldCupCompetitionView:mergeChampionNameToCache(championInfo)
	if not championInfo then
		return
	end
	local name = tostring(championInfo.name or "")
	self.m_championSeenNameCache = self.m_championSeenNameCache or {}
	if name ~= "" then
		self.m_championSeenNameCache[name] = true
		self:saveChampionSeenNamesToUserDefault()
	end
end

function WorldCupCompetitionView:onMarchResults(param)
	if self.m_curTab == 1 then
		local recordArr = (param and param.recordArr) or {}
		local filtered = self:filterNewMatchRecords(recordArr)
		--recordArr[2].m = "-4"
		if #filtered > 0 then
			local view = Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionOrdinaryResult"):create(filtered)
			PopupViewController:addPopupView(view)
		end
		self:mergeMatchResultTagsToCache(recordArr)
	elseif self.m_curTab == 2 then
		local info = param.championInfo
		self.m_championSeenNameCache = self.m_championSeenNameCache or {}
		local name = tostring(info and info.name or "")
		if (name == "" or not self.m_championSeenNameCache[name]) and info then
			local view = Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionResult"):create( info )
			PopupViewController:addPopupView(view)
		end
		self:mergeChampionNameToCache(info)
	end
end

function WorldCupCompetitionView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function WorldCupCompetitionView:onExit()
	if self.m_layoutDeferEntry then
		self:getScheduler():unscheduleScriptEntry(self.m_layoutDeferEntry)
		self.m_layoutDeferEntry = nil
	end
	gNotifierCenter:ignore("fifa2026WorldCupGuess.match_guess_info", self.onMarchGuessInfo, self)
	gNotifierCenter:ignore("fifa2026WorldCupGuess.match_guess", self.onMarchGuess, self)
	gNotifierCenter:ignore("fifa2026WorldCupGuess.showMatchResults", self.onMarchResults, self)
end


function WorldCupCompetitionView:initView()
    self.m_curTab = 0
    self.m_subViews = {}
    self:loadMatchResultTagCacheFromUserDefault()
    self:loadChampionSeenNamesFromUserDefault()
    self.m_tabBtns = {
        self.ui and (self.ui.m_tab1 or self.ui.m_btnTab1 or self.ui.m_btnGuess or self.ui.m_competitionBtn),
        self.ui and (self.ui.m_tab2 or self.ui.m_btnTab2 or self.ui.m_btnChampion or self.ui.m_championBtn),
        self.ui and (self.ui.m_tab3 or self.ui.m_btnTab3 or self.ui.m_btnShop or self.ui.m_shopBtn)
    }
   
    self.m_contentNode = self.ui.m_contentNode
	self:setTitleName(getLang("150823"))
	self.ui.m_mainTitle:setString(getLang("150823"))
    self:bindTabEvents()
    local tab = 2
    self:switchTab(tab)
 
	

    return true
end

function WorldCupCompetitionView:bindTabEvents()
    for i = 1, 3 do
        local btn = self.ui["m_tab"..i]
        if btn and btn.addClickEventListener then
            btn:addClickEventListener(function()
                self:switchTab(i)
            end)
        end
    end
end

function WorldCupCompetitionView:switchTab(tabIndex)
    if self.m_curTab == tabIndex then
        return
    end
    self.m_curTab = tabIndex
    self:refreshTabState()
    self:showSubViewByTab(tabIndex)
end

function WorldCupCompetitionView:refreshTabState()
    for i = 1, 3 do
        local isSelect = (i == self.m_curTab)
        local btn = self.ui["m_tab"..i]
        if btn then
            if btn.setEnabled then
                btn:setEnabled(not isSelect)
            end
            if btn.setBright then
                btn:setBright(not isSelect)
            end
        end

    end
end

function WorldCupCompetitionView:showSubViewByTab(tabIndex)
    for _, subView in pairs(self.m_subViews) do
        if subView and not tolua.isnull(subView) then
            subView:setVisible(false)
        end
    end
	local size = cc.Director:getInstance():getVisibleSize()
    if tabIndex == 1 then
        local ordinaryView = self:getOrCreateOrdinaryView()
        ordinaryView:setVisible(true)
        WorldCupCompetitionCtl:getInstance():getCmd():reqMsatchGuessInfo()
   
    elseif tabIndex == 2 then
        local championView = self:getOrCreateChampionView()
        championView:setVisible(true)
    elseif tabIndex == 3 then
        -- TODO: 商店页签内容预留
        local championView = self:showShopPlaceholder()
		championView:setVisible(true)
    end
end

function WorldCupCompetitionView:getOrCreateOrdinaryView()
    if self.m_subViews[1] and not tolua.isnull(self.m_subViews[1]) then
        return self.m_subViews[1]
    end
    local view = Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionOrdinary"):create(self.m_contentNode:getPositionY())
	view:setAnchorPoint(ccp(0,1))
    self.m_contentNode:addChild(view)
    self.m_subViews[1] = view

    return view
end

function WorldCupCompetitionView:getOrCreateChampionView()
    if self.m_subViews[2] and not tolua.isnull(self.m_subViews[2]) then
        return self.m_subViews[2]
    end
    local view = Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionChampion"):create(self.m_contentNode:getPositionY())
	view:setAnchorPoint(ccp(0,1))
    self.m_contentNode:addChild(view)
    self.m_subViews[2] = view
    return view
end

function WorldCupCompetitionView:showShopPlaceholder()
    -- 商店页签预留，不做具体内容实现
	 if self.m_subViews[3] and not tolua.isnull(self.m_subViews[3]) then
        return self.m_subViews[3]
    end
    local view = Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionShop"):create(self.m_contentNode:getPositionY())
	view:setAnchorPoint(ccp(0,1))
    self.m_contentNode:addChild(view)
    self.m_subViews[3] = view

	return view
end

function WorldCupCompetitionView:onTabClick(pSender)
    if not pSender or tolua.isnull(pSender) then
        return
    end
   
    self:switchTab(pSender:getTag())
end





return WorldCupCompetitionView