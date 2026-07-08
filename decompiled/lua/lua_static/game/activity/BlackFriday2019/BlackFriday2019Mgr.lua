-- @Author: tangwen
-- @Date:   2019-11-20 11:19:18
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-02-26 13:53:39


--[[
规则文本多语言：9800100
多语言：9800101=第{0}场
9800102=抢购倒计时
9800103=开始倒计时
9800104=抢购指南
9800105（多语言内容待添加）
9800106=今日剩余：X1/Y1
9800107=今日限购：X1/Y1
9800108=本场剩余：X1/Y1
9800109=本场限购：X1/Y1
9800110=本活动的充值不与其他充值活动叠加

]]

local BlackFriday2019Mgr = class("BlackFriday2019Mgr")

local SwitchIndex = utils.toNumberEnum({
    {"Libao",1},
    {"Nafu"},
    {"Shop"},
})

local mergeKeys = {"energyValue","nowState","resetTime"}

local _instance = nil
function BlackFriday2019Mgr.getInstance()
    if _instance == nil then
        _instance = BlackFriday2019Mgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function BlackFriday2019Mgr:ctor()
    self.m_actId = nil
    self:reset()
end

function BlackFriday2019Mgr:reset(  )
    self.m_shopMgrIns = nil
    self.m_basinMgr = nil
end

function BlackFriday2019Mgr:purge()
    self:reset()

    if self.m_noticer then
        self.m_noticer:reset()
    end

    self.m_openFlag_gamble = nil
    self.m_openFlag_mall = nil
    self.m_openFlagHot = nil
    self.m_openFlagGm = nil
end

function BlackFriday2019Mgr:showMainView(  )
    if not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", self:getDynRes()) then
            local view = Drequire("game.activity.BlackFriday2019.BlackFriday2019View"):create()
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
    end
end

function BlackFriday2019Mgr:getResNoticer(  )
    local noticer = self.m_noticer
    if not noticer then
        noticer = utils.getExtendClass("resNotReadyNotice"):create()
        self.m_noticer = noticer
    end
    return noticer
end

function BlackFriday2019Mgr:getSwitchIndex(  )
    return SwitchIndex
end

function BlackFriday2019Mgr:getBasinMgrIns(  )
    self.m_basinMgr = self.m_basinMgr or require("game.activity.BlackFriday2019.BlackFriday2019BasinMgr").getInstance()
    return self.m_basinMgr
end

function BlackFriday2019Mgr:getShopMgrIns(  )
    self.m_shopMgrIns = self.m_shopMgrIns or require("game.activity.BlackFriday2019.BlackFriday2019ShopMgr").getInstance()
    return self.m_shopMgrIns
end

function BlackFriday2019Mgr:getHotMgrIns(  )
    self.m_hotMgrIns = self.m_hotMgrIns or require("game.activity.BlackFriday2019.BlackFriday2019HotMgr").getInstance()
    return self.m_hotMgrIns
end

function BlackFriday2019Mgr:getLibaoShowType(  )
    return "259"
end

function BlackFriday2019Mgr:_isOpen( memKey,serverKey )
    if self[memKey] then
        return self[memKey]
    end

    self[memKey] = CCCommonUtilsForLua:isFunOpenByKey(serverKey)
    return self[memKey]
end

function BlackFriday2019Mgr:isIconOpen(  )
    return self:_isIconOpen()
end

function BlackFriday2019Mgr:_isIconOpen(  )
    return self:_isOpen("m_openFlag_gamble","discount_gamble") and 
     self:_isOpen("m_openFlag_mall","discount_mall")
end

function BlackFriday2019Mgr:isOpen(  )
    return self:isIconOpen()
end

function BlackFriday2019Mgr:canSeeNotice(  )
    local flag_normal = self:_isOpen("m_openFlagHot","discount_buy_exchange")
    if flag_normal then
        local flag_gm = self:_isOpen("m_openFlagWl","discount_buy_exchange_only_wl")
        return not flag_gm or require("game.controller.WhiteListMgr").getInstance():isUidInList()
    end

    return false
end

function BlackFriday2019Mgr:getLogoPng(  )
    return "b5_2019_08.png"
end

function BlackFriday2019Mgr:getDynRes(  )
    return "BlackFriday2019_face"
end

function BlackFriday2019Mgr:getLocalData(  )
    local localData = self.m_localData
    if not localData then
        localData = CCCommonUtilsForLua:getGroupByKey(self:getLocalDataGroupName())
        self.m_localData = localData
    end

    if localData then
        local keys = table.keys(localData)
        table.sort( keys,function ( f,s )
            return tonumber(f) < tonumber(s)
        end )

        local id = keys[#keys]
        return localData[id],id
    end
end

function BlackFriday2019Mgr:getLocalDataGroupName(  )
    return "festival_title"
end

function BlackFriday2019Mgr:accessNewTitleId( isUpdate )
    local key = "fs_tittle_k"
    local _,now_id = self:getLocalData()
    if string.isNilOrEmpty(now_id) then
        return false
    end
    local saved_id = utils.accessLocal(key,nil,'')
    local id_diff = saved_id ~= now_id
    if id_diff and isUpdate then
        utils.accessLocal(key,now_id)
    end
    return id_diff
end

return BlackFriday2019Mgr