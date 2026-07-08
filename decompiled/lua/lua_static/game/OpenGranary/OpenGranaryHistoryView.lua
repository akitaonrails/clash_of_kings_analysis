--[[
    OpenGranaryHistoryView
    开仓放粮-历史记录界面
]]

local OpenGranaryController = require("game.OpenGranary.OpenGranaryController")
local OpenGranaryHistoryView = class("OpenGranaryHistoryView", PopupBaseView)

function OpenGranaryHistoryView:create(cityIndex)
    local view = OpenGranaryHistoryView.new()
    Drequire("game.OpenGranary.OpenGranaryHistoryView_ui"):create(view)
    if view:initView(cityIndex) then
        return view
    end
    return false
end

function OpenGranaryHistoryView:ctor()

end

function OpenGranaryHistoryView:initView(cityIndex)
    self.m_cityIndex = cityIndex
    OpenGranaryController.getInstance():sendGetInfoCmd(cityIndex)
    OpenGranaryController.getInstance():sendGetHistoryCmd(cityIndex)

    self.ui.m_titleLabel:setString(getLang("6910007")) -- 6910007=详情
    self.ui.m_myLord:setString(getLang("571501")) -- 571501=我的记录
    if self.ui.m_todayLord then
        self.ui.m_todayLord:setString(getLang("6913200")) -- 6913200=当日负重
    end

    local res_rate_str = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "world_warehouse", "k1")
    self.m_res_rate = { 1, 24, 4, 1}  -- 依次对应 WorldResourceType
    if res_rate_str ~= nil and res_rate_str ~= "" then
        local res_rate_vec = string.split(res_rate_str, ";") -- 顺序：粮木铁银
        self.m_res_rate[1] = atoi(res_rate_vec[2]) -- 木
        self.m_res_rate[2] = atoi(res_rate_vec[4]) -- 银
        self.m_res_rate[3] = atoi(res_rate_vec[3]) -- 铁
        self.m_res_rate[4] = atoi(res_rate_vec[1]) -- 粮
    end

    return true
end

function OpenGranaryHistoryView:parseHistoryData(param_dict)
    self.m_granary_info = OpenGranaryController.getInstance():getGranaryInfo(self.m_cityIndex)
    if self.m_granary_info == nil then
        return
    end

    local params = dictToLuaTable(param_dict)

    self.m_myTodayLord = params["myLord"]
    self.m_myTodayLordLimit = params["myLordLimit"]
    self.m_histories = {}
    -- 历史记录调整为每人显示1条累计总和
    local history_map = {}
    for _, value in ipairs(params["histories"] or {}) do
        local collector_uid = value["collector"] and value["collector"]["uid"] or ""
        if history_map[collector_uid] ~= nil then
            local history = history_map[collector_uid]
            history["collector"] = value["collector"]
            history["owner"] = value["owner"]
            history["rate"] = history["rate"] + tonumber(value["rate"])/10000
            history["insertTime"] = math.min(history["insertTime"], tonumber(value["insertTime"]))
            if value["ext_reward"] and value["ext_reward"] ~= "" then
                history["ext_reward_count"] = history["ext_reward_count"] + 1
            end

            local res_arr = string.split(value["resources"], "|")
            for __, res_value in ipairs(res_arr or {}) do
                local temp = string.split(res_value, ";")
                local type = atoi(temp[1])
                history["resources"][type] = self.m_granary_info.resInfo[type].maxCount * history["rate"]
            end
        else
            local history = {}
            history["collector"] = value["collector"]
            history["owner"] = value["owner"]
            history["rate"] = tonumber(value["rate"])/10000
            history["ext_reward"] = value["ext_reward"]
            if value["ext_reward"] and value["ext_reward"] ~= "" then
                history["ext_reward_count"] = 1
            else
                history["ext_reward_count"] = 0
            end
            history["insertTime"] = tonumber(value["insertTime"])
            history["type"] = value["type"]

            local res_arr = string.split(value["resources"], "|")
            history["resources"] = {}
            for __, res_value in ipairs(res_arr or {}) do
                local temp = string.split(res_value, ";")
                local type = atoi(temp[1])
                history["resources"][type] = self.m_granary_info.resInfo[type].maxCount * history["rate"]
            end
            history_map[collector_uid] = history
        end
    end

    for _, value in pairs(history_map) do
        table.insert(self.m_histories, value)
    end

    table.sort(self.m_histories, function (left, right)
        return left.insertTime < right.insertTime
    end)
end

function OpenGranaryHistoryView:parseInfoData(param_dict)
    self.m_granary_info = OpenGranaryController.getInstance():getGranaryInfo(self.m_cityIndex)
    if self.m_granary_info == nil then
        return
    end

    local self_collect            = self.m_granary_info.self_collect
    local self_collect_limit      = self.m_granary_info.self_collect_limit

    self.m_limit_lord_sum = 0
    self.m_self_lord_sum = 0
    for _, value in pairs(self.m_granary_info["resInfo"]) do
        if value then
            local maxCount = value["maxCount"]
            local limitCount = math.round(maxCount * self_collect_limit)
            local selfCount = math.round(maxCount * self_collect)
            local rate = self.m_res_rate[value["resType"]+1] or 0
            self.m_limit_lord_sum = self.m_limit_lord_sum + rate * limitCount
            self.m_self_lord_sum = self.m_self_lord_sum + rate * selfCount
        end
    end
end

function OpenGranaryHistoryView:refreshLordInfo(param_dict)
    self:parseInfoData(param_dict)
    self.ui.m_curLord:setString(CC_CMDITOA(self.m_self_lord_sum))
    self.ui.m_maxLord:setString("/"..CC_CMDITOA(self.m_limit_lord_sum))
end

function OpenGranaryHistoryView:refreshHistory(param_dict)
    self:parseHistoryData(param_dict)
    self.ui:setTableViewDataSource("m_tableView", self.m_histories)

    local hasLordData = (self.m_myTodayLord and self.m_myTodayLordLimit) and true or false
    if self.ui.m_curTodayLord then
        self.ui.m_curTodayLord:setVisible(hasLordData)
        if hasLordData then
            self.ui.m_curTodayLord:setString(CC_CMDITOA(self.m_myTodayLord))
        end
    end
    if self.ui.m_curTodayLord then
        self.ui.m_curTodayLord:setVisible(hasLordData)
        if hasLordData then
            self.ui.m_maxTodayLord:setString("/"..CC_CMDITOA(self.m_myTodayLordLimit))
        end
    end
end

function OpenGranaryHistoryView:onEnter()
    registerScriptObserver(self, self.refreshHistory, "OpenGranary.refreshHistory")
    registerScriptObserver(self, self.refreshLordInfo, "OpenGranary.refreshView")
end

function OpenGranaryHistoryView:onExit()
    unregisterScriptObserver(self, "OpenGranary.refreshHistory")
    unregisterScriptObserver(self, "OpenGranary.refreshView")
end

function OpenGranaryHistoryView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return OpenGranaryHistoryView
