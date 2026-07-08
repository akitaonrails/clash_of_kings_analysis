--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    业务逻辑层 脚本剧情系统入口                                  *
 *                                                                                             *
 *    引导配置表，script_index_luaxml.xml - luaxml_script_index                                  *
 *              <item id="10001" event="build_level_up" scriptId="3312231" group="stage_1" />  *
 *              id 为表唯一id ，作为触发查询凭证                                                   *
 *              event 是各个模块，关键事件名，根据各个模块自己定义                                    *
 *              group 字段，这个资源和原来的group作用一样，配置表名称                                 *
 *              scriptId 为 对应事件触发时，所执行的 脚本id                                         *
 *                                                                                             *
 *  软引导说明：软引导不再通过 push 第二参数控制，改由脚本配置表中                              *
 *              type=Story, action=setSoftGuideC, param=1 这一行配置决定是否为软引导           *
 *              同时需要后台功能开关 script_guide_soft 开启时才生效                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 * Functions:                                                                                  *
 *   --- PUBLIC ---                                                                            *
 *   LuaScriptGuideController.getInstance() - 获取单例对象                                       *
 *   push(eventName) -- 发布模块事件，软引导由配置表控制，不再接受 softGuide 参数         *
 *   isGuideInProgress -- 是否处于脚本引导执行中                                                    *
 *   getUiTouchGuideKey / setNextRunTouchPolicyKey / notifyAllScriptGuideActionsEnded — 主 UI 触摸策略用 *
 *                                                                                             *
 *   --- PRIVATE ---                                                                           *
 *   findScriptId                                                                              *
 *   runScript                                                                                 *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local LuaScriptGuideController = class("LuaScriptGuideController")
local _scriptGuideCtl = _scriptGuideCtl or nil

-- functionopen 配表开关；未开启时即使传入 softGuide=true 也按硬引导处理
local SCRIPT_GUIDE_SOFT_FUN_KEY = "script_guide_soft"

--[[********************************************************************************************
 * LuaScriptGuideController.getInstance() -- 单例模式，访问入口                                   *
 *                                                                                             *
 *=============================================================================================]]
function LuaScriptGuideController.getInstance()
    if not _scriptGuideCtl then 
        _scriptGuideCtl = LuaScriptGuideController.new()
        _scriptGuideCtl.decoratorMain = require("game.VisualStorySystem.Decorator.ModelDecoratorMain").new()
        _scriptGuideCtl.decoratorMain:init()

        _scriptGuideCtl.dynamicData = require("game.VisualStorySystem.ScriptGuideDynamicData").new()
        _scriptGuideCtl.dynamicData:init()

        registerScriptObserver(_scriptGuideCtl, _scriptGuideCtl._onSoftGuideMisclick, "guideSoftAbortScript")
    end
    return _scriptGuideCtl
end

--[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function LuaScriptGuideController:ctor()
    self.sys = Drequire("game.VisualStorySystem.VisualStorySystem").new()
end

--[[********************************************************************************************
 * addUI -- 添加ui绑定                                                                          *
 *                                                                                             *
 *=============================================================================================]]
function LuaScriptGuideController:addUI(name, node)
	ScriptGuideController:call("share"):call("addUI", name, node)
end

--[[********************************************************************************************
 * addUIButton -- 添加ui 按钮绑定                                                                *
 *                                                                                             *
 *=============================================================================================]]
-- function LuaScriptGuideController:addUIButton(name, node)
-- 	ScriptGuideController:call("share"):call("addUIButton", name, node)
-- end

--[[********************************************************************************************
 * rmUI -- 删除ui 绑定                                                                          *
 *                                                                                             *
 *=============================================================================================]]
function LuaScriptGuideController:rmUI(name)
    ScriptGuideController:call("share"):call("rmUI", name)
end

--[[********************************************************************************************
 * rmUIButton -- 删除ui 按钮绑定                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function LuaScriptGuideController:rmUIButton(name)
    ScriptGuideController:call("share"):call("rmUIButton", name)
end

--[[********************************************************************************************
 * push -- 发布模块事件                                                                          *
 *         如果在当前系统中查到事件对应的 脚本id，则开始执行                                           *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       eventName: 事件名称，该名称由各个系统模块自定义，确保命名不冲突即可                            *
 *                  事件如存在执行脚本，则在 luaxml_script_index 表中可查到关联 id                   *
 *                                                                                             *
 *=============================================================================================]]
function LuaScriptGuideController:push(eventName)
    local config = self:findScriptId(eventName)
    if config ~= nil then 
        self._pendingUiTouchGuideKey = eventName
        self:runScript(config.group, config.scriptId)
    end
end

function LuaScriptGuideController.isSoftGuideFeatureOpen()
    if CCCommonUtilsForLua and CCCommonUtilsForLua.isFunOpenByKey then
        return CCCommonUtilsForLua:isFunOpenByKey(SCRIPT_GUIDE_SOFT_FUN_KEY)
    end
    return false
end

function LuaScriptGuideController:isSoftGuideEnabled()
    return self._softGuideEnabled == true
end

function LuaScriptGuideController:_syncSoftGuideToCpp()
    pcall(function()
        ScriptGuideController:call("share"):call("setSoftGuide", self._softGuideEnabled == true)
    end)
    -- print("[SOFT_GUIDE_DBG] _syncSoftGuideToCpp: _softGuideEnabled="..tostring(self._softGuideEnabled))
end

function LuaScriptGuideController:_clearSoftGuideFlag()
    self._softGuideEnabled = false
    -- 注意：这里只清 Lua 侧标志，不同步写 C++ 的 m_softGuide
    -- C++ 侧的 m_softGuide 由 runScript 启动时初始化清零，或由 setSoftGuideC 在运行时写入
    -- 避免 _onGuideActionEnd 在当前链路结束（尚未开始下一步）时误清 C++ 软引导状态
end

function LuaScriptGuideController:_onSoftGuideMisclick()
    local mgr = self.sys and self.sys.actionMgr
    if mgr then
        mgr:_cancelAllStepWatchdogs()
        mgr._guideActionDepth = 0
        mgr._actionCompleteDepth = 0
    end
    self:onScriptGuideSessionAborted("soft_misclick")
end

--[[********************************************************************************************
 * isGuideInProgress -- 判断脚本引导是否仍在进行（含当前动作与已调度未完成的步骤）                         *
 *                                                                                             *
 *=============================================================================================]]
function LuaScriptGuideController:isGuideInProgress()
    return self.sys.actionMgr:isGuideInProgress()
end

--[[ 当前主界面触摸策略用的引导 key：push 时为 eventName；仅 runScript 时为 "group:scriptId"。整段引导动作结束后清空。 ]]
function LuaScriptGuideController:getUiTouchGuideKey()
    return self._uiTouchGuideKey
end

--[[ 下一次 runScript 使用的策略 key（不经过 push 时可在调用 runScript 前设一次）]]
function LuaScriptGuideController:setNextRunTouchPolicyKey(key)
    self._pendingUiTouchGuideKey = key
end

function LuaScriptGuideController:notifyAllScriptGuideActionsEnded()
    self:_clearSoftGuideFlag()
    self._uiTouchGuideKey = nil
    self._pendingUiTouchGuideKey = nil
end

--[[ 单步超时等异常：结束会话并尽量收起 C++ 引导层（与 notify 二选一或先后调用均可）]]
function LuaScriptGuideController:onScriptGuideSessionAborted(reason)
    self:notifyAllScriptGuideActionsEnded()
    -- session 真正结束，显式清除 C++ 软引导状态
    pcall(function()
        ScriptGuideController:call("share"):call("setSoftGuide", false)
    end)
    if self.sys and self.sys.rmTestTag then
        pcall(function() self.sys:rmTestTag() end)
    end
    pcall(function()
        ScriptGuideController:call("share"):call("clearGuideLayer")
    end)
    if reason ~= "soft_misclick" then
        pcall(function()
            CCSafeNotificationCenter:postNotification("plotPlayOverScript")
        end)
    end
end

--[[********************************************************************************************
 * findScriptId -- 根据事件名查询 对应的 scriptId                                                 *
 *                 luaxml_script_index 为事件和scriptId关联表                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       eventName: 事件名称，该名称由各个系统模块自定义，确保命名不冲突即可                            *
 *                                                                                             *
 *=============================================================================================]]
function LuaScriptGuideController:findScriptId(eventName)
    if self.config == nil then 
        self.config = luaXmlController:getGroupByKey("luaxml_script_index")
    end

    local data = self.config[eventName]
    if data == nil then 
        for _, v in pairs(self.config) do
            if v.event == eventName then 
                return v
            end
        end
    end
    
    return data
end

--[[********************************************************************************************
 * runScript -- 运行脚本系统                                                                     *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       group    : 脚本组名称                                                                   *
 *       scriptId : 脚本id                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function LuaScriptGuideController:runScript(group, scriptId)
    local key = self._pendingUiTouchGuideKey
    self._pendingUiTouchGuideKey = nil
    if not self:isGuideInProgress() then
        -- 软引导状态由配置表 setSoftGuideC 在运行时写入，这里仅做初始化清除
        self._softGuideEnabled = false
        self:_syncSoftGuideToCpp()
        -- print("[SOFT_GUIDE_DBG] runScript: 初始化清除 _softGuideEnabled, group="..tostring(group).." scriptId="..tostring(scriptId))
        if key ~= nil and key ~= "" then
            self._uiTouchGuideKey = key
        else
            self._uiTouchGuideKey = tostring(group) .. ":" .. tostring(scriptId)
        end
    end
    self.sys:trigger(group, scriptId)
end

--[[********************************************************************************************
 * setDataWithServer -- 将服务器保存的数据存入系统数据池中                                           *
 *                      scriptInfo 在登录时，此key下发数据                                        *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       data : 数据                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function LuaScriptGuideController:setDataWithServer(data)
    for k, v in pairs(data) do
        self.sys.dataPoolMgr:setServerData(k, tonumber(v))
    end
end

function LuaScriptGuideController:setServerDataWithCode(key, value)
    self.sys:setServerDataWithCode(key, value)
end

return LuaScriptGuideController