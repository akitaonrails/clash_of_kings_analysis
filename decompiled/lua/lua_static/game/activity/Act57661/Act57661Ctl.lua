--57661 活动图片入口
local Act57661Ctl = class("Act57661Ctl")
local _Act57661Instance = nil

function Act57661Ctl.getInstance()
    if not _Act57661Instance then
        _Act57661Instance = Act57661Ctl.new()
    end
    return _Act57661Instance
end
function Act57661Ctl:ctor()
   self.actId = "57661"
end
function Act57661Ctl:getActConfig()
    if self.actConfig then
        return self.actConfig
    end
    self.actConfig = {}
    --活动描述表
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("active_picture_entry")
    for k,v in pairs(_xmlData or {}) do
        if v.show == "1" then
            local index = tonumber(v.index)
            self.actConfig[index] = v
        end
    end
    return self.actConfig 
end

----主UI ICON----
function Act57661Ctl:checkIcon()
    if self:isOpen() then
       self:tryCreateIcon()
    end
end


function Act57661Ctl:isOpen( ... )
   
    if isCrossServerNow() then return end
    --if DynamicResourceController2:call("checkDynamicResource", "TenKingdoms_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("active_picture_entry_switch") == false then return end
    return ActivityController.getInstance():isActivityOpenWithTime(self.actId)
end

function Act57661Ctl:getIconConfig()
   return { iconName = "game.activity.Act57661.Act57661Icon", iconType = 6, order = 2 }
end
function Act57661Ctl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function Act57661Ctl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
----主UI ICON----

function Act57661Ctl:showPopView()
    local view = Drequire("game.activity.Act57661.Act57661View"):create()
    PopupViewController:addPopupInView(view)
end




function Act57661Ctl:purge()
    _Act57661Instance = nil
end

return Act57661Ctl
