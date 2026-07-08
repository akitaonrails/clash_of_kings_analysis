
local KingReturnLoginLibaoController = class("KingReturnLoginLibaoController")

local _instan = nil

function KingReturnLoginLibaoController.getInstance(ctl)
    if _instan == nil then
        _instan = KingReturnLoginLibaoController.new(ctl)
    end
    return _instan
end

function KingReturnLoginLibaoController:ctor (ctl)
    self.ctl = ctl
    self.tipsNum = 0
end

function KingReturnLoginLibaoController:getTipsCount ()
    return self.tipsNum
end

function KingReturnLoginLibaoController:getObjIcon()
    local icon = "icon_king_return_login_new.png"
    if CCCommonUtilsForLua:isFunOpenByKey("k_return_5th_gift") then
        icon = "icon_king_return_login_new_5y.png"
    end
    local spr = CCLoadSprite:call('createSprite', icon)
    spr:setScale(1.2)
    return spr
end

function KingReturnLoginLibaoController:getObjName ()
    return _lang('4250137') -- 限时福利
end

function KingReturnLoginLibaoController:createView (viewSize)
    local view = Drequire("game.activity.toNewServer.ReturnLoginLibao.KingReturnLoginLibaoView"):create(viewSize, self)
    return view
end

function KingReturnLoginLibaoController:getData ()
    return self.ctl.taskDataArr[2]
end

return KingReturnLoginLibaoController

