--孤独的旅行者·莫奈特--
local integrateMonetMgr = class("integrateMonetMgr")

local instance_monet = nil

function integrateMonetMgr.getInstance()
    if not instance_monet then
        instance_monet = integrateMonetMgr.new()
    end

    return instance_monet
end

function integrateMonetMgr:ctor()
    self.dragons = nil
end

function integrateMonetMgr:checkOpen()
    if isCrossServerNow() then return false end
    if CCCommonUtilsForLua:isFunOpenByKey("monet_boss")  == false then return end
    if DynamicResourceController2:call("checkDynamicResource", "monet_face") == false then return end

    local open = false
    local now = getTimeStamp()
    if self.dragons then
        for _, dragon in ipairs(self.dragons) do
            if now < atoi(dragon.activityEndTime) / 1000 then
                open = true
                break
            end
        end
    else
        self:reqBaseData() 
    end

    return open
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateMonetMgr:getTipsCount()
    if self:checkTipsShow() then
        return 1
    else
        return 0
    end
end

function integrateMonetMgr:checkTipsShow()
    local uid = PlayerInfoController:getUid()
    local now = WorldController:call("getTime")
    local record = cc.UserDefault:getInstance():getStringForKey("monet" .. uid, "")
    local recordTime = atoi(record)
    return now > recordTime
end

-- 必须实现的函数，创建对应页面
function integrateMonetMgr:createView(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "monet_face")
    return Drequire("game.WelfareIntegrate.monet.integrateMonetView").new(viewSize)
end

-- 必须实现的函数
function integrateMonetMgr:getObjName()
    return getLang("52045489")
end

-- 必须实现的函数
function integrateMonetMgr:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "monet_face")
    local pic = "icon_monet.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return tpic
end

function integrateMonetMgr:getViewKey()
    return "monet"
end

function integrateMonetMgr:getBossData(idx)
    return self.dragons and self.dragons[idx] or {}
end

function integrateMonetMgr:reqBaseData()
    if not isCrossServerNow() then
        utils.requestServer("monetWorldBoss.data", nil, nil, 
        function (tbl, params)
            self.dragons = tbl.dragons
            CCSafeNotificationCenter:postNotification("msg.monet.data")
        end)
    end
end

function integrateMonetMgr:showMonetAppear(data)
    if isCrossServerNow() then return end
    
    if DynamicResourceController2:call("checkDynamicResource", "monet_face") then
        utils.runOnGLThread(function() 
            Drequire("game.WelfareIntegrate.monet.integrateMonetAppear").new(data)
        end)
    else
        local _worldTime = GlobalData:call("getWorldTime") 
		_worldTime = _worldTime * 1000
        _worldTime = GlobalData:call("renewTime", _worldTime)
        
        local _time = _worldTime + 1000 * 60
        local warningTip = getLang("52045084", data.name)
        CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, warningTip, FlyHintType.FLY_HINT_NORMAL)
    end

    self:reqBaseData()
end

function integrateMonetMgr:purge()
    instance_monet = nil
end

return integrateMonetMgr