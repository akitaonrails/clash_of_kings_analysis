--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       arrow 装饰器                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArrowActions = class("ArrowActions")

-- 单例复用 + 连点：只完成一次，避免重复 next。
function ArrowActions:_completeOnce(config, dnfNextC)
    Dprint("[SG] ArrowActions:_completeOnce id="..tostring(config.origin.id).." dnfNextC="..tostring(dnfNextC))
    if self._arrowStepDone then
        Dprint("[SG] ArrowActions:_completeOnce SKIP (already done) id="..tostring(config.origin.id))
        return
    end
    if not LuaScriptGuideController:getInstance():isGuideInProgress() then
        Dprint("[SG] ArrowActions:_completeOnce SKIP (guide not in progress) id="..tostring(config.origin.id))
        unregisterScriptObserver(self, "arrowOverScript")
        self.callback = nil
        return
    end
    self._arrowStepDone = true
    unregisterScriptObserver(self, "arrowOverScript")
    local cb = self.callback
    self.callback = nil
    Dprint("[SG] ArrowActions:_completeOnce -> calling callback id="..tostring(config.origin.id))
    if cb then
        cb(config, dnfNextC)
    end
end

--[[********************************************************************************************
 * clickC -- 箭头出现在按钮，玩家点击按钮，触发按钮效果，执行next                                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function ArrowActions:clickC(config, callback)
    Dprint("[SG] ArrowActions:clickC id="..tostring(config.origin.id).." param="..tostring(config.origin.param))
    unregisterScriptObserver(self, "arrowOverScript")
    self._arrowStepDone = false
    self.config   = config
    self.callback = callback

    registerScriptObserver(self, self.onFinish, "arrowOverScript")

    local pars = string.split(config.origin.param, "|")
    local name = pars[1]
    local dir  = pars[2]
    Dprint("[SG] ArrowActions:clickC -> showArrow1 name="..tostring(name).." dir="..tostring(dir))
    local rel = ScriptGuideController:call("share"):call("showArrow1", name, tonumber(dir), true)
    Dprint("[SG] ArrowActions:clickC showArrow1 result="..tostring(rel).." id="..tostring(config.origin.id))
    if rel == false then 
        Dprint("[SG] ArrowActions:clickC showArrow1 FAILED -> _completeOnce id="..tostring(config.origin.id))
        self:_completeOnce(config, pars[3])
    end
end

--[[********************************************************************************************
 * showC -- 箭头出现在按钮，玩家点击任意位置，都被认为完成引导，执行next                                *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function ArrowActions:showC(config, callback)
    unregisterScriptObserver(self, "arrowOverScript")
    self._arrowStepDone = false
    self.config   = config
    self.callback = callback

    registerScriptObserver(self, self.onFinish, "arrowOverScript")
    local pars = string.split(config.origin.param, "|")
    local name = pars[1]
    local dir  = pars[2]
    local rel = ScriptGuideController:call("share"):call("showArrow1", name, tonumber(dir), false)
    if rel == false then 
        self:_completeOnce(config, pars[3])
    end
end

--[[********************************************************************************************
 * onFinish -- 引导完成回调                                                                      *
 *             玩家点击屏幕任意区域，都会关闭当前 area ，并回调此函数                                  *
 *                                                                                             *
 *=============================================================================================]]
function ArrowActions:onFinish()
    Dprint("[SG] ArrowActions:onFinish id="..tostring(self.config.origin.id))
    self:_completeOnce(self.config, nil)
end

return ArrowActions
