-- @Author: tangwen
-- @Desc:   元旦转盘管理类
-- @Note:   None
local superClass = require("game.activity.BlackFriday2019.BlackFriday2019BasinMgr")
local NewYearDay2020BasinMgr = class("NewYearDay2020BasinMgr",superClass)
--[[
]]

local _instance = nil
function NewYearDay2020BasinMgr.getInstance()
    if _instance == nil then
        _instance = NewYearDay2020BasinMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewYearDay2020BasinMgr:isOpen(  )
    return require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance():isOpen()
end

function NewYearDay2020BasinMgr:getRedDotCount()
    local redpot = 0

    if not self:isOpen() then
       return 0
    end

    if table.isNilOrEmpty(self.m_curData) then 
        self:requestBowlInfo()
        return 0 
    end

    if (tonumber(self.m_curData.nextFreeTime) / 1000) > utils.timeNow() then
        redpot = 0
    else
        redpot = 1
    end

    return redpot
end

function NewYearDay2020BasinMgr:postRedCount()
    local count = self:getRedDotCount()
    if count > 0 then
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(1):addDot(self:getActId(),true)
    else
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(1):removeDot(self:getActId())
    end
end

function NewYearDay2020BasinMgr:getActId()
    return "57469"
end

return NewYearDay2020BasinMgr