--[[
    EventCenterChampionView
    赛事中心冠军界面
]]

local EventCenterChampionView = class("EventCenterChampionView", PopupBaseView)

function EventCenterChampionView:create(type, season, typeName, data)
	local view = EventCenterChampionView.new()
	Drequire("game.EventCenter.EventCenterChampionView_ui"):create(view)
	if view:initView(type, season, typeName, data) then
		return view
    end
end

function EventCenterChampionView:initView(type, season, typeName, data)
    self.m_viewData = data
    CCLoadSprite:call("doResourceByCommonIndex", 2, true)
    CCLoadSprite:call("doResourceByCommonIndex", 205, true)
    self.m_type = type
    self.m_season = season
    self.m_typeName = typeName
    self.m_useClient = data.useClient
    self.m_players = data.players
    if atoi(self.m_useClient) == 1 then
        self.ui.m_allianceName:setString(getLang(data.alliance_name or ""))

        -- 联盟旗帜
        local icon = data.alliance_icon
        if icon == "" or icon == nil then
            icon = "Allance_flay"
        end
        local flag = AllianceFlagPar:call("create", icon .. ".png")
        flag = tolua.cast(flag, "cc.Node")
        -- flag:setScale(80/flag:getContentSize().width)
        self.ui.m_allianceFlagNode:addChild(flag)

        local players = self.m_players or ""
        local data = {}
        local playerTbl = string.split(players, "|")
        for _, value in ipairs(playerTbl) do
            local infoTbl = string.split(value, ";")
            local vv = {
                name = infoTbl[1] or "",
                icon = infoTbl[2] or "g044",
            }
            table.insert(data, {player = vv, tableView =self.ui.m_tableView})
        end
        self.ui:setTableViewDataSource("m_tableView", self:resetData(data))
    else
        local cmd = Drequire("game.EventCenter.EventCenterGetChampionCmd").create(self.m_type, self.m_season)
        cmd:send()
    end
    
    return true
end

function EventCenterChampionView:resetData(data)
    local newData = {}
    local tempData = {}
    for k, v in ipairs(data) do
        table.insert(tempData, #tempData+1, v)
        if k % 3 == 0 or k == #data then
            table.insert(newData, #newData+1, tempData)
            tempData = {}
        end
    end
    return newData
end

function EventCenterChampionView:refreshView(paramsDict)
    local params = dictToLuaTable(paramsDict)
    --[[
        players(array)
            uid(String)    uid
            name(String)  成员名
        allianceName(String)  国家+联盟名，dialogid
        abbr(String)      联盟图标
    ]]
    self.ui.m_allianceName:setString(getLang(params.allianceName or ""))

    -- 联盟旗帜
    local icon = params.abbr or ""
	if icon == "" then
		icon = "Allance_flay"
	end
	local flag = AllianceFlagPar:call("create", icon .. ".png")
	flag = tolua.cast(flag, "cc.Node")
	-- flag:setScale(80/flag:getContentSize().width)
	self.ui.m_allianceFlagNode:addChild(flag)

    local data = {}

    for _, value in ipairs(params.players or {}) do
        if value.name ~= "" then
            table.insert(data, {player = value, tableView =self.ui.m_tableView})
        end
    end
    
    self.ui:setTableViewDataSource("m_tableView", self:resetData(data))
end

function EventCenterChampionView:onEnter()
    if not self.m_title then
        if self.m_viewData.name then
            self.m_title = string.format("%s %s %s", getLang(self.m_viewData.name), self.m_typeName, getLang("140254")) -- 140254=冠军
        else
            self.m_title = string.format("S%d %s %s", self.m_season, self.m_typeName, getLang("140254")) -- 140254=冠军
        end
    end
    self:setTitleName(self.m_title)
    registerScriptObserver(self, self.refreshView, "EventCenterChampionView:refreshView")
end

function EventCenterChampionView:onExit()
    unregisterScriptObserver(self, "EventCenterChampionView:refreshView")
end

return EventCenterChampionView