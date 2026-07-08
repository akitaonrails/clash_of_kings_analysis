--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           配置管理器                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local VisualStoryConfigMgr = class("VisualStoryConfigMgr")

--[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryConfigMgr:ctor()
    self.config = {}
end

--[[********************************************************************************************
 * setModel -- 设置model                                                                        *
 *             model由外部System创建，并注入到当前管理器中                                           *
 *                                                                                             *
 *=============================================================================================]]
-- function VisualStoryConfigMgr:setModel(model)
--     self.model = model
-- end

--[[********************************************************************************************
 * setDataPoolGenDelegate -- 设置数据池 创建 代理                                                 *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      callback  : 回调函数，函数结构 func(groupName, configData)                                *
 *                  groupName  : 组名称                                                         *
 *                  configData : 当前配置数据                                                    *
 *                                                                                             *
 *=============================================================================================]]
-- function VisualStoryConfigMgr:setDataPoolGenDelegate(callback)
--     self.dataPoolGenDelegate = callback
-- end

--[[********************************************************************************************
 * setDataPoolDestroyDelegate -- 设置数据池 销毁 代理                                             *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      callback  : 回调函数，函数结构 func( groupName )                                          *
 *                  groupName : 组名称                                                          *
 *                                                                                             *
 *=============================================================================================]]
-- function VisualStoryConfigMgr:setDataPoolDestroyDelegate(callback)
--     self.dataPoolDestroyDelegate = callback
-- end

--[[********************************************************************************************
 * getConfigById -- 根据组名 和 id 获取配置数据                                                    *
 *                  数据被拼接为以下结构 所有该结构变量命名均为 ogdata                                *
 *                  {                                                                          *
 *                     origin:原始数据                                                          *
 *                     group: 组名称                                                            *
 *                  }                                                                          *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      group  : 剧情配置组                                                                      *
 *      id     : 剧情ID                                                                         *
 *                                                                                             *
 * RETURN:                                                                                     *
 *       ogdata 查询到的数据，如果数据未查询到，返回nil                                              *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryConfigMgr:getConfigById(group, id)
    local config = self:getConfigDataByGroup(group)
    if config == nil then 
        Dprint("VisualStoryConfigMgr not found: "..group)
        return nil 
    end
    local ogdata  = {}
    ogdata.origin = config[id]
    ogdata.group  = group
    return ogdata
end

--[[********************************************************************************************
 * getConfigDataByGroup -- 根据组获取配置数据                                                     *
 *                         如当前组第一次读取，或已被卸载，则会重新创建 本地 数据                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      group  : 剧情配置组名称                                                                  *
 *                                                                                             *
 * RETURN:                                                                                     *
 *       查询到的配置数据，如果未查询到，返回nil                                                     *
 *                                                                                             *
 *=============================================================================================]]
 function VisualStoryConfigMgr:getConfigDataByGroup(group)
    if self.config[group] == nil then 
        local config = luaXmlController:getGroupByKey("luaxml_"..group)
        if config == nil then 
            return nil 
        end
        self.config[group] = config
        -- if self.dataPoolGenDelegate ~= nil then 
        --     self.dataPoolGenDelegate(group, config)
        -- end
    end
    return self.config[group]
end

--[[********************************************************************************************
 * isEnd -- 判断当前数据是否已经结束 （没有下一条配置）                                               *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      ogdata  : 当前配置数据                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryConfigMgr:isEnd(ogdata)
    local config = ogdata.origin
    return config ~= nil and config.next == nil and config.condition_next and config.switch_next 
end

--[[********************************************************************************************
 * canDestroy -- 判断当前配置本地数据是否可以销毁                                                   *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      ogdata  : 当前配置数据                                                                   *
 *                                                                                             *
 * RETURN:                                                                                     *
 *        返回判断结果，true为可销毁                                                               *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryConfigMgr:canDestroy(ogdata)
    local config = ogdata.origin
    return self:idEnd(config) and (config.dontautodestroy == "0" or config.dontautodestroy == nil)
end

--[[********************************************************************************************
 * destroyConfigGroup -- 销毁配置数据                                                            *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      ogdata  : 根据数据中的group属性值，销毁对应组的数据                                          *
 *                                                                                             *
 * RETURN:                                                                                     *
 *        如果数据被销毁，返回true，未被销毁（不符合销毁条件）返回false                                 *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryConfigMgr:destroyConfigGroup(ogdata)
    if self:canDestroy( ogdata ) then 
        self:destroyGroup(ogdata)
        return true
    end
    return false
end

--[[********************************************************************************************
 * destroyGroup -- 销毁配置数据                                                                  *
 *                 此操作会删除对应的 本地 数据                                                     *
 *                                                                                             *
 * PARMA:                                                                                      *
 *      ogdata  : 根据数据中的group属性值，销毁对应组的数据                                          *
 *                                                                                             *
 *=============================================================================================]]
 function VisualStoryConfigMgr:destroyGroup(ogdata)
    local config = ogdata.origin
    if config.group == nil then 
        Dprint("VisualStoryConfigMgr config data's gropup not found: "..config.id)
        return
    end
    self.config[config.group] = nil
    -- if self.dataPoolDestroyDelegate ~= nil then 
    --     self.dataPoolDestroyDelegate(config.group)
    -- end
end

--[[********************************************************************************************
 * destroy -- 销毁所有配置文件                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryConfigMgr:destroy()
    self.config = {}
end

return VisualStoryConfigMgr