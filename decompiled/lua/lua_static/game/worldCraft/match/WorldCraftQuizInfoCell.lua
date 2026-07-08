--[[
    WorldCraftQuizInfoCell
    竞猜信息Cell
]]

local NormalStateName = {
    [1] = "",
    [2] = "45000253", -- 45000253=王国赛
    [3] = "45000254", -- 45000254=小组赛
    [4] = "45000255", -- 45000255=淘汰赛
}

local WorldCraftQuizInfoCell = class("WorldCraftQuizInfoCell", cc.Layer)

function WorldCraftQuizInfoCell:create()
	local view = WorldCraftQuizInfoCell.new()
	Drequire("game.worldCraft.match.WorldCraftQuizInfoCell_ui"):create(view, 0)
	return view
end

function WorldCraftQuizInfoCell:refreshCell(info, idx)
    self.m_info = info

    self.ui.m_stageName:setString(getLang("45000727", getLang(NormalStateName[self.m_info.stage]))) -- 45000727=赛事阶段：{0}
    
    self.ui.m_teamName1:setString(self.m_info.team1.name)
    self.ui.m_selfBet1:setString(getLang("45000748", self.m_info.team1.betSelf or 0)) -- 45000748=我的投注：{0}天使币
    self.ui.m_totalBet1:setString(getLang("45000749", self.m_info.team1.betTotal or 0)) -- 45000749=总投注：{0}天使币

    self.ui.m_teamName2:setString(self.m_info.team2.name)
    self.ui.m_selfBet2:setString(getLang("45000748", self.m_info.team2.betSelf or 0))
    self.ui.m_totalBet2:setString(getLang("45000749", self.m_info.team2.betTotal or 0))

    self:setBanner()
    self:updateTime()
end

function WorldCraftQuizInfoCell:setBanner()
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

function WorldCraftQuizInfoCell:onEnter()
    
end

function WorldCraftQuizInfoCell:onExit()
    self:removeScheduler()
end

function WorldCraftQuizInfoCell:resetScheduler()
    self:removeScheduler()
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
end

function WorldCraftQuizInfoCell:removeScheduler()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function WorldCraftQuizInfoCell:updateTime(dt)
    local now = GlobalData:call("getTimeStamp")
    local startTime = self.m_info.startTime/1000
    local endTime   = self.m_info.endTime/1000
    if now < startTime then
        self.ui.m_leftTime:setString(getLang("4249827", CC_SECTOA(startTime - now))) -- 4249827={0}后开始
        if not self.entry then
            self:resetScheduler()
        end
    elseif now < endTime then
        self.ui.m_leftTime:setString(getLang("45000735", CC_SECTOA(endTime - now))) -- 45000735=竞猜截止：{0}
        if not self.entry then
            self:resetScheduler()
        end
    else
        self.ui.m_leftTime:setString(getLang("660931")) -- 660931=已结束
        self:removeScheduler()
    end
end

function WorldCraftQuizInfoCell:onClickBetButton()
    local view = Drequire("game.worldCraft.match.WorldCraftQuizBetView"):create(self.m_info)
    PopupViewController:addPopupView(view)
end

return WorldCraftQuizInfoCell