local ActivityPageController = class("ActivityPageController")
local check_open_handler = {}
local open_actPage_handler = {}
-------------------------------------- 活动页具体内容部分 start --------------------------------------
local ActivityPageInfo = class("ActivityPageInfo")
function ActivityPageInfo:ctor(data)
    -- dump(data, "ActivityPageInfo:ctor data is:")
    self.m_id = data.id
    self.endTime = tonumber(data.endTime)
    if self.endTime > 3000000000 then
        self.endTime = self.endTime / 1000
    end
    self.actPageHandler = data.actPageHandler

    if data.md5 then
        self.md5 = data.md5
    elseif isIOS() then
        self.md5 = data.iosmd5 or ""
    else
        self.md5 = data.androidmd5 or ""
    end
    if self.md5 ~= "" and LuaController:call("checkLib", self.m_id, self.md5) == false then
        LuaController:call("luaUpdateNewResource", self.m_id, self.md5, 7)
    end

    self.m_activityId = CCCommonUtilsForLua:getPropById(self.m_id, "call_activity")
    if self.m_activityId == "" then
        self.m_activityId = "0"
    end
    
    local ids = CCCommonUtilsForLua:getPropById(self.m_id, "id")
    self.m_ids = ids
    self.hasDowloadRes = false
    return self
end

function ActivityPageInfo:call(funName)
    -- 兼容之前的call调用模式
    if funName == "getName" then
        return self:getName()
    elseif funName == "getDesc" then
        return self:getDesc()
    elseif funName == "getDescDialog" then
        return self:getDescDialog()
    elseif funName == "getCallActivityId" then
        return self:getCallActivityId()
    elseif funName == "getCallActivityObj" then
        return self:getCallActivityObj()
    elseif funName == "getSort" then
        return self:getSort()
    elseif funName == "getAdFrame" then
        return  self:getAdFrame()
    elseif funName == "getEndTime" then
        return self:getEndTime()
    end
end

function ActivityPageInfo:loadResource(  )
    if self.md5 == "" then
        return
    end
    local dypath = cc.FileUtils:getInstance():getWritablePath()
    local id = self.m_id
    local path = string.join("", dypath, "lua/", id, "/resources/activity_", id,"_new.plist")
    if self.hasDowloadRes == false then
        self.hasDowloadRes = LuaController:call("checkLib", id, self.md5)
    end
    if self.hasDowloadRes then
        if cc.FileUtils:getInstance():isFileExist(path) then
            cc.SpriteFrameCache:getInstance():addSpriteFrames(path)
        end
    end
end

function ActivityPageInfo:getName()
    local name = CCCommonUtilsForLua:getPropByIdGroup("activity_page",self.m_id, "name")
    return name ~= "" and getLang(name) or ""
end

function ActivityPageInfo:getDesc()
    return getLang(self:getDescDialog())
end

function ActivityPageInfo:getDescDialog()
    return CCCommonUtilsForLua:getPropByIdGroup("activity_page",self.m_id, "desc")
end

function ActivityPageInfo:getCallActivityId()
    return self.m_activityId
end

function ActivityPageInfo:getCallActivityObj()
    local act = nil
    if self.m_activityId ~= "0" then
        act = ActivityController:call("getActObj", self.m_activityId)
    end
    return act
end

function ActivityPageInfo:getSort()
    return self.m_weight or tonumber(CCCommonUtilsForLua:getPropByIdGroup("activity_page",self.m_id, "weight"))
end

function ActivityPageInfo:getEndTime()
    return self.endTime
end

function ActivityPageInfo:getAdFrame()
    if self.md5 then
        self:loadResource()
        local frame = CCLoadSprite:call("getSF", self.m_id .. "_ad1_new.png")
        if nil == frame then
            frame = CCLoadSprite:call("getSF", "activity_ad_beiyong.png")
        end
        return frame
    end

    -- local act = self:getCallActivityObj()
    -- local frame

    -- if act then
    --     frame = act:getAdFrame()
    -- else
    --     local picName = CCCommonUtilsForLua:getPropByIdGroup("activity_page", self.m_id, "Advertise_pic") .. ".png"
    --     frame = CCLoadSprite:call("getSF", picName)        
    -- end

    -- if not frame then
    --     frame = CCLoadSprite:call("getSF", "activity_ad_beiyong.png")
    -- end
    -- return frame
end

-- 取pageicon
function ActivityPageInfo:getIconFrame()
    local frame
    if self.md5 then
        self:loadResource()
        local iconName = string.join("", "activity_", self.m_id, "_list_cell_head_new.png")
        frame = CCLoadSprite:call("getSF", iconName)
    end

    if nil == frame then
        frame = CCLoadSprite:call("getSF", "Ativity_iconLogo_1.png")
    end
    return frame
end

function ActivityPageInfo:onTouchEvent()
    if self.m_id == "9012501" then
        require("game.LiBao.Repay.RepayController")
        if RepayController.getInstance():isBegin() then
            RepayController.getInstance():fireEvent("RepayViewCreate")
        end
    else
        if self.m_activityId ~= "0" then
            ActivityController.getInstance():shouActUIById(self.m_activityId)
        end
    end
end
-------------------------------------- 活动页具体内容部分 ended --------------------------------------
function ActivityPageController:ctor()
    self.m_infoList = {}
    self.m_dailyPageTbl = nil
    self.hasInit = false
    guiCommonGlobal.controllerAutoPurge(self)
end

function ActivityPageController:purge()
    self.hasInit = false
    self.m_dailyPageTbl = nil
end

function ActivityPageController:onPageRefresh()
    if self.m_dailyPageTbl then
        self.m_dailyPageTbl = nil
        self:initDailyPageTbl()
    end
end

function ActivityPageController:fireCommonEvent(newKey, data)
    if newKey == "paraseActObj" then
        local tbl = arrayToLuaTable(data)
        self:paraseActObj(tbl)
    end
end

function ActivityPageController:paraseActObj(data)
    -- dump(data, "ActivityPageController:paraseActObj is")
    self.m_infoList = {}
    for i, info in pairs(data) do
        -- 直接判断开关是否开启
        local funKey = CCCommonUtilsForLua:getPropById(info.id, "function_on")
        if funKey == "" or CCCommonUtilsForLua:isFunOpenByKey(funKey) then
            local cell = ActivityPageInfo.new(info)
            self.m_infoList[#self.m_infoList + 1] = cell
        end
    end
    table.sort( self.m_infoList, function(a, b)
            return (tonumber(a.m_id) or 0) < (tonumber(b.m_id) or 0)
        end)
    self:onPageRefresh()
    self.hasInit = true
end

function ActivityPageController:initDailyPageTbl()
    if self.m_dailyPageTbl == nil then
        self.m_dailyPageTbl = {}
        
        local dailyPageStr = CCCommonUtilsForLua:getPropByIdGroup("data_config", "daily_activity_page", "k1")
        local tbl = string.split(dailyPageStr, "|")
        if #tbl > 0 then
            for i, id in pairs(tbl) do
                local info = self:createDailyPageInfo(id)
                if info then
                    self.m_dailyPageTbl[id] = info
                end
            end
        end

        if CCCommonUtilsForLua:isFunOpenByKey("KPICenter") then
            local dailyPageStr = CCCommonUtilsForLua:getPropByIdGroup("data_config", "daily_activity_page_new", "k1")
            local tbl = string.split(dailyPageStr, "|")
            if #tbl > 0 then
                for i, id in pairs(tbl) do
                    local info = self:createDailyPageInfo(id)
                    if info then
                        self.m_dailyPageTbl[id] = info
                    end
                end
            end
        end
    end
end

function ActivityPageController:getSortedActivityPageIds()
    local pageIds = ActivityController:call("getSortedActivityPageIds")
    self:initDailyPageTbl()
    for idx, info in pairs(self.m_dailyPageTbl or {}) do
        pageIds:addObject(CCString:create(info.m_id))
    end
    return pageIds
end

-- activity_page
function ActivityPageController:getActivityPageList()
    if self.hasInit then
        -- return self.m_infoList
        local mainCityLv = FunBuildController:call("getMainCityLv")
        local tbl = {}
        for i, info in pairs(self.m_infoList) do
            local openLevel = CCCommonUtilsForLua:getPropById(info.m_id, "open_level")
            if openLevel == "" or mainCityLv >= tonumber(openLevel) then
                tbl[#tbl + 1] = info
            end
        end
        return tbl
    else
        return {}
    end
end

function ActivityPageController:getDailyPageInfo(pageId)
    self:initDailyPageTbl()
    return self.m_dailyPageTbl and self.m_dailyPageTbl[pageId]
end

function ActivityPageController:createDailyPageInfo(pageId)
    if pageId == nil or pageId == "" then
        return nil
    end
    if check_open_handler[pageId] and check_open_handler[pageId]() ~= true then
        return nil
    end
    if self.m_dailyPageTbl[pageId] then
        return self.m_dailyPageTbl[pageId]
    end
    local data = {}
    data.id = pageId
    data.endTime = "0"
    data.actPageHandler = open_actPage_handler[pageId]

    if isAndroid() then
        md5Str = CCCommonUtilsForLua:getPropByIdGroup("activity_page", pageId, "androidmd5")
    else
        md5Str = CCCommonUtilsForLua:getPropByIdGroup("activity_page", pageId, "iosmd5")
    end
    data.md5 = md5Str
    local cell = ActivityPageInfo.new(data)
    cell.beDailyPage = true
    self.m_dailyPageTbl[pageId] = cell
    return cell
end

check_open_handler["9012593"] = function()
    return require("game.LiBao.NewGrowthFundController").getInstance():checkBeOpen()
end

open_actPage_handler["9012593"] = function( openParams) --新手付费
    local view = Drequire("game.LiBao.NewGrowthFundView"):create()
    PopupViewController:addPopupInView(view)
end

check_open_handler["9012595"] = function()
    return require("game.WelfareIntegrate.dragonGift.integrateDragonGiftController"):isOpen()
end

open_actPage_handler["9012595"] = function( openParams) --龙之馈礼

    local view = Drequire("game.WelfareIntegrate.dragonGift.KpiIntegrateDragonGiftView"):create()
    PopupViewController:addPopupInView(view)
end


return ActivityPageController