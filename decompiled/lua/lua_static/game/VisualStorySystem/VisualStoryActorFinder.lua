--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          actor查找器                                         *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local VisualStoryActorFinder = class("VisualStoryActorFinder")

--[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinder:ctor()
    self.actors        = {}
    self.actorIdToType = {}
    self.actorId       = 0
end

--[[********************************************************************************************
 * find -- 根据actor类型 和 actor 名称，查找操作对象                                                *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      type_actor : actor类型                                                                  *
 *      actor      : actor名称                                                                  *
 *                                                                                             *
 * RETURN:                                                                                     *
 *       actor查找结果，如果未查询到，则返回nil                                                     *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinder:find(type_actor, actor)
    if self.actors[type_actor] == nil then return nil end
    for _, v in pairs(self.actors[type_actor]) do
        local obj = v.callback(actor)
        if obj ~= nil then return obj end
    end
    return nil
end

--[[********************************************************************************************
 * register -- 注册 actor 查找函数                                                               *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      type_actor : actor类型                                                                  *
 *      callback   : 回调函数 function(actor) return {findRel} end                              *
 *                                                                                             *
 * RETURN:                                                                                     *
 *       actor查找注册会返回唯一id，作为删除对应查找器时的凭证                                         *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinder:register(type_actor, callback)
    if self.actors[type_actor] == nil then 
        self.actors[type_actor] = {}
    end
    
    local actionObj    = {}
    self.actorId       = self.actorId + 1
    actionObj.id       = self.actorId
    actionObj.callback = callback

    table.insert( self.actors[type_actor], actionObj)
    self.actorIdToType[self.actorId] = type_actor
    return self.actorId
end

--[[********************************************************************************************
 * unregister -- 取消注册actor查找函数                                                            *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       actorId: 注册actor回调时所返回的唯一id                                                   *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinder:unregister(actorId)
    local t = self.actorIdToType[actorId]
    if t == nil or self.actors[t] == nil then 
        return
    end
    self.actorIdToType[actorId] = nil
    for i, v in ipairs(self.actors[t]) do
        if v.id == actorId then 
            table.remove(self.actors[t], index)
            return
        end
    end
end

--[[********************************************************************************************
 * destroy --  销毁所有 actor 查找器                                                             *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryActorFinder:destroy()
    self.actors        = {}
    self.actorIdToType = {}
    self.actorId       = 0
end

return VisualStoryActorFinder