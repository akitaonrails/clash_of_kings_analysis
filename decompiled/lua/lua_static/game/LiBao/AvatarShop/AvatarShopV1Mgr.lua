-- @Author: tangwen
-- @Desc:   新版皮肤商城管理类
-- @Note:   None

local superClass = require("game.controller.KpiActMgr")

local AvatarShopV1Mgr = class("AvatarShopV1Mgr",superClass)

local _instance = nil
function AvatarShopV1Mgr.getInstance()
    if _instance == nil then
        _instance = AvatarShopV1Mgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function AvatarShopV1Mgr:ctor()
    superClass.ctor(self,"default","AvatarShopV1_face","dress_newshop")
end

function AvatarShopV1Mgr:reset(  )
    superClass.reset(self)
    self.m_curData = nil
end

function AvatarShopV1Mgr:showMainView(idx, avatar_type)
    if FunOpenController:isUnlock("fun_avatarStore", true) then
        if not self:isOpen() then
            return
        end
        
        if CCLoadSprite:call("loadDynamicResourceByName", self.m_dynRes) then
            LogController:postEventLog("LogActivityEntrance", {actId = 'avatarv1', pos = 0 , TIME = getTimeStamp()})
            local view = Drequire("game.LiBao.AvatarShop.AvatarShopV1View"):create(idx, avatar_type)
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
    end
end

-- function AvatarShopV1Mgr:isOpen(  )
-- 	return true
-- end

function AvatarShopV1Mgr:getSpecShowType(  )
	return '270'
end

function AvatarShopV1Mgr:isOpenDiamondDiscount(  )
	return false
end

return AvatarShopV1Mgr