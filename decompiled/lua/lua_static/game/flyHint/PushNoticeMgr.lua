local PushNoticeMgr = class("PushNoticeMgr")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
local Notifier = {
    basinv1 = {"176946"},
    duobaov1 = {"176926"},
    black2019 = {"9800111",{resp_click=true}},
    black2019_buy = {"9800113",{resp_click=true}},
    basinv2 = {"350427"},
    treasuremapSpecial = {"670573",{resp_click=true,need_para=true}},
    commercial = {"41576229",{resp_click=true,need_para=true}},
    destiny_child = {"9800258",{resp_click=true}},
    craft_boss_appear = {"45000375",{resp_click=true, need_para=true}},
    craft_duel_open = {"45000376",{resp_click=true, need_para=true}},
    christmas_gift = {"9461531",{resp_click=true, need_para=true}},
}

local Notice_Check = {}

local _instance = nil
function PushNoticeMgr.getInstance()
    if _instance == nil then
        _instance = PushNoticeMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function PushNoticeMgr:ctor()
    self:reset()
end

function PushNoticeMgr:reset(  )
    self.m_stateMap = nil
end


function PushNoticeMgr:purge()
    self:reset()
end

function PushNoticeMgr:getNoticeDialogByKey( notiKey )
    return Notifier[notiKey]
end

function PushNoticeMgr:findNotiferCfg( notId )
    for _,v in pairs(Notifier) do
        if v[1] == notId then
            return v
        end
    end
end


function PushNoticeMgr:handleNotice( tbl )
    utils.dump(tbl,"PushNoticeMgr:handleNotice")

    -- copy c code from PushCommonNotice.cpp
    local msgId = tbl.msgId
    if msgId and self:isNoticeOn(msgId) then
        local array = tbl.para
        array = table.isNilOrEmpty(array) and {''} or array
        if not table.isNilOrEmpty(array) then
            for i,v in ipairs(array) do
                array[i] = self:getAnalyzePara(v)
            end

            local tip = getLang(msgId,unpack(array))
            if msgId == "221276" and #array >= 3 then
                tip = getLang(msgId, array[1], CCCommonUtilsForLua:call("getNameById", array[2]), CCCommonUtilsForLua:call("getNameById", array[3]))
            elseif (msgId == "45000375" or msgId == "45000376") and #array >= 2 then
                tip = getLang(msgId, CCCommonUtilsForLua:call("getNameById", array[2]))
            elseif (msgId == "52248098" or msgId == "52248099") and #array >= 1 then
                local FactionCtrlIns = require("game.NewWorld.FactionController").getInstance()
                tip = getLang(msgId, FactionCtrlIns:getNameByIndex(atoi(array[1])))
                if msgId == "52248098" then
                    FactionCtrlIns:showAlarm()
                end
            elseif (msgId == "52630861" or msgId == "52630862" or msgId == "52630865") and #array >=1 then
                if msgId == "52630861" then
                    local buildConfig = PVEMapCtl:getPVEConfig():getCarrierConfig(array[2])
                    tip = getLang(msgId, array[1], getLang(buildConfig.name))
                elseif msgId == "52630862" then
                    local buildConfig = PVEMapCtl:getPVEConfig():getCarrierConfig(array[1])
                    tip = getLang(msgId, getLang(buildConfig.name))
                else
                    tip = getLang(msgId, string.format("%.1f%%", atoi(array[1]*100/(500*500))))
                end
            end

            if not string.isNilOrEmpty(tip) then
                -- 提示
                local _worldTime = GlobalData:call("shared"):call("getWorldTime") 
                _worldTime = _worldTime * 1000
                _worldTime = GlobalData:call("shared"):call("renewTime", _worldTime)

                local _time = _worldTime + 1000 * 60

                local dict = nil
                local noti_cfg = self:findNotiferCfg(msgId)
                if noti_cfg and noti_cfg[2] and noti_cfg[2].resp_click then
                    dict = CCDictionary:create()
                    dict:setObject(CCString:create(msgId), "msgId")
                    local params = CCDictionary:create()
                    params:setObject(CCString:create(msgId), "msgId")

                    if noti_cfg[2].need_para then
                        local arr = CCArray:create()
                        for i,v in ipairs(array) do
                             arr:addObject(CCString:create(tostring(v)))
                        end
       
                        params:setObject(arr, "para")
                    end
                    dict:setObject(params, "params")
                end

                CCCommonUtilsForLua:call("flySystemUpdateHint", _time, true, tip, FlyHintType.FLY_HINT_NORMAL,nil,dict)
            end
        end
    end
end

function PushNoticeMgr:setNoticeState( msgId, isOpen )
    self.m_stateMap = self.m_stateMap or {}
    self.m_stateMap[msgId] = not not isOpen
end

-- 默认为打开推送
function PushNoticeMgr:isNoticeOn( msgId )
    local flag = (not self.m_stateMap or self.m_stateMap[msgId] == nil) or (self.m_stateMap and self.m_stateMap[msgId] == true)
    flag = flag and (not Notice_Check[msgId] or Notice_Check[msgId](self))
    return flag
end

function PushNoticeMgr:_hasSpecilChar( para,sp_char,t_len )
    sp_char = sp_char or '@'
    return string.find(para,sp_char) and t_len > 2 and string.charAt(para,1) == sp_char and string.charAt(para,t_len) == sp_char
end

function PushNoticeMgr:getAnalyzePara( para )
    if type(para) == 'table' then
        return ''
    end
    para = tostring(para)
    local t_len = string.len(para)
    if self:_hasSpecilChar(para,'@',t_len) then
        local resId = string.sub(para,2,-2)
        local name = CCCommonUtilsForLua:call("getPropById", resId, "name")
        return getLang(name)
    end

    if self:_hasSpecilChar(para,'$',t_len) then
        local resId = string.sub(para,2,-2)
        return getLang(resId)
    end
    return para
end

function PushNoticeMgr:initCheck(  )
    for k,v in pairs(Notifier) do
        local isOff = utils.accessLocal( k,nil,'0' ) == '1'
        for _,v2 in ipairs(v) do
            self:setNoticeState(v2,not isOff)
        end
    end
end

Notice_Check["9800111"] = function ( self )
    return require("game.activity.BlackFriday2019.BlackFriday2019Mgr").getInstance():canSeeNotice()
end

Notice_Check["9800113"] = function ( self )
    return require("game.activity.BlackFriday2019.BlackFriday2019Mgr").getInstance():canSeeNotice()
end

Notice_Check["9800258"] = function ( self )
    return require("game.WelfareIntegrate.DestinyChild.DestinyChildMgr").getInstance():canSeeNotice()
end

return PushNoticeMgr
