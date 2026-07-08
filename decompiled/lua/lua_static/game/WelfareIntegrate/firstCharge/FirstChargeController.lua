--[[ 
    首充礼包控制类
    2019.7.19   Awen
 ]]

local FirstChargeController = class("FirstChargeController")
local _FirstChargeController = _FirstChargeController or nil

local GiftShowType = "246" --"65"

function FirstChargeController:getInstance()
    if not _FirstChargeController then 
        _FirstChargeController = FirstChargeController.new() 
    end
    return _FirstChargeController
end

-- 读取配置
function FirstChargeController:initConfig(dict)
    if dict == nil then
        return
    end

    if dict:objectForKey("isNew") then
        self.v_showIcon = dict:valueForKey("isNew"):intValue()
    else
        self.v_showIcon = 0
    end
end

function FirstChargeController:checkFunOpen()
    if self.v_showIcon >0 and CCCommonUtilsForLua:isFunOpenByKey("first_recharge_activity") then
        return true
    else
        return false
    end
end

-- 首充礼包是否开启
function FirstChargeController:isOpen()
    if PlayerInfoController:getSelfServerId() ~= PlayerInfoController:getCurrentServerId() then
        return false
    end
    if CCCommonUtilsForLua:isFunOpenByKey("first_recharge_activity") and LiBaoController.getInstance():checkHasGoldItemByShowType(GiftShowType) then 
        local _giftList = self:getGiftList()
        return _giftList and #_giftList > 0
    end
    return false
end

-- 是否显示icon
function FirstChargeController:isShowIcon()
    if self.v_showIcon > 0 and LiBaoController.getInstance():checkHasGoldItemByShowType(GiftShowType) then
        local _giftList = self:getGiftList()
        if _giftList and #_giftList > 0 then
            return true
        end
    end
    return false
end

-- 获取礼包信息
function FirstChargeController:getGiftList()
    -- Dprint('FirstChargeController:getGiftList', self.v_payIdList, GiftShowType)
    local _gifts = LiBaoController.getInstance():getCurLiBaoMapInLua(GiftShowType)
    -- dump(_gifts, 'FirstChargeController:getGiftList')
    if _gifts and #_gifts > 0 then
        local _availableGifts = {}
        if self.v_payIdList then
            for i,v in ipairs(_gifts or {}) do
                if string.find(self.v_payIdList, v.id) == nil then
                    table.insert(_availableGifts, v)
                end
            end
        else
            _availableGifts = _gifts
        end

        table.sort(_availableGifts, function(a, b)
            return atoi(a.popup) < atoi(b.popup)
        end)

        return _availableGifts
    end
end

--
function FirstChargeController:addPayId(id)
    if self.v_payIdList then
        self.v_payIdList = ';'..id
    else
        self.v_payIdList = id
    end       
end

return FirstChargeController