-- @Author: tangwen
-- @Date:   2019-11-20 11:19:18
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-10 11:33:04

--[[
]]

local superClass = require("game.activity.BlackFriday2019.BlackFriday2019Mgr")
local Double12_2019Mgr = class("Double12_2019Mgr",superClass)

local SwitchIndex = utils.toNumberEnum({
    {"Libao",1},
    {"Nafu"},
    {"Shop"},
})

local _instance = nil
function Double12_2019Mgr.getInstance()
    if _instance == nil then
        _instance = Double12_2019Mgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function Double12_2019Mgr:showMainView(  )
    if not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", self:getDynRes()) then
            local view = Drequire("game.activity.Double12_2019.Double12_2019View"):create()
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
    end
end

function Double12_2019Mgr:getBasinMgrIns(  )
    self.m_basinMgr = self.m_basinMgr or require("game.activity.Double12_2019.Double12_2019BasinMgr").getInstance()
    return self.m_basinMgr
end

function Double12_2019Mgr:getShopMgrIns(  )
    self.m_shopMgrIns = self.m_shopMgrIns or require("game.activity.Double12_2019.Double12_2019ShopMgr").getInstance()
    return self.m_shopMgrIns
end

function Double12_2019Mgr:getHotMgrIns(  )
    self.m_hotMgrIns = self.m_hotMgrIns or {isTimeEnd = function ( tIns )
        return true
    end,getTimeEndEvent = function ( tIns )
        local timeEndEv = self.m_timeEndEv
        if not timeEndEv then
            timeEndEv = utils.getEventClass(  ):create()
            tIns.m_timeEndEv = timeEndEv
        end
        return timeEndEv
    end}
    return self.m_hotMgrIns
end

function Double12_2019Mgr:getLogoPng(  )
    return "db12_2019_02.png"
end

function Double12_2019Mgr:getDynRes(  )
    return "Double12_2019_face"
end

return Double12_2019Mgr