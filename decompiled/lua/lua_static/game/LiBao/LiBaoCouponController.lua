

---------------------------------------获取礼包优惠券数据-------------------------------
LiBaoCouponGetViewDataBack = "libao_coupon_view_data_back"



---------------------------------------获取礼包优惠券buf数据-------------------------------
LiBaoCouponBufGetDataBack = "LiBao_Coupon_Buf_Get_Data_Back"
local GetLiBaoCouponBufDataCmd = class("GetLiBaoCouponBufDataCmd", LuaCommandBase)
function GetLiBaoCouponBufDataCmd.create()
    local ret = GetLiBaoCouponBufDataCmd.new()
    ret:initWithName("package.coupon.getItem")
    return ret
end

function GetLiBaoCouponBufDataCmd:handleReceive(dict)
    dump("GetLiBaoCouponBufDataCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        dump(tbl, "boolean+++?")
        return tbl
    end
    -- dump(tbl, "GetLiBaoCouponBufDataCmd:handleReceive+++ ", 10)
    LiBaoCouponController:processLiBaoCouponBufData(tbl)
    return true
end
-------------------------------------------------------------------------------


LiBaoCouponController = class("LiBaoCouponController")

local _instance = nil
function LiBaoCouponController.getInstance()
    if _instance == nil then
        _instance = LiBaoCouponController.new()
    end
    return _instance
end

function LiBaoCouponController:ctor()
    self.liBaoCouponBufTime="0"
end

--buf是否失效
function LiBaoCouponController:isCouponBufTimeOver()
    if (not self.liBaoCouponBufTime) or (self.liBaoCouponBufTime=="0") then
        return false
    end 
    local bufTime = tonumber(self.liBaoCouponBufTime)
    if not bufTime then
        return false
    end
    local curTime = GlobalData:call("getTimeStamp")
    local endTime = bufTime/1000
    if endTime - curTime >= 0 then 
        return false
    end
    return true
end

function LiBaoCouponController:processLiBaoCouponBufData(data)
    -- dump(data, "processLiBaoCouponBufData+++")
    self.allLiBaoCouponBufBackData = data
    self.liBaoCouponBufCount = data.buffNum 
    self.liBaoCouponBufTime = data.buffTime
    CCSafeNotificationCenter:postNotification(LiBaoCouponBufGetDataBack)
end

function LiBaoCouponController:pullLiBaoCouponViewData( )
    dump("pullLiBaoCouponViewData+++")
    local LiBaoCoupon = 56
    self.allLiBaoCouponBackData = {}
    local dataList = ToolController:call("getInstance"):getProperty("m_allTools")
    for i = 1, #dataList do
        local tmpToolId = dataList[i]
        local itemData = {}
        local info = ToolController:call("getToolInfoByIdForLua", tmpToolId)
        if info and (info:call("getCNT") > 0) and (info:getProperty("type") == LiBaoCoupon)then
            itemData.itemId = info:getProperty("itemId")
            itemData.itemNum = info:call("getCNT")
            itemData.type = 0--info:getProperty("type")
            itemData.name = info:call("getName")
            table.insert(self.allLiBaoCouponBackData, itemData)
        end
    end
    -- dump(self.allLiBaoCouponBackData)
    local dict = luaToArray(self.allLiBaoCouponBackData)
    CCSafeNotificationCenter:postNotification(LiBaoCouponGetViewDataBack, dict)
    return self.allLiBaoCouponBackData
end

function LiBaoCouponController:pullLiBaoCouponBufData( )
    dump("pullLiBaoCouponBufData+++")
    local cmd = GetLiBaoCouponBufDataCmd.create()
    cmd:send()
end

function LiBaoCouponController:useCoupon( couponId )
    dump(couponId,"LiBaoCouponController:useCoupon+++")
    ToolController:call("useTool", tonumber(couponId), 1, true)
end

function LiBaoCouponController:hasLiBaoCouponBuf(  )
    if self.liBaoCouponBufCount and self.liBaoCouponBufCount~="" then 
        return self.liBaoCouponBufCount ~= "0" 
    end
    return false
end


return LiBaoCouponController

