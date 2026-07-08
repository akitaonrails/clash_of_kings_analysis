-- @Author: yanwei
-- @Date: 2022-01-05 11:22:54
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2022-01-06 14:40:23
-- 装备改造
local EquipRetrofitController = class('EquipRetrofitController')

local _instanceObj = nil
function EquipRetrofitController:getInstance()
    if not _instanceObj then
        _instanceObj = EquipRetrofitController.new()
        guiCommonGlobal.controllerAutoPurge(_instanceObj)
        _instanceObj:init()
    end
    return _instanceObj
end

function EquipRetrofitController:purge()
    _instanceObj = nil
end

function EquipRetrofitController:ctor()
    
end


function EquipRetrofitController:init()
    local EPRetrofitModel = require('game.equipment.retrofit.model.EquipRetrofitModel')
    local EPRetrofitConfigModel = require('game.equipment.retrofit.model.EquipRetrofitConfig')
    local EPRetrofitCmd = require('game.equipment.retrofit.model.EquipRetrofitCmd')

    self.m_retrofitModel = EPRetrofitModel:create()
    self.m_retrofitConfigModel = EPRetrofitConfigModel:create()
    self.m_retrofitCmd = EPRetrofitCmd:create()
    self.m_noticeCenter = NightCityController:getInstance():getNoticeCenter()

    self.m_delayShowPowerLevel = false
end

function EquipRetrofitController:getRetrofitModel()
    -- retrofit list
    return self.m_retrofitModel
end

function EquipRetrofitController:getConfigModel()
    -- retrofit config
    return self.m_retrofitConfigModel
end

function EquipRetrofitController:getCmdManager()
    -- retrofit cmd
    return self.m_retrofitCmd
end

function EquipRetrofitController:getNoticeCenter()
    -- notice center
    return self.m_noticeCenter
end

function EquipRetrofitController:checkRetrofitAttributeRed(m_eInfo, tabIdx)
    if not m_eInfo then
        return
    end
    local open = self:isOpenRetrofit() and m_eInfo:call("getRetrofit")
    if not open then
        return false
    end
    local totalCount = 0
    if CCCommonUtilsForLua:isFunOpenByKey("attribute_hint") then
        local Utils = Drequire('game.formationTrain.utils.Utils')
        local m_equipId = m_eInfo:call('getEquipId')
        local retrofitAttrStr = m_eInfo:call('getRetrofitAttrStr')
        local m_attributes = self.m_retrofitModel:getRetrofitAttributes(retrofitAttrStr, m_equipId)
        local redPtTbl = {}
        for i, attribute in ipairs(m_attributes) do
            local sel = attribute.effectId ~= '0'
            if (sel and attribute.nextValue) or (not sel) then
                local need_item = attribute.levelCfg.need_item
                need_item = string.split(need_item, ';')
                local needNum = tonumber(need_item[2])
                local userNum = Utils.getItemNum(need_item[1])
                redPtTbl[i] = userNum >= needNum and 1 or 0
                totalCount = totalCount + redPtTbl[i]
            end
        end
        if tabIdx ~= nil then
            return atoi(redPtTbl[tabIdx]) > 0 or false
        end
    end
    return totalCount > 0
end

function EquipRetrofitController:isOpenRetrofit()
    -- 装备特殊改造开关
    local open = isFunOpenByKey('equipment_retrofit')
    return open
end

-- 套装改造
function EquipRetrofitController:isOpenRetrofitSuits()
    local open = isFunOpenByKey('equipment_retrofit')
    if GlobalDataCtr.checkIsGreenServer() and open then
        open = isFunOpenByKey('equipment_retrofit_suit_green')
    end
    return open
end

return EquipRetrofitController