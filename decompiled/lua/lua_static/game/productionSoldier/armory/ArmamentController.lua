local ArmamentController = class("ArmamentController")
local _ArmamentController = nil
local ArmamentCommands = Drequire("game.productionSoldier.armory.ArmamentCommands")

function ArmamentController.getInstance()
    if not _ArmamentController then
        _ArmamentController = ArmamentController.new()
    end
    return _ArmamentController
end

function ArmamentController:ctor()
    --军械表配置
    self.ArmamentXMLData = {}
    --锻造结束时间
    self.finishTime = 0
    --初始化解析前台表
    self:initXMLData()
end

function ArmamentController:initXMLData()
    --军械
    local armamentXML = CCCommonUtilsForLua:getGroupByKey("make_armament")
    local function checkHaveCost(resourceTbl,key,targetTbl)
        if key == "item_id" and resourceTbl[key] then
            local temp = string.split(resourceTbl[key],"|")
            for k,v in pairs(temp) do
                local goodsCost = string.split(v,";")
                targetTbl[#targetTbl+1] = {type="goods",itemId = goodsCost[1],need = tonumber(goodsCost[2])}
            end
        elseif resourceTbl[key] and tonumber(resourceTbl[key]) > 0 then
            targetTbl[#targetTbl+1] = {type=key,need=tonumber(resourceTbl[key])}
        end
        
    end
    for k,v in pairs(armamentXML) do
        local goodsId = v.goods_id
        local celldata = clone(v)
        local costCount = 0
        local costInfo = {}
        checkHaveCost(v,"food",costInfo)
        checkHaveCost(v,"wood",costInfo)
        checkHaveCost(v,"iron",costInfo)
        checkHaveCost(v,"stone",costInfo)
        checkHaveCost(v,"fine_iron",costInfo)--精铁
        checkHaveCost(v,"item_id",costInfo)

        celldata.costInfo = costInfo
        celldata.costCount = #costInfo --消耗的资源类型数量
        celldata.name = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", goodsId, "name")
        celldata.icon = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", goodsId, "icon")
        celldata.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", goodsId, "description")
        self.ArmamentXMLData[goodsId] = celldata
    end
end

--获取军械配置
function ArmamentController:getArmamentData()
    return self.ArmamentXMLData
end

--提供C++接口
function ArmamentController:fireEventRefByKey(key,dict)
    if not key or (not dict) then
        return
    end
    --TODO
end

--请求锻造军械不加速
function ArmamentController:reqMakeArmament(armamentId,num,gold)
    if armamentId and num then
        ArmamentCommands:reqMakeArmament(armamentId,num,gold)
    end
end
--一件建造 items为空表示使用金币进行一键建造(初次建造)
function ArmamentController:reqQuickMakeArmament(armamentId,num,items)
    if armamentId and num then
        ArmamentCommands:reqQuickMakeArmament(armamentId,num,items)
    end
end

--建造返回
function ArmamentController:responseArmamentMake(tbl,params)
    -- dump(tbl,"hxq responseArmamentMake tbl is ")
    if tbl.queue then
        local queue = params:objectForKey("queue")
        QueueController:call("addQueueInfo", queue)
    end
    if tbl.gold then
        local gold = tonumber(tbl.gold)
        local playerInfo = GlobalData:call("getPlayerInfo")
        if playerInfo ~= nil then
            playerInfo:setProperty("gold", gold)
            CCSafeNotificationCenter:postNotification("city_resources_update")
        end
        local id = tbl.infoDic.armamentId
        local icon = CCCommonUtilsForLua:getPropByIdGroup("goods",id,"icon")..".png"
        local name = getLang(CCCommonUtilsForLua:getPropByIdGroup("goods",id,"name"))
        CCCommonUtilsForLua:call("flyHint", icon, getLang("103675"), getLang("103676", name))
    end
    CCSafeNotificationCenter:postNotification("msg.ProduceArmoryView.updateData")
end

--获取当前正在建造的id,queueInfo
function ArmamentController:getMakingArmamentId()
    local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_ARMORY)
    if qid == QID_MAX then
        return ""
    end
    local queueInfo = QueueController:call("getQueueInfoByQid", qid)
    if queueInfo and queueInfo:getProperty("finishTime") > getWorldTime() then
        local itemId = tostring(queueInfo:getProperty("itemId"))
        return itemId,queueInfo
    end
    return ""
end

return ArmamentController