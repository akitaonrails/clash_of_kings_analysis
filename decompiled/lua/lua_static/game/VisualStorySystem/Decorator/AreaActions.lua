--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       area 装饰器                                            *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local AreaActions = class("AreaActions")

--[[********************************************************************************************
 * areaC -- 显示 area 标示框                                                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function AreaActions:areaC(config, callback)
    self.config   = config
    self.callback = callback

    local name = string.split(config.origin.param, "|")[1]
    registerScriptObserver(self, self.onFinish, "areaOverScript")
    local rel = ScriptGuideController:call("share"):call("showArea1", name, false )

    if rel == false then 
        local dnfNextC = string.split(config.origin.param, "|")[2]
        dump(dnfNextC)
        callback( config, dnfNextC )
    end
end

--[[********************************************************************************************
 * onFinish -- 引导完成回调                                                                      *
 *             玩家点击屏幕任意区域，都会关闭当前 area ，并回调此函数                                  *
 *                                                                                             *
 *=============================================================================================]]
function AreaActions:onFinish()
    unregisterScriptObserver(self, "areaOverScript")
    if not LuaScriptGuideController:getInstance():isGuideInProgress() then
        self.callback = nil
        return
    end
    if self.callback then
        self.callback( self.config )
    end
end

return AreaActions