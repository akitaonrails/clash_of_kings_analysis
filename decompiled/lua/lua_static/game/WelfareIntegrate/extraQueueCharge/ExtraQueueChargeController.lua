-- 额外队列充值
local ExtraQueueChargeController = class("ExtraQueueChargeController")

local _instance = nil
function ExtraQueueChargeController.getInstance()
	if _instance == nil then
		_instance = ExtraQueueChargeController.new()
	end
	return _instance
end

local GiftShowType = "537"
function ExtraQueueChargeController:ctor()
    self.v_payIdList = nil
end

function ExtraQueueChargeController:getViewKey()
    return "extraQueueCharge"
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function ExtraQueueChargeController:checkOpen()
    local open = self:isOpen()
    open = open and (not CCCommonUtilsForLua:isFunOpenByKey("KPICenter"))
    return open
end

function ExtraQueueChargeController:checkOpenForKPICenter()
    local open = self:isOpen()
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function ExtraQueueChargeController:getTipsCount()
    return 0
end

-- 必须实现的函数，创建对应页面
function ExtraQueueChargeController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.extraQueueCharge.ExtraQueueChargeView"):create(viewSize)
    return view
end

-- 必须实现的函数
function ExtraQueueChargeController:getObjName()
    return getLang("52803088") --52803088=行军队列礼包
end

-- 必须实现的函数
function ExtraQueueChargeController:getObjIcon()
    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    local pic = "icon_ewaiduilie_libao.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isDef then
        spr:setScale(0.9)
        spr:setPosition(-5,0)
    end
    return spr
end

-- 是否开启
function ExtraQueueChargeController:isOpen()
    if PlayerInfoController:getSelfServerId() ~= PlayerInfoController:getCurrentServerId() then
        return false
    end
    local state = CCCommonUtilsForLua:isFunOpenByKey("extra_queue_recharge")
    state = state and LiBaoController.getInstance():checkHasGoldItemByShowType(GiftShowType)
    if state then 
        local _giftList = self:getGiftList()
        -- dump(_giftList, 'ExtraQueueChargeController isOpen:_giftList')
        return _giftList and #_giftList > 0
    end
    return false
end

-- 获取礼包信息
function ExtraQueueChargeController:getGiftList()
    local _gifts = LiBaoController.getInstance():getCurLiBaoMapInLua(GiftShowType)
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

function ExtraQueueChargeController:addPayId(id)
    if self.v_payIdList then
        self.v_payIdList = ';'..id
    else
        self.v_payIdList = id
    end    
end

return ExtraQueueChargeController

