-- 回归
local BackServerActCtl = class("BackServerActCtl")

local _BackServerActCtl_ = _BackServerActCtl_ or nil
function BackServerActCtl.getInstance()
    if  _BackServerActCtl_ == nil then
        _BackServerActCtl_ = BackServerActCtl.new()
    end
    return _BackServerActCtl_
end

--转服活动入口icon------------------------------------------------
function BackServerActCtl:checkIcon()
    if not self:checkOpen() then
        return
    end
    
    self:tryCreateIcon()
end
function BackServerActCtl:getIconConfig()
    return { iconName = "game.activity.backserver.act.BackServerActIcon", iconType = 6, order = 2.14}
end
function BackServerActCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end
function BackServerActCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
function BackServerActCtl:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("regression_server_activity")  then 
       return false 
    end
    
    return true
end
function BackServerActCtl:showPopview()
    if not self:checkOpen() then
        return
    end
    local view = Drequire("game.activity.backserver.act.BackServerActView"):create()
    PopupViewController:addPopupInView(view)
end

--飞区入口icon------------------------------------------------
function BackServerActCtl:checkChangeServerIcon()
    if not CCCommonUtilsForLua:isFunOpenByKey("regression_server_transfer")  then 
       return false 
    end

    local iconConfig = { iconName = "game.activity.backserver.BackServerChangeServerIcon", iconType = 6, order = 2.15}
    UiCompoentControoller.getIconEvent():emit({icon_cfg = iconConfig, eventType = "create"})
end

-- 获取buff描述
function BackServerActCtl:getBuffInfo(paraKey, preFix)
    local tipsStr = ""
    local descId = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57703", paraKey)  -- "para6
    if string.isNilOrEmpty(descId) then return tipsStr end
    tipsStr = getLang(descId)
    if not string.isNilOrEmpty(preFix) then 
        tipsStr = preFix.."\n"..tipsStr
    end
    return tipsStr
end

return BackServerActCtl
