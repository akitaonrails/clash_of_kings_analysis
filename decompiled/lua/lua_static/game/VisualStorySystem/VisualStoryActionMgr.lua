--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          动作管理器                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local VisualStoryActionMgr = class("VisualStoryActionMgr")

-- 单步引导最长等待（秒）；某一步在时间内未回调完成则视为该步卡死，整段引导强制结束。
local DEFAULT_SCRIPT_GUIDE_STEP_TIMEOUT_SEC = 10
-- 功能开关：与 functionopen 配表一致，未开启时不注册单步超时定时器
local SCRIPT_GUIDE_STEP_TIMEOUT_FUN_KEY = "script_guide_step_timeout"

--[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActionMgr:ctor()
    self.actorFinder = Drequire("game.VisualStorySystem.VisualStoryActorFinder"):new()
    self._guideStepWatchdogStack = {}
end

function VisualStoryActionMgr:isScriptGuideStepTimeoutOpen()
    -- if CCCommonUtilsForLua and CCCommonUtilsForLua.isFunOpenByKey then
    --     return CCCommonUtilsForLua:isFunOpenByKey(SCRIPT_GUIDE_STEP_TIMEOUT_FUN_KEY)
    -- end
    return false
end

function VisualStoryActionMgr:getScriptGuideStepTimeoutSec()
    if not self:isScriptGuideStepTimeoutOpen() then
        return 0
    end
    return DEFAULT_SCRIPT_GUIDE_STEP_TIMEOUT_SEC
end

function VisualStoryActionMgr:_cancelAllStepWatchdogs()
    local st = self._guideStepWatchdogStack
    if not st then return end
    local sch = cc.Director:getInstance():getScheduler()
    for i = #st, 1, -1 do
        local eid = st[i]
        if eid then
            pcall(function() sch:unscheduleScriptEntry(eid) end)
        end
        st[i] = nil
    end
    self._guideStepWatchdogStack = {}
end

function VisualStoryActionMgr:_popAndCancelTopStepWatchdog()
    local st = self._guideStepWatchdogStack
    if not st or #st == 0 then return end
    local eid = table.remove(st)
    if eid then
        pcall(function()
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(eid)
        end)
    end
end

function VisualStoryActionMgr:_armStepWatchdogForCurrentBegin()
    local delay = self:getScriptGuideStepTimeoutSec()
    if not delay or delay <= 0 then
        return
    end
    local st = self._guideStepWatchdogStack
    local entryId
    local mgr = self
    entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function()
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entryId)
        mgr:_onStepWatchdogFire(entryId)
    end, delay, false)
    table.insert(st, entryId)
end

function VisualStoryActionMgr:_onStepWatchdogFire(entryId)
    local st = self._guideStepWatchdogStack
    if st then
        for i = #st, 1, -1 do
            if st[i] == entryId then
                table.remove(st, i)
                break
            end
        end
    end
    if (self._guideActionDepth or 0) <= 0 then
        return
    end
    Dprint("VisualStoryActionMgr script guide step timeout, force end (entry cleared)")
    self:_cancelAllStepWatchdogs()
    self._guideActionDepth = 0
    self._actionCompleteDepth = 0
    pcall(function()
        local L = Drequire("game.VisualStorySystem.LuaScriptGuideController").getInstance()
        L:onScriptGuideSessionAborted("step_timeout")
    end)
end

--[[********************************************************************************************
 * setFlowNextDelegate -- 设置流程回调函数                                                        *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActionMgr:setFlowNextDelegate(callback)
    self.flowNextDelegate = callback
end

--[[********************************************************************************************
 * isGuideInProgress -- 是否有引导动作正在执行（含延迟等待、异步步骤未回调）                            *
 *                                                                                             *
 * RETURN: true 表示引导流程尚未走完                                                             *
 *=============================================================================================]]
function VisualStoryActionMgr:isGuideInProgress()
    return (self._guideActionDepth or 0) > 0
end

function VisualStoryActionMgr:_onGuideActionBegin()
    self:_armStepWatchdogForCurrentBegin()
    self._guideActionDepth = (self._guideActionDepth or 0) + 1
end

function VisualStoryActionMgr:_onGuideActionEnd()
    self:_popAndCancelTopStepWatchdog()
    local d = (self._guideActionDepth or 0) - 1
    self._guideActionDepth = d > 0 and d or 0
    if self._guideActionDepth == 0 then
        self:_cancelAllStepWatchdogs()
        self._actionCompleteDepth = 0
        pcall(function()
            Drequire("game.VisualStorySystem.LuaScriptGuideController").getInstance():notifyAllScriptGuideActionsEnded()
        end)
    end
end

--[[********************************************************************************************
 * run -- 运行一条 脚本 配置                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActionMgr:run(config)
    local type_actor = config.origin.type
    local actor      = config.origin.actor
    local action     = config.origin.action
    local actorObj   = self.actorFinder:find( type_actor, actor )
    
    if actorObj == nil then 
        Dprint("VisualStoryActionMgr actor not found: "..type_actor..", "..actor)
        return
    end

    self:_onGuideActionBegin()
    local cb = function(c, dnfNextC) self:actionCompleteCallback(c, dnfNextC) end
    if config.origin.delay ~= nil and tonumber(config.origin.delay) > 0 then 
        local entryId
        entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) 
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entryId)
            local ok, err = pcall(function()
                actorObj[action](actorObj, config, cb)
            end)
            if not ok then
                self:_onGuideActionEnd()
                Dprint("VisualStoryActionMgr action error (delayed): "..tostring(err))
            end
        end, tonumber(config.origin.delay), false)
    else
        local ok, err = pcall(function()
            actorObj[action](actorObj, config, cb)
        end)
        if not ok then
            self:_onGuideActionEnd()
            Dprint("VisualStoryActionMgr action error: "..tostring(err))
        end
    end
end

--[[********************************************************************************************
 * actionCompleteCallback -- 动作完成后回调函数                                                   *
 *                           该函数由外部注入系统内的action执行后调用，并将执行的配置数据作为参数传递     *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActionMgr:actionCompleteCallback(config, dnfNextC)
    local function finishAction()
        self:_onGuideActionEnd()
    end
    if self.flowNextDelegate == nil then
        finishAction()
        return
    end
    -- 先结束当前步计数再 next，避免同步链式 trigger 时「下一步已 +1、上一步尚未 -1」与重入延迟回调交错导致 _guideActionDepth 卡死
    -- 同栈重入时仍推迟 delegate，避免栈溢出
    self._actionCompleteDepth = (self._actionCompleteDepth or 0) + 1
    local delegate = self.flowNextDelegate
    if self._actionCompleteDepth > 1 then
        local entryId
        entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt)
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entryId)
            finishAction()
            delegate(config, dnfNextC)
        end, 0, false)
        self._actionCompleteDepth = self._actionCompleteDepth - 1
    else
        finishAction()
        delegate(config, dnfNextC)
        self._actionCompleteDepth = self._actionCompleteDepth - 1
    end
end

return VisualStoryActionMgr