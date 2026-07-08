--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        数据池模块管理器                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local VisualStoryDataPoolMgr = class("VisualStoryDataPoolMgr")

--[[********************************************************************************************
 * ctor -- 构造                                                                                 *
 *         localDataPool   本地数据，脚本系统自动创建的数据                                          *
 *         serverDataPool  存储到服务器的数据                                                     *
 *         dynamicDataHood 由系统其他模块可读取的谁，由外部数据钩子读取写入                            *
 *                                                                                             *
 *=============================================================================================]]
 function VisualStoryDataPoolMgr:ctor()
    self.localDataPool   = {}
    self.serverDataPool  = {}
    self.dynamicDataHood = {}
    if utils.isTestServer() then
        self.dyDesPool = {}
    end
end

--[[********************************************************************************************
 * createDataWithConfig -- 根据配置表中的数据配置项初始化数据                                        *
 *                         配置表中的数据项将作为 本地 数据使用                                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       group:   数据所在组                                                                     *
 *       configs: 当前配置项                                                                     *
 *                                                                                             *
 *=============================================================================================]]
-- function VisualStoryDataPoolMgr:createDataWithConfig(group, configs)
--     for _, v in pairs(configs) do
--         if v.isdata == "1" then 
--             local value = nil
--             if v.data_type == "string" then 
--                 value = v.default_value
--             end
--             if v.data_type == "bool" then 
--                 value = v.default_value == "1"
--             end
--             if v.data_type == "number" then 
--                 value = tonumber(v.default_value)
--             end
--             if v.lifecycle == "local" then 
--                 self:setLocalData( group, v.data_key, value)
--             end
--             if v.lifecycle == "global" then 
--                 self:setGlobalData(v.data_key, value)
--             end
--         end
--     end
-- end

--[[********************************************************************************************
 * destroyDataWithConfig -- 销毁所属组的 本地 数据                                                *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       group:   数据所在组                                                                     *
 *                                                                                             *
 *=============================================================================================]]
-- function VisualStoryDataPoolMgr:destroyDataWithConfig(group)
--     self.localDataPool[gropup] = nil
-- end

--[[********************************************************************************************
 * setData -- 设置全局数据                                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       key:   数据绑定的唯一key                                                                *
 *       value: 数据值                                                                          *
 *                                                                                             *
 *=============================================================================================]]
-- function VisualStoryDataPoolMgr:setData(key, value)
--     if self.serverDataPool[key] == nil then return nil end
--     return self.serverDataPool[key]
-- end

--[[********************************************************************************************
 * getData --  根据数据绑定唯一key，获取对应数据                                                    *
 *             先从动态数据库中查找，如果未找到，则从全局数据中查找                                     *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       key: 数据绑定的唯一key                                                                   *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryDataPoolMgr:getData(key)
    local rel = self:getDynamicData(key)
    if rel ~= nil then 
        return rel
    end
    rel = self:getServerData(key)
    if rel ~= nil then 
        return rel
    end
    rel = self:getLocalData(key)
    if rel ~= nil then 
        return rel
    end
    return nil
end

--[[********************************************************************************************
 * getDynamicData --  根据数据绑定唯一key，获取对应 动态 数据                                        *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       key:   数据绑定的唯一key                                                                *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryDataPoolMgr:getDynamicData(key)
    if self.dynamicDataHood[key] ~= nil then 
        return self.dynamicDataHood[key]()
    end
    return nil
end

--[[********************************************************************************************
 * getServerData --  根据数据绑定唯一key，获取对应 全局 数据                                         *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       key:   数据绑定的唯一key                                                                *
 *                                                                                             *
 *=============================================================================================]]
 function VisualStoryDataPoolMgr:getServerData(key)
    if self.serverDataPool[key] == nil then return nil end
    return self.serverDataPool[key]
end

--[[********************************************************************************************
 * getLocalData --  根据数据绑定唯一key，获取对应 本地 数据                                          *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       group: 数据所在组                                                                       *
 *       key:   数据绑定的唯一key                                                                *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryDataPoolMgr:getLocalData(group, key)
    if self.localDataPool[key] == nil then return nil end
    return self.localDataPool[key]
end

--[[********************************************************************************************
 * setServerData --  根据数据绑定唯一key，设置 对应 全局 数据                                        *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       key:   数据绑定的唯一key                                                                *
 *       value: 数据值                                                                          *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryDataPoolMgr:setServerData(key, value)
    self.serverDataPool[key] = value
end

--[[********************************************************************************************
 * setLocalData --  根据数据绑定唯一key，设置 对应 本地 数据                                         *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       group: 数据所在组                                                                       *
 *       key:   数据绑定的唯一key                                                                *
 *       value: 数据值                                                                          *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryDataPoolMgr:setLocalData(key, value)
    self.localDataPool[key] = value
end

--[[********************************************************************************************
 * registerDynamicDataHool --  注册动态数据回调钩子，当脚本系统请求对应数据时，则调用次钩子来获得数据      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       key:      数据绑定的唯一key                                                              *
 *       des:      测试版本gm使用的描述                                                           *
 *       callback: 数据获取回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryDataPoolMgr:registerDynamicDataHool(key, des, callback)
    self.dynamicDataHood[key] = callback
    if utils.isTestServer() then
        self.dyDesPool[key] = des
    end
end

--[[********************************************************************************************
    return dataMgr:getData(key)
 * unregisterDynamicDataHool --  取消注册动态数据回调钩子             
                              *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       key:      数据绑定的唯一key                                                              *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryDataPoolMgr:unregisterDynamicDataHool(key)
    self.dynamicDataHood[key] = nil
end

--[[********************************************************************************************
 * destroy --  清理当前系统中所有数据                                                              *
 *                                                                                             *
 *=============================================================================================]]
function VisualStoryDataPoolMgr:destroy()
    self.localDataPool   = {}
    self.serverDataPool  = {}
    self.dynamicDataHood = {}
end

return VisualStoryDataPoolMgr