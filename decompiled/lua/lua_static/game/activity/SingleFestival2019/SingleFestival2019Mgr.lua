local SingleFestival2019Mgr = class("SingleFestival2019Mgr")

local SwitchIndex = utils.toNumberEnum({
    {"Libao",1},
    {"Nafu"},
    {"Shop"},
})

local mergeKeys = {"energyValue","nowState","resetTime"}

local _instance = nil
function SingleFestival2019Mgr.getInstance()
    if _instance == nil then
        _instance = SingleFestival2019Mgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function SingleFestival2019Mgr:ctor()
    self.m_actId = nil
    self:reset()
end

function SingleFestival2019Mgr:reset(  )
    self.m_shopMgrIns = nil
    self.m_basinMgr = nil
end

function SingleFestival2019Mgr:purge()
    self:reset()

    if self.m_noticer then
        self.m_noticer:reset()
    end
end

function SingleFestival2019Mgr:showMainView(  )
    if not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", "Single2019_face") then
            local view = Drequire("game.activity.SingleFestival2019.SingleFestival2019View"):create()
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
    end
end

function SingleFestival2019Mgr:getResNoticer(  )
    local noticer = self.m_noticer
    if not noticer then
        noticer = utils.getExtendClass("resNotReadyNotice"):create()
        self.m_noticer = noticer
    end
    return noticer
end

function SingleFestival2019Mgr:getSwitchIndex(  )
    return SwitchIndex
end

function SingleFestival2019Mgr:getBasinMgrIns(  )
    self.m_basinMgr = self.m_basinMgr or require("game.activity.SingleFestival2019.SingleFestival2019BasinMgr").getInstance()
    return self.m_basinMgr
end

function SingleFestival2019Mgr:getShopMgrIns(  )
    self.m_shopMgrIns = self.m_shopMgrIns or require("game.activity.SingleFestival2019.SingleFestival2019ShopMgr").getInstance()
    return self.m_shopMgrIns
end

function SingleFestival2019Mgr:getLibaoShowType(  )
    return "259"
end

function SingleFestival2019Mgr:_isOpen( memKey,serverKey )
    if self[memKey] then
        return self[memKey]
    end

    self[memKey] = CCCommonUtilsForLua:isFunOpenByKey(serverKey)
    return self[memKey]
end

function SingleFestival2019Mgr:isOpen(  )
    return self:_isOpen("m_openFlag","2019_double11")
end

function SingleFestival2019Mgr:getLogoPng(  )
    return "sg11_05.png"
end

return SingleFestival2019Mgr