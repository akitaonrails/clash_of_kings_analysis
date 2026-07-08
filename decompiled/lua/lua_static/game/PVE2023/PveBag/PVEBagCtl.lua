--pve 背包处理
local PVEBagCtl = class("PVEBagCtl")


local _PVEBagCtlInstance = nil

function PVEBagCtl.getInstance()
    if not _PVEBagCtlInstance then
        _PVEBagCtlInstance = PVEBagCtl.new()
    end
    return _PVEBagCtlInstance
end
function PVEBagCtl:ctor()
    self.lockData = {}
end
function PVEBagCtl:getLockData()
    return  self.lockData
end
function PVEBagCtl:reqData()
    utils.requestServer( "pve_item.data", {}, nil, function ( tbl )
        self.lockData =  tbl
        self.lockData.lockItem = {}
        if not table.isNilOrEmpty(tbl.lockItemIdList) then
            for i,v in ipairs(tbl.lockItemIdList) do
                self.lockData.lockItem[v] = true
            end
        end
        gNotifierCenter:trigger("msg_PVEBag_refresh")
    end)
    
end
--上锁
function PVEBagCtl:reqLock(itemId)
    local proto =  self.islock and "pve_item.unLock" or "pve_item.lock"
    local pArr = CCArray:create()
    pArr:addObject(CCString:create(itemId))
    local params = {
		{"itemIdArr", pArr}
	}
    utils.requestServer( "pve_item.lock", params, nil, function ( tbl )
        self.lockData.lockItem[itemId] = true
        gNotifierCenter:trigger("msg_PVEBag_refresh",{isToDoLock = true})
    end )
end
--解锁
function PVEBagCtl:reqUnLock(itemId)
    local pArr = CCArray:create()
    pArr:addObject(CCString:create(itemId))
    local params = {
		{"itemIdArr", pArr}
	}
    utils.requestServer( "pve_item.unLock", params, nil, function ( tbl )
        self.lockData.lockItem[itemId] = false
        gNotifierCenter:trigger("msg_PVEBag_refresh",{isToDoLock = true})
    end )
end
--丢弃
function PVEBagCtl:reqDiscard(itemId)
    local cnt = utils.getItemNum(itemId)
    local itemStrParam = itemId ..";"..cnt
    local params = {
        {"itemStr", CCString:create(itemStrParam)}
    }
    utils.requestServer( "pve_item.discard", params, nil, function ( tbl )
        local info = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
        if info then
           info:call("setCNT",0)
        end
        itemId = tostring(itemId)
        if self.lockData.lockItem and self.lockData.lockItem[itemId] ~= nil then
            self.lockData.lockItem[itemId] = nil
        end
        gNotifierCenter:trigger("msg_PVEBag_refresh")
    end )
end
--阅读信息道具 给后端发个协议
function PVEBagCtl:reqRead(itemId)
    utils.requestServer( "pve_item.read", {{"itemId",CCString:create(itemId)}}, nil, function ( tbl )
    end)
end
--道具失效给后端发个协议
function PVEBagCtl:reqExpire(itemId)
    utils.requestServer( "pve_item.expire", {{"itemId",CCString:create(itemId)}}, nil, function ( tbl,params )
        itemId = tostring(itemId)
        if self.lockData.lockItem and self.lockData.lockItem[itemId] ~= nil then
            self.lockData.lockItem[itemId] = nil
        end
        local itemlist = params:objectForKey("itemArr")
        if nil ~= itemlist then
            local cnt = itemlist:count()
            for i=1,cnt do
                local obj = itemlist:objectAtIndex(i - 1)
                ToolController:call("pushAddTool", obj)
            end
        end
    end)
end
--检测背包是否满了
function PVEBagCtl:checkBagFull( ... )
    -- body
    if table.isNilOrEmpty(self.lockData) and not self.isReq then
        self.isReq = true
        self:reqData()
        return false
    end
    local maxNum = self.lockData and tonumber(self.lockData.bagLimit) or 0
    local curNum = #ToolController:call("getPveDataList") 
    return curNum >= maxNum,curNum,maxNum
end
function PVEBagCtl:purge()
    _PVEBagCtlInstance = nil
end

return PVEBagCtl
