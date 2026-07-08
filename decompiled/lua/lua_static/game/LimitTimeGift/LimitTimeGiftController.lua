-- 限时礼包 - 控制器
local LimitTimeGiftController = class("LimitTimeGiftController")

local _instance = nil
function LimitTimeGiftController.getInstance()
    if _instance == nil then
        _instance = LimitTimeGiftController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LimitTimeGiftController:ctor()
    self.m_giftList = {}
end

function LimitTimeGiftController:purge()
    _instance = nil
end

----主UI ICON----
function LimitTimeGiftController:check()
    if isCrossServerNow() then
        return false
    end
    local list = LiBaoController.getInstance():getTabShowTypeBySort()
    local dataList = list[67]
    if dataList and #dataList > 0 then
        self.m_giftList = dataList
        return true
    end
    return false
end

function LimitTimeGiftController:checkIcon()
    self:tryCreateIcon()
end

function LimitTimeGiftController:getIconConfig()
    return { iconName = "game.LimitTimeGift.LimitTimeGiftIcon", iconType = 6, order = 4 }
end

function LimitTimeGiftController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function LimitTimeGiftController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function LimitTimeGiftController:showPopView()
    if not self:check() then
        return
    end
    local view = Drequire("game.LimitTimeGift.LimitTimeGiftView"):create()
    if view then
        PopupViewController:addPopupView(view)
    end
end

function LimitTimeGiftController:getGiftList()
    -- 过滤已结束的礼包
    local nowTime = getTimeStamp()
    local list = {}
    for _, info in ipairs(self.m_giftList or {}) do
        local endTime = tonumber(info and info["end"]) or 0
        if endTime > nowTime then
            list[#list + 1] = info
        end
    end
    return list
end

-- 获取剩余时间最短(还未结束)的礼包
function LimitTimeGiftController:getNearestEndGift()
    if not self.m_giftList or #self.m_giftList <= 0 then
        return nil
    end
    local nowTime = getTimeStamp()
    local target = nil
    local targetEnd = nil
    for _, info in ipairs(self.m_giftList) do
        local endTime = tonumber(info and info["end"]) or 0
        if endTime > nowTime then
            if not targetEnd or endTime < targetEnd then
                target = info
                targetEnd = endTime
            end
        end
    end
    return target, targetEnd
end

return LimitTimeGiftController
