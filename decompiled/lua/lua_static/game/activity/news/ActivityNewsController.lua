local ActivityNewsController = class('ActivityNewsController')
local Utils = Drequire('game.formationTrain.utils.Utils')
local json = require("CommonLib.dkjson")
local NEWS_KEY_READ = 'news_key_read'

local instance = nil
function ActivityNewsController:getInstance()
    if not instance then
        instance = ActivityNewsController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
        instance:init()
    end
    return instance
end

function ActivityNewsController:ctor()
    self.activityId = '57677'
    self.m_showIcon = false --icon是否显示
    self.m_icon_cfg = {iconName = "game.activity.news.ActivityNewsIcon", iconType = 6, order = 2.13}
    self.m_activity_news_cfg = nil
    self.m_readStatus = {}
end

function ActivityNewsController:init()
    
end

function ActivityNewsController:purge()
    instance = nil
end

function ActivityNewsController:setShowIcon(isShow)
    self.m_showIcon = isShow
end

function ActivityNewsController:isOpen()
	-- 入口的开关
    local open = isFunOpenByKey('activity_news')
    if not open then
        return
    end
    if isCrossServerNow() then return false end
    local obj = ActivityController:call("getActObj", self.activityId)
	if not obj then return false end
	local nowtime = tonumber(GlobalData:call("getWorldTime"))
	local sT = tonumber(obj:getProperty("startTime"))
	local eT = tonumber(obj:getProperty("endTime"))
    if nowtime >= sT and nowtime < eT then
		return true
    end
    return false
end

function ActivityNewsController:checkNewsIcon()
    -- 添加Icon
    if not self:isOpen() then
        return
    end
    if self.m_showIcon then
        return
    end
    CCLoadSprite:call("loadDynamicResourceByName", "activity_news")
    self:initReadStatus()
	UiCompoentControoller.getIconEvent():emit({icon_cfg = self.m_icon_cfg, eventType = "create"})
end

function ActivityNewsController:checkRemoveIcon()
    -- 移出Icon
    if not self.m_showIcon then
        return
    end
    if self:isOpen() then
        return
    end
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self.m_icon_cfg, eventType = "destroy"})
end

function ActivityNewsController:getActivityNewsCfg()
    -- 初始化配置
    if self.m_activity_news_cfg then
        return self.m_activity_news_cfg 
    end
    self.m_activity_news_cfg  = luaXmlController:getGroupByKey('luaxml_activity_news')
    return self.m_activity_news_cfg
end

function ActivityNewsController:getNewsList()
    -- 显示的数据
    local obj = ActivityController:call("getActObj", self.activityId)
	if not obj then return {} end
    local sT = tonumber(obj:getProperty("startTime"))
	local eT = tonumber(obj:getProperty("endTime"))
    local curTime = getTimeStamp()  
    local group = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "para1")  
    local ret = {}
    local cfg = self:getActivityNewsCfg()
    for k,v in pairs(cfg) do
        if v.group == group then
            local time = Utils.formatDateToTime(v.showtime)
            if curTime>=time then
                table.insert(ret, v)
            end
        end
    end
    table.sort(ret, function (a,b)
        local aT = a.showtime
        local bT = b.showtime
        if aT ~= bT then
            return aT<bT
        end
        return a.id>b.id
    end)
    return ret
end

function ActivityNewsController:setReadState(newsId)
    -- 设置读状态
    if self.m_readStatus[newsId] then
        return
    end
    self.m_readStatus[newsId] = '1'
    local str = json.encode(self.m_readStatus)
    cc.UserDefault:getInstance():setStringForKey(NEWS_KEY_READ, str)
end

function ActivityNewsController:getReadState(newsId)
    -- 获取读的状态
    return not not self.m_readStatus[newsId]
end

function ActivityNewsController:initReadStatus()
    local str = cc.UserDefault:getInstance():getStringForKey(NEWS_KEY_READ, "{}")
    local tbl = json.decode(str) or {}
    self.m_readStatus = tbl
end

function ActivityNewsController:checkRed()
    -- 小红点
    local news = self:getNewsList()
    for i,v in ipairs(news) do
        if not self:getReadState(v.id) then
            return true
        end
    end
    return false
end

return ActivityNewsController