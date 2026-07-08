--[[
    WorldCraftQuizHistoryCell
    竞猜历史信息Cell

    history(array): 竞猜历史数据
    {
        time         (long) 投注时的时间戳
        result       (bool) 竞猜结果 猜对为true
        betTeam      (int)  投注给了哪一方，值为 1 或 2
        coinCount    (long) 投注的代币数量
        winTeam      (int)  战斗胜方，值为 1 或 2
        team1
            {
                uuid       (string) 队伍id
                banner     (string) 队伍(队长)国旗
                name       (string) 队伍名称 
            }
        team2
            {
                uuid       (string) 队伍id
                banner     (string) 队伍(队长)国旗
                name       (string) 队伍名称
            }
    }
]]

local WorldCraftQuizHistoryCell = class("WorldCraftQuizHistoryCell", cc.Layer)

function WorldCraftQuizHistoryCell:create()
	local view = WorldCraftQuizHistoryCell.new()
	Drequire("game.worldCraft.match.WorldCraftQuizHistoryCell_ui"):create(view, 0)
	return view
end

function WorldCraftQuizHistoryCell:refreshCell(info, idx)
    self.m_info = info

    local date = os.date("!%Y/%m/%d", self.m_info.time/1000)
    self.ui.m_betTime:setString(date)

    -- 投注数量
    if self.m_info.betTeam == 1 then
        self.ui.m_selfBet1:setString(atoi(self.m_info.coinCount))
        self.ui.m_selfBet2:setString("")
    else
        self.ui.m_selfBet1:setString("")
        self.ui.m_selfBet2:setString(atoi(self.m_info.coinCount))
    end

    -- 队伍名
    self.ui.m_teamName1:setString(self.m_info.team1.name)
    self.ui.m_teamName2:setString(self.m_info.team2.name)

    -- 队伍战斗胜利图标
    self.ui.m_winTeam1:setVisible(self.m_info.winTeam == 1)
    self.ui.m_winTeam2:setVisible(self.m_info.winTeam == 2)

    -- 投注队伍
    self.ui.m_selNode1:setVisible(self.m_info.betTeam == 1)
    self.ui.m_selNode2:setVisible(self.m_info.betTeam == 2)

    -- 旗帜位置
    self.ui.m_banner1:setPositionX(self.m_info.winTeam == 1 and 205 or 225)
    self.ui.m_banner2:setPositionX(self.m_info.winTeam == 2 and 375 or 395)

    -- 队伍旗帜
    self:setBanner()

    -- 竞猜结果
    if self.m_info.result then
        self.ui.m_resultIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "craft_quiz_success.png"))
        self.ui.m_coinResult:setString(tostring(self.m_info.coinCount * 2))
        self.ui.m_coinResult:setColor(cc.c3b(124, 230, 87))
        self.ui.m_resultLabel:setString(getLang("45000746")) -- 45000746=竞猜成功
    else
        self.ui.m_resultIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "craft_quiz_fail.png"))
        self.ui.m_coinResult:setString(tostring(-math.ceil(self.m_info.coinCount/2)))
        self.ui.m_coinResult:setColor(cc.c3b(255, 0, 0))
        self.ui.m_resultLabel:setString(getLang("45000747")) -- 45000747=竞猜失败
    end
end

function WorldCraftQuizHistoryCell:setBanner()
    local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(self.m_info.team1.banner)
    local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
    local sf = CCLoadSprite:call("loadResource", banner)
    if sf then
        self.ui.m_banner1:setSpriteFrame(sf)
    end

    newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(self.m_info.team2.banner)
    banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
    sf = CCLoadSprite:call("loadResource", banner)
    if sf then
        self.ui.m_banner2:setSpriteFrame(sf)
    end
end

function WorldCraftQuizHistoryCell:onEnter()
    
end

function WorldCraftQuizHistoryCell:onEnter()

end

return WorldCraftQuizHistoryCell