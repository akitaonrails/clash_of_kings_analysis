-- @Author: tangwen
-- @Desc:   倍享好礼 福利管理类
-- @Note:   None
local integrateMultiGiftMgr = class("integrateMultiGiftMgr")

local _instance = nil
function integrateMultiGiftMgr.getInstance()
    if _instance == nil then
        _instance = integrateMultiGiftMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function integrateMultiGiftMgr:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "MulGift_face")
    self:reset()
end

function integrateMultiGiftMgr:reset(  )
    self.m_realImplIns = nil
end

function integrateMultiGiftMgr:purge(  )
    self:reset()
end

function integrateMultiGiftMgr:getRealImplMgrIns(  )
    local realImplIns = self.m_realImplIns
    if not realImplIns then
        realImplIns = require("game.activity.MultiplyGift.MultiplyGiftMgr").getInstance()
        self.m_realImplIns = realImplIns
    end
    return realImplIns
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateMultiGiftMgr:checkOpen()
    return self:getRealImplMgrIns():isOpen()
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateMultiGiftMgr:getTipsCount()
    -- return 0
    return self:getRealImplMgrIns():getRedDotCount()
end

-- 必须实现的函数，创建对应页面
function integrateMultiGiftMgr:createView(viewSize)
    local view = Drequire("game.activity.MultiplyGift.MultiplyGiftView"):create(nil,viewSize)

    self:getRealImplMgrIns():requestInfo()

    return view
end

-- 必须实现的函数
function integrateMultiGiftMgr:getObjName()
    return getLang("9900148")
end

-- 必须实现的函数
function integrateMultiGiftMgr:getObjIcon()
    local pic = "mul_gi_ci01.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integrateMultiGiftMgr

