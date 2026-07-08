local kpiCenterActivityPageController = class("kpiCenterActivityPageController")
local open_act_handler = {}

local _instance = nil
function kpiCenterActivityPageController.getInstance()
	if _instance == nil then
		_instance = kpiCenterActivityPageController.new()
	end
	return _instance
end

function kpiCenterActivityPageController:ctor()
    self.m_activityPageTbl = {}
    self.m_dailyPageTbl = {}

    self:initActHandler()
    self:initPageTbl()    
end

function kpiCenterActivityPageController:purge()
    _instance = nil
end

function kpiCenterActivityPageController:initActHandler()
    for i, data in ipairs(WelfareIntegrateMainController.getAllCtrlers()) do
        -- dump(data, i)
        
        if data.key == "integrateBuyPackgeDaily" then
            open_act_handler["57486"] = data.last_inst --日进斗金
        elseif data.key == "integrateMustBuyDaily" then
            open_act_handler["57489"] = data.last_inst --每日必买
        elseif data.key == "integrateDailyRecharge" then
            open_act_handler["exchangeID1"] = data.last_inst --每日好礼
        elseif data.key == "integrateFirstCharge" then
            open_act_handler["exchangeID2"] = data.last_inst --首充礼包
        elseif data.key == "FestivalSigned" then
            open_act_handler["57439"] = data.last_inst --节日打卡
        end
    end

    -- dump(open_act_handler, "open_act_handler")
end

function kpiCenterActivityPageController:initPageTbl()
    self.m_activityPageTbl = {}
    self.m_dailyPageTbl = {}

    local infoList = CCCommonUtilsForLua:getGroupByKey("KPI_Center")

    -- dump(infoList)

    for key, info in pairs(infoList) do
        -- dump(info, key)
-- [16:38:14.467][17fdc600][CRI](LUA) $$$ -     "54105301" = {
-- [16:38:14.467][17fdc600][CRI](LUA) $$$ -         "id"      = "54105301"
-- [16:38:14.467][17fdc600][CRI](LUA) $$$ -         "pageID"  = "9012510"
-- [16:38:14.468][17fdc600][CRI](LUA) $$$ -         "panelID" = "57159"
-- [16:38:14.468][17fdc600][CRI](LUA) $$$ -         "type"    = "1"
-- [16:38:14.468][17fdc600][CRI](LUA) $$$ -     }

        if info.type == "1" then
            self.m_activityPageTbl[#self.m_activityPageTbl + 1] = info --超值活动
        elseif info.type == "2" then
            self.m_dailyPageTbl[#self.m_dailyPageTbl + 1] = info --日常福利
        end
    end

    table.sort(self.m_activityPageTbl, function(a, b)
        return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
    end)

    -- dump(self.m_activityPageTbl, "m_activityPageTbl")

    table.sort(self.m_dailyPageTbl, function(a, b)
        return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
    end)

    -- dump(self.m_dailyPageTbl, "m_dailyPageTbl")
end

local MARK_START_TIME_KEY = 'kpiCenter_StartTime_'

function kpiCenterActivityPageController:createListFromPageTbl(tbl, parent, isActivityPage)
    local list = {}
    local now = getWorldTime()

    for i, config in ipairs(tbl) do
        -- dump(config, i)

        local ready = false

        local item = {}
        item.id = config.id
        item.controlType = 1
        item.parent = parent

        local preStartTime = 0
        local startTime = 0
        local endTime = 0
        local isFirst = false
        local isHot = false
        local isToday = false

        if config.pageID ~= nil and config.pageID ~= "" then
            local info = ActivityController:call("getActPageInfo", config.pageID)

            -- dump(info, config.pageID)

            if info == nil then
                info = ActivityPageController:getDailyPageInfo(config.pageID)
            end

            -- dump(info, config.pageID)

            if info == nil then
                cclog("kpiCenterActivityPageController:createListFromPageTbl info("..config.pageID..") is null")
            else
                local panelID = info:call("getCallActivityId")

                -- dump(panelID, "getCallActivityId")

                preStartTime = cc.UserDefault:getInstance():getIntegerForKey(MARK_START_TIME_KEY .. config.pageID, 0)
                
                if config.pageID == "9012501" and RepayController.getInstance():isBegin() then --累计充值
                    startTime = RepayController.getInstance().m_startTime
                else
                    local getActObj = ActivityController:call("getActObj", panelID)
                    if getActObj then
                        startTime = tonumber(getActObj:getProperty("startTime"))
                    end
                end

                endTime = info:call("getEndTime")

                if panelID ~= nil and panelID ~= "" and panelID ~= "0" then
                    -- dump(ActivityController:isActivityOpenWithTime(panelID), "ActivityController:isActivityOpenWithTime()")
                    -- dump(self:checkOpen(panelID), "self:checkOpen()")
                    
                    if ActivityController:isActivityOpenWithTime(panelID) and self:checkOpen(panelID) then
                        item.pageID = config.pageID
                        item.pageInfo = info
                        ready = true
                    end
                else
                    item.pageID = config.pageID
                    item.pageInfo = info
                    ready = true
                end
            end
        end

        if config.panelID ~= nil and config.panelID ~= "" then
            local info = ActivityController:call("getActObj", config.panelID)

            -- dump(info, config.panelID)

            if info == nil then
                cclog("kpiCenterActivityPageController:createListFromPageTbl info("..config.panelID..") is null")
            else
                

                if preStartTime == 0 then
                    preStartTime = cc.UserDefault:getInstance():getIntegerForKey(MARK_START_TIME_KEY .. config.panelID, 0)
                end
                
                if startTime == 0 then
                    startTime = tonumber(info:getProperty("startTime"))
                end

                if endTime == 0 then
                    endTime = tonumber(info:getProperty("endTime"))
                end

                -- dump(ActivityController:isActivityOpenWithTime(config.panelID), "ActivityController:isActivityOpenWithTime()")
                -- dump(self:checkOpen(config.panelID), "self:checkOpen()")

                if ActivityController:isActivityOpenWithTime(config.panelID) and self:checkOpen(config.panelID) then
                    item.panelID = config.panelID
                    item.panelInfo = info
                    ready = true
                end
            end
        end

        if config.exchangeID ~= nil and config.exchangeID ~= "" then
            if self:checkOpen("exchangeID"..config.exchangeID) then
                item.exchangeID = config.exchangeID
                ready = true
            end
        end

        if startTime > 0 then
            isFirst = startTime > preStartTime
            isToday = math.floor(startTime / 86400) == math.floor(now / 86400)
        end

        if endTime > 0 then
            isHot = (endTime - now) <= 86400
        end

        item.startTime = startTime
        item.endTime = endTime
        item.isFirst = isFirst and isToday and (not isHot) and isActivityPage --今天首次打开界面时 今天开始的且今天不结束的活动提示NEW 排序在最前面
        item.isToday = isToday and isActivityPage --今天开始的活动 排序在HOT后面
        item.isHot = isHot and isActivityPage --今天结束的活动提示HOT 排序在NEW后面

        if config.pageID == "9012535" or config.panelID == "57415" then
            -- 双享好礼 策划特别要求 这个活动 不参与提示
            item.isFirst = false
            item.isHot = false
            item.isToday = false
        end

        if ready then
            list[#list + 1] = item
        end
    end

    return list
end

function kpiCenterActivityPageController:isShowActivityPage(pageIndex)
    local isShow = false
    local now = getWorldTime()
    local tbl = pageIndex == 1 and self.m_activityPageTbl or self.m_dailyPageTbl
    for i, config in ipairs(tbl) do
        local ready = false
        if config.pageID ~= nil and config.pageID ~= "" then
            local info = ActivityController:call("getActPageInfo", config.pageID)
            if info == nil then
                info = ActivityPageController:getDailyPageInfo(config.pageID)
            end
            if info == nil then
                cclog("kpiCenterActivityPageController:createListFromPageTbl info("..config.pageID..") is null")
            else
                local panelID = info:call("getCallActivityId")
                if panelID ~= nil and panelID ~= "" and panelID ~= "0" then
                    if ActivityController:isActivityOpenWithTime(panelID) and self:checkOpen(panelID) then
                        ready = true
                    end
                else
                    ready = true
                end
            end
        end

        if config.panelID ~= nil and config.panelID ~= "" then
            local info = ActivityController:call("getActObj", config.panelID)
            if info == nil then
                cclog("kpiCenterActivityPageController:createListFromPageTbl info("..config.panelID..") is null")
            else
                if ActivityController:isActivityOpenWithTime(config.panelID) and self:checkOpen(config.panelID) then
                    ready = true
                end
            end
        end

        if config.exchangeID ~= nil and config.exchangeID ~= "" then
            if self:checkOpen("exchangeID"..config.exchangeID) then
                ready = true
            end
        end

        if ready then
            isShow = true
            break
        end
    end
    return isShow
end

function kpiCenterActivityPageController:getActivityPageTbl(parent)    
    return self:createListFromPageTbl(self.m_activityPageTbl, parent, true)
end

function kpiCenterActivityPageController:getDailyPageTbl(parent)
    return self:createListFromPageTbl(self.m_dailyPageTbl, parent, false)
end

function kpiCenterActivityPageController:createView(viewSize)
    local view = Drequire("game.kpiCenter.ActivityPage.kpiCenterActivityPageView1"):create(viewSize)
    return view
end

function kpiCenterActivityPageController:createView2(viewSize)
    local view = Drequire("game.kpiCenter.ActivityPage.kpiCenterActivityPageView2"):create(viewSize)
    return view
end

function kpiCenterActivityPageController:createPopupView(actid, viewSize)
    -- dump(open_act_handler, "open_act_handler")
    -- dump(open_act_handler[actid], actid)
    
    if open_act_handler[actid] ~= nil then
        local layer = open_act_handler[actid]:createView(viewSize)
        if layer ~= nil then
            return layer, open_act_handler[actid]:getObjName()
        end
    else
        cclog("kpiCenterActivityPageController open_act_handler["..actid.."] is empty")
    end

    return nil
end

function kpiCenterActivityPageController:checkOpen(actid)
    local hd = open_act_handler[actid]

    if hd ~= nil then
        if hd.checkOpenForKPICenter ~= nil then
            return hd:checkOpenForKPICenter()
        end

        if hd.checkOpen ~= nil then
            return hd:checkOpen()
        end
    end

    hd = ActivityController:getCheckOpenActHandler(actid)

    if hd ~= nil and type(hd) == "function" then
        hd = hd()
    end

    if hd ~= nil then
        if hd.checkOpenForKPICenter ~= nil then
            return hd:checkOpenForKPICenter()
        end

        if hd.checkOpen ~= nil then
            return hd:checkOpen()
        end

        if hd.isOpen ~= nil then
            return hd:isOpen(actid)
        end
    end

    return true
end

function kpiCenterActivityPageController:hasTipFromPageTbl(pageTbl)
    for i, config in ipairs(pageTbl) do
        local actId = ""

        if config.exchangeID ~= nil and config.exchangeID ~= "" then
            actId = "exchangeID"..config.exchangeID
        elseif config.panelID ~= nil and config.panelID ~= "" then
            actId = config.panelID
        elseif config.pageID ~= nil and config.pageID ~= "" then
            actId = config.pageID
        end

        local hasDot = require("game.RedDotMgr.KpiActRedDotMgr").getInstance(1):hasDot(actId)
        if hasDot then return true end
    end

    return false
end

function kpiCenterActivityPageController:activityPageHasTip()
    return self:hasTipFromPageTbl(self.m_activityPageTbl)
end

function kpiCenterActivityPageController:dailyPageHasTip()
    return self:hasTipFromPageTbl(self.m_dailyPageTbl)
end

return kpiCenterActivityPageController