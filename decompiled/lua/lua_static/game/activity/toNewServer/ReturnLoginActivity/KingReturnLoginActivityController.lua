
local KingReturnLoginActivityController = class("KingReturnLoginActivityController")

local _instan = nil

function KingReturnLoginActivityController.getInstance(ctl)
    if _instan == nil then
        _instan = KingReturnLoginActivityController.new(ctl)
    end
    return _instan
end

function KingReturnLoginActivityController:ctor (ctl)
    self.ctl = ctl
    self.tipsNum = 0

    -- 用于活动类型标注
    self.actityTypeSinglePay = 1
    self.actityTypeMallBuy = 2
end

function KingReturnLoginActivityController:getTipsCount ()
    return self.tipsNum
end

function KingReturnLoginActivityController:getObjIcon()
    local icon = "icon_king_return_payActivity.png"
    if CCCommonUtilsForLua:isFunOpenByKey("k_return_5th_gift") then
        icon = "icon_king_return_payActivity_5y.png"
    end
    local spr = getSafeSprite(icon, "Ativity_iconLogo_1.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 116, true)
    return spr
end

function KingReturnLoginActivityController:getObjName ()
    return _lang('4250198') -- 战友好礼
end

function KingReturnLoginActivityController:createView (viewSize)
    local view = Drequire("game.activity.toNewServer.ReturnLoginActivity.KingReturnLoginActivityView"):create(viewSize, self)
    return view
end

function KingReturnLoginActivityController:getData ()
    return self.ctl.taskDataArr[2]
end

return KingReturnLoginActivityController

