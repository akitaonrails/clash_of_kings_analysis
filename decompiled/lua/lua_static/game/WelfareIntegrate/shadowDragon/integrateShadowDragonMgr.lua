local integrateShadowDragonMgr = class("integrateShadowDragonMgr")

local _instance = nil

-- 获取界面数据
local ShadowDragonDataCmd = class("ShadowDragonDataCmd",LuaCommandBase)
function ShadowDragonDataCmd.req()
    local ret = ShadowDragonDataCmd.new()    
    ret:initWithName("shadowDragon.data")
    ret:send()
end

function ShadowDragonDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "ShadowDragonDataCmd:handleReceive+++ ")
    if _instance then _instance:parseData(tbl) end
    return true
end
 
function integrateShadowDragonMgr.getInstance()
    if not _instance then 
        _instance = integrateShadowDragonMgr.new() 
    end
    return _instance
end

function integrateShadowDragonMgr:ctor()
    self.show = false
    self.dragons = nil
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateShadowDragonMgr:checkOpen()
    if isCrossServerNow() then return false end
    if not self.dragons then self:requestData() end
    if CCCommonUtilsForLua:isFunOpenByKey("shadow_boss") then
        if DynamicResourceController2:call("checkDynamicResource", "shadow_dragon_face") then
            return self.show
        end
    end

    return false
end

function integrateShadowDragonMgr:syncMark(mark)
    self.show = mark
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateShadowDragonMgr:getTipsCount()
    if self:checkTipsShow() then
        return 1
    else
        return 0
    end
end

function integrateShadowDragonMgr:checkTipsShow()
    local uid = PlayerInfoController:getUid()
    local now = WorldController:call("getTime")
    local record = cc.UserDefault:getInstance():getStringForKey("ShadowDragon" .. uid, "")
    local recordTime = atoi(record)
    return now > recordTime
end

-- 必须实现的函数，创建对应页面
function integrateShadowDragonMgr:createView(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "shadow_dragon_face")
    return Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowDragonView").new(viewSize)
end

-- 必须实现的函数
function integrateShadowDragonMgr:getObjName()
    return getLang("137444")
end

-- 必须实现的函数
function integrateShadowDragonMgr:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "shadow_dragon_face")
    local pic = "icon_shadow_dragon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return tpic
end

function integrateShadowDragonMgr:getViewKey()
    return "shadowDragon"
end

function integrateShadowDragonMgr:requestData()
    if not isCrossServerNow() then
        ShadowDragonDataCmd.req()
    end
end

function integrateShadowDragonMgr:getBossData(idx)
    return self.dragons and self.dragons[idx] or {}
end

function integrateShadowDragonMgr:getBossCnt()
    return self.dragons and table.getn(self.dragons) or 0
end

function integrateShadowDragonMgr:parseData(data)
    self.dragons = data.dragons or {}
    
    if table.getn(self.dragons) > 0 then
        self:syncMark(true)
    else
        self:syncMark(false)
    end

    CCSafeNotificationCenter:postNotification("msg.shadow.data")
end

function integrateShadowDragonMgr:showDragonAppear(data)
    if isCrossServerNow() then return end
    
    self:syncMark(true)

    if DynamicResourceController2:call("checkDynamicResource", "shadow_dragon_face") then
        utils.runOnGLThread(function() 
            Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowAppear").new(data)
        end)
    else
        local _worldTime = GlobalData:call("getWorldTime") 
		_worldTime = _worldTime * 1000
        _worldTime = GlobalData:call("renewTime", _worldTime)
        
        local _time = _worldTime + 1000 * 60
        local warningTip = getLang("52045084", data.name)
        CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, warningTip, FlyHintType.FLY_HINT_NORMAL)
    end
end

function integrateShadowDragonMgr:shadowDragonDisappear()
    self:requestData()
end

return integrateShadowDragonMgr

