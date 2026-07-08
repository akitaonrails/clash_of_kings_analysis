--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *  脚本系统由4个部分组成                                                                         *
 *  配置管理模块: 负责脚本配置查找与加载以及配置数据的销毁                                              *
 *  查找器模块:   负责查找器的注入与管理，同时供脚本系统查找调用。包含内置查找器 Story类型查找器             *
 *  数据池管理器: 负责脚本系统内部 Global&Local 数据的管理                                           *
 *  行为管理器:   负责脚本系统Action执行系统，是脚本系统的核心部件                                      *
 *                                                                                             *
 *              +-------------+       +------+     +------------+     +------------+           *
 *  trigger --> | load Config | ----> | data | --> | find Actor | --> | run Action | --> end   *
 *              +-------------+       +------+     +------------+     +------------+           *
 *                     |                 ^                                                     *
 *           +-------------------+       |                                                     *
 *           | create local data | ------+                                                     *
 *           +-------------------+                                                             *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

function getStorySysData(key)
    local dataMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
    return dataMgr:getData(key)
end

local VisualStorySystem = class("VisualStorySystem")

--[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function VisualStorySystem:ctor()
    self.configMgr   = require( "game.VisualStorySystem.VisualStoryConfigMgr"   ):new()
    self.dataPoolMgr = require( "game.VisualStorySystem.VisualStoryDataPoolMgr" ):new()

    -- self.configMgr:setDataPoolGenDelegate(     function(g, c) self.dataPoolMgr:createDataWithConfig( g, c) end )
    -- self.configMgr:setDataPoolDestroyDelegate( function(g)    self.dataPoolMgr:destroyDataWithConfig(g )   end )

    self.actionMgr = require( "game.VisualStorySystem.VisualStoryActionMgr" ):new()
    self.actionMgr:setFlowNextDelegate(function(c, dnfNextC) self:next(c, dnfNextC) end )

    -- getStorySysData      = self.getData
    -- getStorySysLocalData = self.getDataWithGroup

    local finderBuiltin = require( "game.VisualStorySystem.VisualStoryActorFinderBuiltin" ):new()
    finderBuiltin:setSystem( self )
    self:registerActorFinder("Story", function(a) return finderBuiltin:findStory(a) end )
    self:registerActorFinder("Data",  function(a) return finderBuiltin:findData(a)  end )
    self.dataBuiltion = finderBuiltin
end

--[[********************************************************************************************
 * trigger -- 触发单id剧情                                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      group: 剧情配置组                                                                        *
 *      id   : 剧情ID                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function VisualStorySystem:trigger(group, id)
    local data = self.configMgr:getConfigById(group, id)
    if data ~= nil then 
        self.actionMgr:run(data)
    end
end

--[[********************************************************************************************
 * triggerMuids -- 触发多id剧情，id需要在同一组内                                                  *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      group  : 剧情配置组                                                                      *
 *      nextids: 剧情IDs                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function VisualStorySystem:triggerMuids(group, nextids)
    local muids = string.split(nextids, ";")
    for _, v in pairs(muids) do
        self:trigger( group, v )
    end

    --测试环境下，左上方显示正在播放的引导的id
    if utils.isTestServer() and CCCommonUtilsForLua:isFunOpenByKey("NewGuideScriptDebugOpen") then
        if self.idTag == nil or tolua.isnull(self.idTag) then 
            self.idTag = cc.Label:createWithSystemFont(nextids, "Helvetica", 20, cc.size(640,0))
            self.idTag:setAnchorPoint(cc.p(0, 0))
            self.idTag:setPosition(ccp(0, 0))

            self.colorbg = cc.LayerColor:create(cc.c4b(0x00, 0x00, 0x00, 0xFF), 640, 26)
            self.colorbg:setAnchorPoint(cc.p(0, 0))
            self.colorbg:setPosition(ccp(0, 0))

            local uiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX - 1)
            if uiLayer then
                uiLayer:addChild( self.colorbg )
                uiLayer:addChild( self.idTag )
            end
        end
        self.idTag:setString( nextids )
    end
end

function VisualStorySystem:rmTestTag()
    if utils.isTestServer() then
        if self.idTag ~= nil and tolua.isnull(self.idTag) == false then
            self.idTag:removeFromParent()
        end
        if self.colorbg ~= nil and tolua.isnull(self.colorbg) == false then
            self.colorbg:removeFromParent()
        end
    end
end

--[[********************************************************************************************
 * next -- 根据当前脚本配置，执行下一条配置脚本                                                      *
 *         该函数为所有next类型的总入口，会依次判断当前配置缩配置的下一条配置类型并执行                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config: 当前播放的剧情配置                                                               *
 *                                                                                             *
 *=============================================================================================]]
function VisualStorySystem:next(config, dnfNextC)
    if dnfNextC ~= nil then 
        local group = config.group
        self:triggerMuids(group, dnfNextC)
        return
    end
    if self:tryDefaultNext(  config ) then return end
    if self:tryCondtionNext( config ) then return end
    if self:trySwitchNext(   config ) then return end
end

--[[********************************************************************************************
 * tryDefaultNext -- 尝试播放下一条脚本                                                           *
 *                   此处仅判断当前脚本是否存在下一条可执行配置，如果存在则执行                          *
 *                   根据“next”字段查到到下一个配置                                                *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      config: 当前播放的剧情配置                                                                *
 *                                                                                             *
 * RETURN:                                                                                     *
 *        如存在下一条脚本且符合条件，则返回 true                                                    *
 *                                                                                             *
 *=============================================================================================]]
function VisualStorySystem:tryDefaultNext(config)
    if config.origin.next ~= nil and config.origin.next ~= "" then 
        local group = config.group
        if config.origin.nextscript ~= nil and config.origin.nextscript ~= "" then 
            group = config.origin.nextscript
        end
        self:triggerMuids(group, config.origin.next)
        return true
    end
    return false
end

--[[********************************************************************************************
 * tryCondtionNext -- 根据条件配置字段，尝试播放下一条脚本                                           *
 *                    “condtion” 和 “condtion_next” 配置字段成对出现，当条件成立时，执行配置id        *
 *                    “condtion_next” 配置 支持多id                                              *
 *                    由于配置表中 <，>，<=，>= 为非法字符，配置表中对其进行转换                        *
 *                    <   less                                                                 *
 *                    >   more                                                                 *
 *                    <=  lesseq                                                               *
 *                    >=  moreeq                                                               *
 *                    条件配置为一条可执行lua代码，必须带return，如返回值为true，则视为条件通过          *
 *     条件用法                                                                                 *
 *     -  基本用法，判断R1 变量 是否等于 1                                                         *
 *        return 1==getStorySysData('R1')                                                      *
 *     -  多条件 同时满足 逻辑并                                                                  *
 *        return 2<getStorySysData('R2') and 3>getStorySysData('R3')                           *
 *     -  多条件 逻辑或                                                                          *
 *        return 2<=getStorySysData('R2') or 3>=getStorySysData('R3')                          *
 *     -  不等于                                                                                *
 *        return 2~=getStorySysData('R2')                                                      *
 *     -  四则运算 支持 + - * / % 求余                                                            *
 *        return (getStorySysData('R2')+1) <= (getStorySysData('R1')-30)                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      config: 当前播放的剧情配置                                                                *
 *                                                                                             *
 * RETURN:                                                                                     *
 *        如存在下一条脚本且符合条件，则返回 true                                                    *
 *                                                                                             *
 *=============================================================================================]]
function VisualStorySystem:tryCondtionNext(config)
    if config.origin.condtion ~= nil and config.origin.condtion ~= "" then 
        local code = config.origin.condtion
        code       = string.gsub(code, " more ", ">")
        code       = string.gsub(code, " less ", "<")
        code       = string.gsub(code, " lesseq ", "<=")
        code       = string.gsub(code, " moreeq ", ">=")
        local f    = loadstring( code )
        rel, msg   = pcall(f)

        if rel then 
            local ids = string.split(config.origin.condtion_next, "|")
            if msg then 
                self:triggerMuids(config.group, ids[1])
            else
                self:triggerMuids(config.group, ids[2])
            end
        else
            --执行错误
            Dprint("VisualStorySystem config error:"..msg)
        end
        return true
    end
    return false
end

--[[********************************************************************************************
 * trySwitchNext -- 根据switch条件，来确定下一条脚本执行                                            *
 *                  配置 支持多id，配置switch 与 switch_next 必须成对出现                           *
 *                  switch:      R1|1;2;3;4;5|                                                 *
 *                  switch_next: 10001;10002;10003;10004;10005                                 *
 *                  如果swtich某一个value位值为default，则对应switch_next的值作为默认值下一步id处理    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      config: 当前播放的剧情配置                                                                *
 *                                                                                             *
 * RETURN:                                                                                     *
 *        如存在下一条脚本且符合条件，则返回 true                                                    *
 *                                                                                             *
 *=============================================================================================]]
function VisualStorySystem:trySwitchNext(config)
    if config.origin.switch ~= nil and config.origin.switch ~= "" then 
        local vv        = string.split(config.origin.switch,"|")
        local bvalue    = self:getData(vv[1])
        local values    = string.split(vv[2], ";")
        local vids      = string.split(config.origin.switch_next, ";")
        local defaultId = ""

        for i, v in ipairs(values) do
            if tostring(bvalue) == v then 
                self:triggerMuids(config.group, vids[i])
                return true
            end
            if v == "default" then 
                defaultId = vids[i]
            end
        end

        if defaultId ~= "" then 
            self:triggerMuids(config.group, defaultId)
        end
        return true
    end
    return false
end

--[[********************************************************************************************
 * registerActorFinder -- 注册actor查找函数                                                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       type_actor: actor类型                                                                  *
 *       callback  : 回调函数 function(actor) return {findRel} end                              *
 *                                                                                             *
 * RETURN:                                                                                     *
 *       actor查找注册会返回唯一id，作为删除对应查找器时的凭证                                         *
 *                                                                                             *
 *=============================================================================================]]
function VisualStorySystem:registerActorFinder(type_actor, callback)
    return self.actionMgr.actorFinder:register(type_actor, callback)
end

--[[********************************************************************************************
 * unregisterActorFinder -- 取消注册actor查找函数                                                 *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       actorId: 注册actor回调时所返回的唯一id                                                    *
 *                                                                                             *
 *=============================================================================================]]
function VisualStorySystem:unregisterActorFinder(actorId)
    self.actionMgr.actorFinder:unregister(actorId)
end

--[[********************************************************************************************
 * getData --  根据数据绑定唯一key，获取对应数据                                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       key: 数据绑定的唯一key                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function VisualStorySystem:getData(key)
    local dataMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
    return dataMgr:getData(key)
    -- return self.dataPoolMgr:getData(key)
end

function VisualStorySystem:setServerDataWithCode(key, value)
    self.dataBuiltion:setServerDataWithCode(key, value)
end

--[[********************************************************************************************
 * setData --  根据数据绑定唯一key，设置对应数据                                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       key:   数据绑定的唯一key                                                                *
 *       value: 数据值                                                                          *
 *                                                                                             *
 *=============================================================================================]]
-- function VisualStorySystem:setData(key, value)
--     self.dataPoolMgr:setGlobalData(key, value)
-- end

--[[********************************************************************************************
 * getDataWithGroup --  根据数据绑定唯一key，和所在group，获取对应数据                               *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       group: 数据所在组                                                                       *
 *       key:   数据绑定的唯一key                                                                *
 *                                                                                             *
 *=============================================================================================]]
-- function VisualStorySystem:getDataWithGroup(group, key)
--     return self.dataPoolMgr:getLocalData(group, key)
-- end

--[[********************************************************************************************
 * setDataWithGroup --  根据数据绑定唯一key，和所在group，设置对应数据                               *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       group: 数据所在组                                                                       *
 *       key:   数据绑定的唯一key                                                                *
 *       value: 数据值                                                                          *
 *                                                                                             *
 *=============================================================================================]]
-- function VisualStorySystem:setDataWithGroup(group, key, value)
--     self.dataPoolMgr:setLocalData(group, key, value)
-- end

--[[********************************************************************************************
 * clean --  清理当前系统中所有数据                                                                *
 *                                                                                             *
 *=============================================================================================]]
function VisualStorySystem:clean()
    self.dataPoolMgr:destroy()
    self.configMgr:destroy()
    self.actionMgr.actorFinder:destroy()
end

return VisualStorySystem