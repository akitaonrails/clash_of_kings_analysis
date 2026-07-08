-- 2019-10-25 列表页签编号，location与此对应
local RankListTab = {
    ALL_SERVER     = 1, -- 全服
    CURRENT_SERVER = 2, -- 本服
    CURRENT_PERIOD = 3, -- 本期
}

local NewAllRankListView = class("NewAllRankListView", function()
    return PopupBaseView:create()
end)

function NewAllRankListView:create(defaultTab)
    local view = NewAllRankListView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "AllianceDuel_face")
    Drequire("game.rank.NewAllRankListView_ui"):create(view, 1)
    if view:initView(defaultTab) then
        return view
    end
end

function NewAllRankListView:initView(defaultTab)
    if FunOpenController:isUnlock("fun_whoswho", true) == false then
        return false
    end
    self.ui.m_titleLabel:setString(getLang("4511017")) -- 4511017=名人录  -- 2019-10-24
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabButton1, getLang("182044")) -- 182044=全球
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabButton2, getLang("182045")) -- 182045=王国
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabButton3, getLang("4511018")) -- 4511018=本期总榜单

    self.ui.m_famousRankNode:setVisible(false)
    if CCCommonUtilsForLua:isFunOpenByKey("famous_rank_btn_show") then
        self.ui.m_famousRankNode:setVisible(true)
    end

    local analyticID = GlobalData:call("shared"):getProperty("analyticID")
    if analyticID == "AppStore" then
        self.ui.m_desLabel:setString(_lang("111084")) -- 111084=您的排行榜在游戏中心也可显示
        self.ui.m_btnLabel:setString(getLang("111083")) -- 111083=挑战好友

    elseif analyticID == "market_global" then
        self.ui.m_desLabel:setString(_lang("137052")) -- 137052=连接到google play
        self.ui.m_facebookIcon:setDisplayFrame(CCLoadSprite:call("loadResource", "icon_google-play.png"))
        self.ui.m_btnLabel:setString(getLang("137051")) -- 137051=连接

    else
        self.ui.m_desLabel:setString(_lang("170169")) -- 170169=排行榜上的领主和联盟都是这个王国的一方霸主，受万人敬仰
        self.ui.m_googleButton:setVisible(false)
        self.ui.m_facebookIcon:setVisible(false)
        self.ui.m_btnLabel:setVisible(false)

    end

    -- 2019-10-25 重新修改配置，所有榜单都合为一个配置，具体格式如下
    --[[
        ---------------- Group extreme_leaderboard_info ----------------
        - 参数                  必须(*)/可选(?)   注释     
        - id                        *           自增
        - location                  *           对应 RankListTab，访问self.m_data时使用location
        - location_in_k_star        ?           在之前版本名人录中配置(Group id="k_star")的location，打开具体排行榜时，传递参数使用（被一个协议用到了，避免更多修改，所以保留此数据）
        - title                     *           标题分为多个子串时，以竖线 "|" 隔开
        - type                      *           榜单类型，之前的配置很杂，所以现在整合起来看着有点乱
        - icon                      ?           图标，不写的话，默认"ICON_ranking_tj.png"（原来就这样）
        - show                      *           "1" 是显示，其他都不显示（最好以 "0" 表示）
        - reward                    ?           只有三个“全服兵种xx排行榜”需要
        - order                     *           显示顺序，注意：每个location独立排序!!!
        - callback                  ?           暂时没有榜单需要。按照以前的逻辑只有 location=2 时才有效，如有需要自行更改。如有需要参考callbackExample，配置内容：callback="callbackExample"
        - displayeffect             ?           是否显示光效
    ]]
    local xmlData = CCCommonUtilsForLua:getGroupByKey("extreme_leaderboard_info")
    -- dump(xmlData, "extreme_leaderboard_info xmlData")
    self.m_data = {}
    if xmlData then
        for _, value in pairs(xmlData) do
            if value.show == "1" then
                if value.open_key == nil or value.open_key == "" or CCCommonUtilsForLua:isFunOpenByKey(value.open_key) then
                    self:formatData(value)
                end
            end
        end
    end
    -- 排序，分location按照order排序
    if self.m_data then
        for i = 1, #self.m_data do
            if self.m_data[i] then
                table.sort(self.m_data[i], function (data1, data2)
                    return atoi(data1.order) < atoi(data2.order)
                end)
            end
        end
    end

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    if CCCommonUtilsForLua:isFunOpenByKey("extreme_leaderboard") and (defaultTab == nil or defaultTab == RankListTab.ALL_SERVER) then
        self:setTab(RankListTab.ALL_SERVER)
    else
        self:setTab(RankListTab.CURRENT_SERVER)
    end

    return true
end

function NewAllRankListView:onEnter()
    self.ui.m_listTableView:setTouchEnabled(true)
end

function NewAllRankListView:onExit()
    self.ui.m_listTableView:setTouchEnabled(false)
end

function NewAllRankListView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_listNode, x, y) and not self.ui.m_listTableView:isTouchMoved() then
        return true
    end
    return false
end

function NewAllRankListView:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_listNode, x, y) and not self.ui.m_listTableView:isTouchMoved() then
        if self.m_data[self.m_tab] == nil then
            return
        end
        for i = 1, #self.m_data[self.m_tab] do
            local cell = self.ui.m_listTableView:cellAtIndex(i - 1)
            if cell and cell:isTouched(x, y) then
                local info = cell.m_info
                if info.location == 1 then
                    if info.type == 7 then -- 2019-10-25 hyp 全服鲜花榜单独写
                        local view = Drequire("game.rank.PlayerRankListView"):create(info.type)
                        view.m_nowPageIndex = RankState.Global
                        PopupViewController:addPopupInView(view)
                    elseif info.type == 18 then --王国星级排行
                        local param = {type = 1, title = info.title}
                        local view = Drequire("game.rank.CountryStarRankView"):create(param)
                        PopupViewController:addPopupInView(view)
                    elseif info.type == 19 then --争霸排行榜
                        local param = {type = "group", title = info.title}
                        local view = Drequire("game.rank.DominationRankView"):create(param)
                        PopupViewController:addPopupInView(view)
                    elseif info.reward == "" then   -- 2019-10-24 hyp 跳转（对应先前版本名人录） 此处使用real_location
                        local param = {title = info.title, rankType = self:getRankTypeByXml(info.type), reward = info.reward, location=info.real_location}
                        local view = Drequire("game.activity.AllServerRank.AllServerRankDetailView"):create(param)
                        PopupViewController:addPopupInView(view)
                    else
                        local view = Drequire("game.rank.MaxPropertyRankView"):create({title = info.title, rankType = info.type, reward = info.reward})
                        PopupViewController:addPopupInView(view)
                    end

                elseif info.location == 2 then
                    if info.callback then
                        info.callback()
                    elseif info.type == 19 then --争霸排行榜
                        local param = {type = "local", title = info.title}
                        local view = Drequire("game.rank.DominationRankView"):create(param)
                        PopupViewController:addPopupInView(view)
                    elseif 1 <= info.type and info.type <= 100 then
                        local view = Drequire("game.rank.PlayerRankListView"):create(info.type)
                        if info.type == 7 then -- 2019-10-25 hyp 本服鲜花榜单独写
                            view.m_nowPageIndex = RankState.Local
                        end
                        PopupViewController:addPopupInView(view)

                    elseif 101 <= info.type and info.type <= 200 then
                        local view = Drequire("game.rank.AllianceRankView"):create(info.type - 100)
                        PopupViewController:addPopupInView(view)

                    end
                elseif info.location == 3 then -- 2019-10-25 hyp 本期榜单
                    local param = {title = info.title, rankType = self:getRankTypeByXml(info.type), reward = info.reward, location=info.real_location}
                    local view = Drequire("game.activity.AllServerRank.AllServerRankDetailView"):create(param)
                    PopupViewController:addPopupInView(view)
                end
            end
        end
    end
end

-- 2019-10-24 hyp 把先前版本名人录代码转移过来，这一段暂时不改了
function NewAllRankListView:getRankTypeByXml(type)
    if not self.m_xmlToRankType then
        self.m_xmlToRankType = {
            [1] = AllServerRankType.KILL_RAISE,  -- 上期杀敌榜
            [2] = AllServerRankType.PLAY_POWER_RAISE,  -- 上期战力提升榜
            [3] = AllServerRankType.AVATAR_SUM_EXP_RAISE,  -- 上期图鉴点数提升榜
            [4] = AllServerRankType.LORD_POWER_RAISE, -- 上期领主角色战力提升榜
            [5] = AllServerRankType.TRAIN_POWER_RAISE, -- 上期领主训练部队战力榜
            [6] = AllServerRankType.ATTACK_WIN_RAISE, -- 上期领主进攻胜利次数榜
            [7] = AllServerRankType.DEFEND_WIN_RAISE, -- 上期领主防御胜利次数榜
            [8] = nil,
            [9] = nil,
            [10] = nil,
            [11] = AllServerRankType.KILL, -- 全服杀敌榜 0
            [12] = AllServerRankType.PLAY_POWER, -- 全服战力榜 5
            [13] = AllServerRankType.AVATAR_SUM_EXP, -- 全服图鉴点数榜 6
            [14] = AllServerRankType.LORD_POWER, -- 全服领主角色战力榜 1
            [15] = AllServerRankType.TRAIN_POWER, -- 全服领主训练部队战力榜 2
            [16] = AllServerRankType.ATTACK_WIN, -- 全服领主进攻胜利次数榜 3
            [17] = AllServerRankType.DEFEND_WIN, -- 全服领主防御胜利次数榜 4
            [18] = nil,
            [19] = nil,
            [20] = nil,
        }
    end
    return self.m_xmlToRankType[tonumber(type)]
end

function NewAllRankListView:onGoogleButtonClick()
    local analyticID = GlobalData:call("shared"):getProperty("analyticID")
    if analyticID == "AppStore" then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("IOS:login_Platform"), "name")
        LuaController:call("openPopViewInLua", dict)

    elseif analyticID == "market_global" then
        AchievementController:call("doOpenGooglePlay")

    end
end

function NewAllRankListView:onRankButtonClick()
    local view = Drequire("game.activity.AllServerRank.AllServerRankView"):create()
    PopupViewController:addPopupInView(view)
end

function NewAllRankListView:onTabButton1Click()
    if CCCommonUtilsForLua:isFunOpenByKey("extreme_leaderboard") then
        self:setTab(RankListTab.ALL_SERVER)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100008"))
    end
end

function NewAllRankListView:onTabButton2Click()
    if self:isCrossServer() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("140329"))
        return
    end
    self:setTab(RankListTab.CURRENT_SERVER)
end

function NewAllRankListView:onTabButton3Click()
    self:setTab(RankListTab.CURRENT_PERIOD)
end

function NewAllRankListView:isCrossServer()
    local isIn = false
    if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_NATIONALWAR 
     or GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_SEA_WAR then
        isIn = true
    end
    return isIn
end

function NewAllRankListView:setTab(idx)
    self.ui.m_tabButton1:setEnabled(idx ~= RankListTab.ALL_SERVER)
    self.ui.m_tabButton2:setEnabled(idx ~= RankListTab.CURRENT_SERVER)
    self.ui.m_tabButton3:setEnabled(idx ~= RankListTab.CURRENT_PERIOD)

    self.m_tab = idx
    self.ui:setTableViewDataSource("m_listTableView", self.m_data[self.m_tab])
end

function NewAllRankListView:formatData(value)
    self.m_data = self.m_data or {}
    local location = tonumber(value.location)
    if location == nil then
        return
    end
    self.m_data[location] = self.m_data[location] or {}

    -- 2019-10-24 hyp location_in_k_star 表示先前版本名人录中的location，有个协议用到了，就先保留原始location，否则要修改的太多了
    local real_location = value.location
    if value.location_in_k_star ~= nil and value.location_in_k_star ~= "" then
        real_location = value.location_in_k_star
    end

    table.insert(self.m_data[location], {
        location = location,      -- 2019-10-24 hyp 访问self.m_data时使用location
        real_location = real_location,  -- 2019-10-24 hyp 打开具体排行榜时，传递参数使用real_location
        type     = tonumber(value.type) or 0,
        title    = self:initTitle(value.title),
        icon     = value.icon or "ICON_ranking_tj.png",
        order    = value.order or 0,
        reward   = value.reward or "",
        callback = self[value.callback], -- 2019-10-24 回调
        displayeffect = value.displayeffect,
    })
end

function NewAllRankListView:initTitle(titleStr) -- 2019-10-25 hyp 拼接title字符串，按竖线分割，getLang后连接
    if titleStr == nil then
        return ""
    end

    local titleArr = string.split(titleStr,"|")
    local title = ""
    
    local function isNotStringKey(str)
        return str == nil or (str ~= "114110" and getLang(str) == getLang("114110"))
    end

    for key, value in ipairs(titleArr) do
        if isNotStringKey(value) then -- getLang找不着就用原始值
            title = title..value
        else 
            title = title..getLang(value)
        end
    end
    return title
end

-- 2019-10-25 hyp 需要配置回调时，可以参考callbackExample，XML配置需要增加：callback="callbackExample"
-- function NewAllRankListView:callbackExample()
--     -- 回调操作
-- end

return NewAllRankListView