-- @File:   game/TXSurvey/TXSurveyManager.lua
-- @Desc:   腾讯问卷 Lua 业务入口
--          - 读取三张 luaxml_ 表（全局配置 + 语言映射 + 问卷配置）
--          - 包装 openByScene(sceneKey) 供业务调用
--          - 提供 openRaw(...) 供快速验证
--          - 提供 testSurvey(args) 供联调/回归测试
--
-- 回调通知机制（不在本模块派发）：
--   Native 完成后 → ECGNativeCocos2dx::notifyGameTengXunWenJuanCommitStatus
--                  → CCSafeNotificationCenter::postNotification(MSG_TENGXUN_WENJUAN_COMMIT, dict)
--                  → C++/Lua 任意 UI 直接 addObserver / registerScriptObserver 订阅即可
--   dict 字段：appId, roleId, surveyId, status（0=取消 1=已提交）

local TXSurveyManager = {}

-- 配置表 group 名（策划维护的 luaxml_*.lua）
local CONFIG_GROUP = "luaxml_txSurvey_config" -- 全局配置（appId、mock 开关等）
local LANG_GROUP   = "luaxml_txSurvey_lang"  -- 语言转换表
local SURVEY_GROUP = "luaxml_txSurvey_data" -- 问卷 ID/url/surveyId 表

-- 默认兜底（配表没填时用）
local DEFAULT_APP_ID = "100001"

-- 缓存：首次按需加载，之后复用
local _configMap  = nil
local _langMap    = nil
local _surveyMap  = nil

-- ------------------------------------------------------------
-- 内部：取 luaxml 表
-- ------------------------------------------------------------
local function loadGroup(group)
    return luaXmlController:getGroupByKey(group) or {}
end

local function getConfigMap()
    if _configMap == nil then
        _configMap = loadGroup(CONFIG_GROUP) or {}
    end
    return _configMap
end

local function getLangMap()
    if _langMap == nil then 
        _langMap = {}
        local langMap = loadGroup(LANG_GROUP) or {}

         for k, v in pairs(langMap) do
            _langMap[v.original_lang] = v.target_lang
         end
    end
    return _langMap
end

local function getSurveyMap()
    if _surveyMap == nil then
        local surveyMap = loadGroup(SURVEY_GROUP) or {}
        _surveyMap = {}
        for k, v in pairs(surveyMap) do
            _surveyMap[v.survey_id] = v
        end
    end

    return _surveyMap
end

-- ------------------------------------------------------------
-- 内部：取当前语言（cocos 原始值，Native 负责转腾讯语言码）
-- ------------------------------------------------------------
local function getCurGameLang()
    local ok, lang = pcall(function()
        return LocalController:call("getLanguageFileName")
    end)
    if ok and type(lang) == "string" and lang ~= "" then
        return lang
    end
    return "en"
end

-- ------------------------------------------------------------
-- 内部：appId（配表 > 默认值）
-- ------------------------------------------------------------
local function resolveAppId()
    local cfg = getConfigMap()
    if cfg then
        -- 支持两种写法：cfg.appId = "xxx"  或  cfg.global = { appId="xxx" }
        local v = cfg.appId or (cfg.global and cfg.global.appId)
        if v and tostring(v) ~= "" then
            return tostring(v)
        end
    end
    return DEFAULT_APP_ID
end


--- 原始入口（快速验证 / 不依赖配表）
-- @param surveyId string  腾讯问卷 ID
-- @param url      string  问卷链接
-- @param lang     string  可空，空串走默认（cocos 当前语言 → 腾讯语言码）
-- @param appId    string  可空，空串走配表/默认值
-- @param roleId   string  可空，空串走 playerInfo.uid
function TXSurveyManager.openRaw(surveyId, url, lang, appId, roleId)
    if not surveyId or surveyId == "" or not url or url == "" then
        dump("TXSurveyManager.openRaw: missing surveyId/url", "survey")
        return false
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local pId = playerInfo:getProperty("uid")

    lang   = lang   or TXSurveyManager.getLangForGame(getCurGameLang())
    appId  = appId  or resolveAppId()
    roleId = roleId or tostring(pId or "")
    if lang == "" then
        lang = TXSurveyManager.getLangForGame(getCurGameLang())
    end
    TXSurveyController:call("getInstance"):call(
        "openSurvey", appId, roleId, surveyId, url, lang)
    return true
end

--- 语言转换：cocos 设置语言 → 腾讯问卷语言码
-- 表里没有映射则直接返回玩家设置语言
-- @param gameLang string cocos 的原始语言码（如 "zh_CN"、"en"）
-- @return string
function TXSurveyManager.getLangForGame(gameLang)
    gameLang = gameLang or getCurGameLang()
    local map = getLangMap()
    if map and map[gameLang] then
       
        return map[gameLang]
    end
    return "en"
end

--- 取场景配置（业务侧按需调用，例如判断是否显示入口）
-- @param sceneKey string
-- @return table|nil
function TXSurveyManager.getSceneCfg(sceneKey)
    if not sceneKey then return nil end
    return getSurveyMap()[sceneKey]
end

--- 取当前 appId（联调/调试用）
-- @return string
function TXSurveyManager.getAppId()
    return resolveAppId()
end

--- 清缓存（热更 / 切账号 / 切语言时调用）
function TXSurveyManager.clearCache()
    _configMap = nil
    _langMap   = nil
    _surveyMap = nil
end


function TXSurveyManager.openSurvey(id)
    local appId  = TXSurveyManager.getAppId()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local roleId = playerInfo.uid or ""
    local lang   =  TXSurveyManager.getLangForGame(getCurGameLang())
    local surveyData = TXSurveyManager.getSceneCfg(id)

    if not surveyData then
        dump("TXSurveyManager.openSurvey: unknown sceneKey=" .. tostring(id), "survey")
        return false
    end
    local surveyId = tostring(surveyData.survey_id or "")
    local url      = tostring(surveyData.survey_url or "")
 
     TXSurveyController:call("getInstance"):call(
        "openSurvey", appId, roleId, surveyId, url, lang)
end 


return TXSurveyManager
