--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                         房间升级模块                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local RoomUpgrade = class("RoomUpgrade")

--[[********************************************************************************************
 * initWithConfig -- 根据房间配置信息，初始化                                                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       roomConfig : 房间配置信息                                                               *
 *                                                                                             *
 *=============================================================================================]]
function RoomUpgrade:initWithConfig(roomConfig)
    self.roomConfig = roomConfig
    self.levelConfig = ArkhamFactoryController:findRoomLevelConfigByGroupId(self.roomConfig.upgrade_group)

    -- --dump(self.levelConfig)
end

--[[********************************************************************************************
 * isMaxLevel -- 判断传入的等级是否是最高等级                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       level : 要判断的等级                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function RoomUpgrade:isMaxLevel(level)
    if self.maxLevel == nil then 
        self.maxLevel = 0
        for _, v in pairs(self.levelConfig) do
            if tonumber(v.level) > self.maxLevel then 
                self.maxLevel = tonumber(v.level)
            end
        end
    end
    return tonumber(level) >= tonumber(self.maxLevel)
end

--[[********************************************************************************************
 * getFacilityLevelLimit -- 获取当前房价等级下，设施的最高等级限制                                   *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       roomLevel : 要判断的房间等级                                                             *
 *                                                                                             *
 *=============================================================================================]]
function RoomUpgrade:getFacilityLevelLimit(roomLevel)
    for _, v in pairs(self.levelConfig) do
        if tonumber(v.level) == tonumber(roomLevel) then 
            return tonumber(v.facility_max_level)
        end
    end
    return 1
end
--[[********************************************************************************************
 * Upgrade -- 执行房间升级操作                                                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       level : 要判断的等级                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function RoomUpgrade:Upgrade(callBackSuccess, callBackFail)
    if self.roomConfig == nil then return end 
    --不需要回调，房间升级之后会更新 roomData数据，控制器发出 OnRoomUpgrade 事件，面板自己监听
    ArkhamFactoryController:reqRoomLevelUp(self.roomConfig.id, callBackSuccess, callBackFail)
end

--[[********************************************************************************************
 * getLevelConfig -- 获取当前房间对应等级的配置信息                                                 *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       level : 要查询的等级                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function RoomUpgrade:getLevelConfig(level)
    for _, v in pairs(self.levelConfig) do
        if tonumber(v.level) == tonumber(level) then 
            return v
        end
    end
    return nil
end

return RoomUpgrade