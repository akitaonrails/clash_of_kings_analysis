local FeedBackController = class("FeedBackController")

-- ------获取反馈状态
local getFeedBackState = class("getFeedBackState", LuaCommandBase)

function getFeedBackState:create(callBack)
    local ret = getFeedBackState.new()
    ret._callBack = callBack
    ret:initWithName("userfeedback.info")
    return ret
end

function getFeedBackState:handleReceive( dict )
    -- Dprint("getFeedBackState:handleReceive")
    
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

-- ------提交反馈
local setFeedBackSuggestion = class("setFeedBackSuggestion", LuaCommandBase)

function setFeedBackSuggestion:create(data, _callBack)
    local ret = setFeedBackSuggestion.new()
    ret:initWithName("userfeedback.suggestion")
    ret:putParam("modelIdStr", CCString:create(data.modelIdStr))
    ret._callBack = _callBack
    for i = 1, 10 do
        local key = "suggestion"..i
        if data[key] then
            ret:putParam(key, CCString:create(data[key]))
        end
    end
    return ret
end

function setFeedBackSuggestion:handleReceive( dict )
    Dprint("setFeedBackSuggestion:handleReceive")
    
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

function FeedBackController:ctor()
    self.beOpen = false
    self.m_feedBackInfo = nil
    self.beNotifyKey = "msg_feed_back_notify"
end

function FeedBackController:init()
    if CCCommonUtilsForLua:isFunOpenByKey("player_feedback") == false then
        return
    end

    local function callBack(data)
        -- ...
        self:getData(data)
    end
    local cmd = getFeedBackState:create(callBack)
    cmd:send()
end

function FeedBackController:purge()
    self.beOpen = false
    self.feedBackData = nil
    self.m_feedBackInfo = nil
end

function FeedBackController:getData(data)
    self.beOpen = true
    local tmp = string.split(data.modelNumStr, "|")
    self.m_feedBackInfo = {}
    for i, id_count in pairs(tmp) do
        local tbl = string.split(id_count, ";")
        if tbl[1] ~= "" then
            self.m_feedBackInfo[tbl[1]] = tonumber(tbl[2])
        end
    end
    CCSafeNotificationCenter:postNotification(self.beNotifyKey)
end

function FeedBackController:getFeedBackInfo()
    return self.m_feedBackInfo
    -- return true
end

-- 传入id，依赖id逐步判断哪个开启
function FeedBackController:checkFeedBackState(idList)
    -- body
    if type(idList) ~= "table" then
        return nil
    end

    table.sort(idList, function (a, b)
            return tonumber(a) < tonumber(b)
        end
    )

    -- 语言
    local curLanguage = LocalController:call("getLanguageFileName")
    -- 等级
    local starNum = FunBuildController:call("getFunbuildForLua", FUN_BUILD_MAIN_CITY_ID):getProperty("starNum")  
    local mainCityLevel = FunBuildController:call("getMainCityLv")
    mainCityLevel = mainCityLevel + starNum
    -- vip
    local vipLevle = GlobalDataCtr.getPlayerVipLevel()

    for i, id in pairs(idList) do
        local data = CCCommonUtilsForLua:getPropDictByIdGroup("player_feedback", id)
        if table_is_empty(data) == false then       -- 如果表存在
            if data.version and CCCommonUtilsForLua:call("checkVersion", data.version)      -- 判断版本号
                and mainCityLevel >= (tonumber(data.c_level) or 0)       -- 判断大本等级
                and vipLevle >= (tonumber(data.vip_level) or 0)          -- 判断vip等级
                -- and                                              -- 次数检测
                then
                    -- 判断语言
                if data.language == "all" then
                    self.feedBackData = data
                    data.cur_feedback_times = self.m_feedBackInfo[data.id]
                    return data
                end
                local tmp = string.split(data.language, ";")
                for _, lang in pairs(tmp) do
                    if lang == curLanguage then
                        self.feedBackData = data
                        data.cur_feedback_times = self.m_feedBackInfo[data.id]
                        return data
                    end
                end
            end
        end
    end

    return nil
end

function FeedBackController:getFeedBackTimes()
    return self.feedBackData.cur_feedback_times or 1
end

function FeedBackController:sendSuggest(data)
    local function callBack(info)
        local id = info.infoDic and info.infoDic.modelIdStr
        if id and self.m_feedBackInfo[id] then
            self.m_feedBackInfo[id] = self.m_feedBackInfo[id] + 1
            self.feedBackData.cur_feedback_times = self.m_feedBackInfo[id]
        end
        CCSafeNotificationCenter:postNotification("msg_feed_back_view_update")
    end
    local cmd = setFeedBackSuggestion:create(data, callBack)
    cmd:send()
end

-- 137690
return FeedBackController