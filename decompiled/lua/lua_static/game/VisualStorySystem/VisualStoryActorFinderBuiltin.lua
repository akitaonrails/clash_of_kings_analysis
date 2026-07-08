--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        内置actor查找器                                        *
 *                                    类型包含 Story 和 Data                                     *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local VisualStoryActorFinderBuiltin = class("VisualStoryActorFinderBuiltin")

--[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinderBuiltin:ctor()
    -- self.visualStorySystem = system
end

function VisualStoryActorFinderBuiltin:setSystem(system)
    self.visualStorySystem = system
end

--[[********************************************************************************************
 * find -- 查找 story 装饰器                                                                     *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      actor: 查找参数                                                                         *
 *                                                                                             *
 * RETURN:                                                                                     *
 *        返回对应的 story 装饰器                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinderBuiltin:findStory(value)
    return self
end

--[[********************************************************************************************
 * startC -- 脚本起始标记                                                                        *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinderBuiltin:startC(config, callback)
    if callback ~= nil then 
        callback(config)
    end
end

function VisualStoryActorFinderBuiltin:start(config, callback)
    self:startC(config, callback)
end

--[[********************************************************************************************
 * endC -- 脚本结束标记                                                                          *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinderBuiltin:endC(config, callback)
    --结束：不进入 next 链路（与原逻辑一致），须配对释放动作计数供 isGuideInProgress 使用
    LuaScriptGuideController:getInstance().sys:rmTestTag()
    LuaScriptGuideController:getInstance().sys.actionMgr:_onGuideActionEnd()
end

--[[********************************************************************************************
 * find -- 查找 data 装饰器                                                                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      actor: 查找参数                                                                         *
 *                                                                                             *
 * RETURN:                                                                                     *
 *        返回对应的 data 装饰器                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinderBuiltin:findData(value)
    return self
end

-- function VisualStoryActorFinderBuiltin:setNumC(config, callback)
--     local rel = nil
--     if config.origin.param ~= nil and config.origin.param ~= "" then 
--         local code = config.origin.param
--         code = string.gsub(code, " more ", ">")
--         code = string.gsub(code, " less ", "<")
--         code = string.gsub(code, " lesseq ", "<=")
--         code = string.gsub(code, " moreeq ", ">=")
--         local f = loadstring(code)
--         rel, msg = pcall(f)
--         if rel then 
--             rel = msg
--         else
--             --执行错误
--             Dprint("VisualStoryActorFinderBuiltin setNumC error:"..msg)
--             if callback ~= nil then 
--                 callback(config)
--             end
--             return
--         end
--         --赋值
--         self.visualStorySystem:setData(config.origin.actor, rel)
--     end
--     if callback ~= nil then 
--         callback(config)
--     end
-- end

-- function VisualStoryActorFinderBuiltin:saveNumC(config, callback)
--     if callback ~= nil then 
--         callback(config)
--     end
-- end

--[[********************************************************************************************
 * setSoftGuideC -- 由配置表控制软/硬引导模式                                                        *
 *                  param=1 且功能开关 script_guide_soft 开启时为软引导，否则为硬引导              *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinderBuiltin:setSoftGuideC(config, callback)
    local wantSoft = tostring(config.origin.param) == "1"
    local featureOpen = LuaScriptGuideController.isSoftGuideFeatureOpen()
    local ctl = LuaScriptGuideController:getInstance()
    -- 配置表请求软引导时，仍需功能开关 script_guide_soft 开启才生效；开关未开则强制硬引导
    ctl._softGuideEnabled = wantSoft and featureOpen
    ctl:_syncSoftGuideToCpp()
    -- print("[SOFT_GUIDE_DBG] setSoftGuideC: wantSoft="..tostring(wantSoft).." featureOpen="..tostring(featureOpen).." _softGuideEnabled="..tostring(ctl._softGuideEnabled))
    if callback ~= nil then
        callback(config)
    end
end

--[[********************************************************************************************
 * setLocalDataC -- 设置本地数据                                                                 *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinderBuiltin:setLocalDataC(config, callback)
    local value = self:runParam(config)
    if value ~= nil then 
        self.visualStorySystem.dataPoolMgr:setLocalData(config.origin.actor, value)
    end
    callback(config)
end

--[[********************************************************************************************
 * setServerDataC -- 设置网络数据                                                                *
 *                   先将数据存到本地内存中                                                        *
 *                   通过 guideScript.add 协议，将数据提交到服务器，type为0，表示登录时下发            *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinderBuiltin:setServerDataC(config, callback)
    local value = self:runParam(config)
    if value ~= nil then 
        local  function callfun()
            callback(config)
        end
        self:setServerDataWithCode(config.origin.actor, value, callfun)
    else
        callback(config)
    end
end

--[[********************************************************************************************
 * setServerDataAsyncC -- 写本地 dataPool 后立即继续引导；guideScript.add 异步落库不阻塞脚本       *
 *                       适用于拉起小游戏前仅需本地可读、无需等待回包的参数（如关卡 id）              *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调（同步调用，不等待服务器）                                            *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinderBuiltin:setServerDataAsyncC(config, callback)
    local value = self:runParam(config)
    if value ~= nil then
        self.visualStorySystem.dataPoolMgr:setServerData(config.origin.actor, value)
        utils.requestServer("guideScript.add", {
            {"id", CCString:create(config.origin.actor)},
            {"type", CCInteger:create(0)},
            {"value", CCString:create(value)},
        }, nil, function(tbl) end)
    end
    if callback ~= nil then
        callback(config)
    end
end

function VisualStoryActorFinderBuiltin:setServerDataWithCode(key, value, callback)
    self.visualStorySystem.dataPoolMgr:setServerData(key, value)
    utils.requestServer( 'guideScript.add', {
    {"id",CCString:create(key)},
    {"type",CCInteger:create(0)},
    {"value",CCString:create(value)}}, nil, function ( tbl )
      --服务器存储完成
      if callback ~= nil then 
        callback()
      end
    end)
end

--[[********************************************************************************************
 * runParam -- 执行配置中param字段的lua脚本                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinderBuiltin:runParam(config)
    local rel = nil
    if config.origin.param ~= nil and config.origin.param ~= "" then 
        local code = config.origin.param
        code = string.gsub(code, " more ", ">")
        code = string.gsub(code, " less ", "<")
        code = string.gsub(code, " lesseq ", "<=")
        code = string.gsub(code, " moreeq ", ">=")
        local f = loadstring(code)
        rel, msg = pcall(f)
        if rel then 
            rel = msg
        else
            --执行错误
            Dprint("VisualStoryActorFinderBuiltin error:"..msg)
            return nil
        end
    end
    return rel
end

return VisualStoryActorFinderBuiltin