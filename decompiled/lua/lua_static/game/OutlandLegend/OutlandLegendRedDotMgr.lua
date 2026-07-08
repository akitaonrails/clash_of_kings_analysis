local superClass = require("game.RedDotMgr.RedDotMgr")
local OutlandLegendRedDotMgr = class("OutlandLegendRedDotMgr",superClass)
local OL_ChapterController = require("game.OutlandLegend.task.OLegendChapterController").getInstance()
local OLegendReportController = require("game.OutlandLegend.report.OLegendReportController").getInstance()

local _instances = nil
function OutlandLegendRedDotMgr.getInstance()
    if _instances == nil then
        _instances = OutlandLegendRedDotMgr.new("OutlandLegend")
        guiCommonGlobal.controllerAutoPurge(_instances)
    end
    return _instances
end

function OutlandLegendRedDotMgr:reset(  )
    superClass.reset(self)
    
    self.m_data = {}
    self.m_dotKeys = {"_oleRdChapter", "_oleRdTj"}
end

function OutlandLegendRedDotMgr:getDotKeys(  )
    return self.m_dotKeys
end

function OutlandLegendRedDotMgr:_oleRdChapter()
    local count = OL_ChapterController:getChapterRedPtCount()
    return count
end

function OutlandLegendRedDotMgr:_oleRdTj()
    local count = OLegendReportController:getTjRedPtCount()
    return count
end

function OutlandLegendRedDotMgr:_checkActHasRedDots(oneKey, msgStr)
    local function checkRedDotByKey(v)
        local red_cnt = self[v](self)
        if red_cnt > 0 then
            self:addDot(v, true)
        else
            self:removeDot(v,true)
        end
    end

    local dotkeys = self:getDotKeys()
    if not string.isNilOrEmpty(oneKey) then
        checkRedDotByKey(oneKey)
        if not string.isNilOrEmpty(msgStr) then
            gNotifierCenter:trigger(msgStr)
        end
    else
        for _,v in ipairs(dotkeys) do
            checkRedDotByKey(v)
        end
    end
end

function OutlandLegendRedDotMgr:checkActHasRedDots()
    local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
    local openState = OL_Controller:checkOpen()
    if openState and not isCrossServerNow() and table.isNilOrEmpty(self.m_data) then
        OL_ChapterController:reqChapterRewardStatus()
        OL_Controller:requesMonsterList()
        OLegendReportController:reqGetTjCollectInfo()
    else
        self:_checkActHasRedDots()
    end
end

function OutlandLegendRedDotMgr:checkHasDots()
    local showPt = false
    local dotkeys = self:getDotKeys()
    for _,v in ipairs(dotkeys) do
        local state = self:hasDot(v)
        if state then
            showPt = true
        end
    end
    return showPt
end

function OutlandLegendRedDotMgr:cleanRedDotArr(  )
    self.m_redDotArr = {}
end

function OutlandLegendRedDotMgr:syncData( key, tbl )
    if key ~= self:getChapterRewardStatusCmd() and key ~= self:getTjInfoCmd() then
        return
    end

    self.m_data[key] = tbl
    self:checkActHasRedDots()
end

function OutlandLegendRedDotMgr:getChapterRewardStatusCmd()
    return "outland.chapter.taskgroup.rewardStatus"
end

function OutlandLegendRedDotMgr:getTjInfoCmd()
    return "outland.report.tujian.info"
end

return OutlandLegendRedDotMgr