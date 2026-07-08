--@Description: 炼金坊数据控制类
--@Author: HanXiaoQiang
--@Date: 2019-07-31 14:14:23

local AlchemyHouseController = class("AlchemyHouseController")
local _AlchemyHouseController = nil
local AlchemyHouseCommands = require("game.workShop.AlchemyHouseCommands")
local MakeModelInfo = require("game.workShop.MakeModelInfo")

function AlchemyHouseController.getInstance()
    if not _AlchemyHouseController then
        _AlchemyHouseController = AlchemyHouseController.new()
    end
    return _AlchemyHouseController
end

function AlchemyHouseController:ctor()    
    self.xmlModelData = nil --缓存xml表数据,key:xmlData
    self.modelInfoTbl = nil --炼金坊模型数据   
    self.modelRateData = nil 
    self.speToolData = nil --黑曜石道具配置
    self:initModelXMLData()
end

function AlchemyHouseController:fireEventRefByKey(key,dict)
    if not key or (not dict) then
        return
    end
    if key == "checkOpen" then
        if self:checkOpen() then
            dict:setObject(CCString:create("1"),"open")           
        end
    end
end

function AlchemyHouseController:initModelXMLData()
    --模型数据
    self.xmlModelData = {}
    local XMLData = CCCommonUtilsForLua:getGroupByKey("smelt_goods_model") --模型表
    for k,v in pairs(XMLData) do
        local key = v.type.."_"..v.color.."_"..v.star
        self.xmlModelData[key] = v
    end

    --模型锻造概率
    self.modelRateData = {}
    local rateXMLData = CCCommonUtilsForLua:getGroupByKey("smelt_goods_recipe")
    table.sort(rateXMLData, function(a,b) 
        if a.type ~= b.type then
            return tonumber(a.type) < tonumber(b.type)
        else
            return tonumber(a.material_ratio) < tonumber(b.material_ratio)
        end
    end)
    for k,v in pairs(rateXMLData) do
        local type = v.type
        if not self.modelRateData[type] then
            self.modelRateData[type] = {}
        end
        local rate = tonumber(v.material_ratio)
        self.modelRateData[type][rate] = v
    end
    
    --黑曜石道具
    self.speToolData = {}
    local idStr = CCCommonUtilsForLua:getPropByIdGroup("data_config","smelt_goods","k1") or ""
    local effNumStr = CCCommonUtilsForLua:getPropByIdGroup("data_config","smelt_goods","k2") or ""
    if idStr ~= "" and effNumStr ~= "" then
        local ids = string.split(idStr,";")
        local nums = string.split(effNumStr,";")
        if #ids ~= #nums then
            dump("error!!! hxq in XML:data_config and key is:smelt_goods, check k1,k2,';' ")
        else
            for i=1,#ids do
                local id = tonumber(ids[i])
                local num = tonumber(nums[i])
                self.speToolData[#self.speToolData+1] = {id = id,effNum = num}
            end            
        end
    end
end

function AlchemyHouseController:getModelXMLDataByKey(key)
    return self.xmlModelData[key]
end

function AlchemyHouseController:getSpeToolsData()
    return clone(self.speToolData)
end

--返回可选择的倍数
function AlchemyHouseController:getModelTypeRateInfo(type,releaseCount)
    local res = {}
    local rateTbl = self.modelRateData[tostring(type)]
    for k,v in pairs(rateTbl) do
        if tonumber(v.unlock_number) <= releaseCount then
            res[#res+1] = tonumber(v.material_ratio)
        end
    end
    return res
end
--获取需要消耗的基础道具
function AlchemyHouseController:getNeedGoodsInfoByTypeAndMult(type,multiple)
    local res = {}
    local rateTbl = self.modelRateData[tostring(type)][multiple]
    local tempTbl = string.split(rateTbl.needGoods,"|")
    for k,v in pairs(tempTbl) do
        local goodsInfo = string.split(v,";")
        res[#res+1] = {
            id = tonumber(goodsInfo[1]),
            num = tonumber(goodsInfo[2])
        }
    end
    return res
end

--计算模型的概率
function AlchemyHouseController:getModelRateByType(type,multiple,goodsId)
    local res = {}
    local modelArr = self:getModelTypeInfoByType(type).modelArr
    local rateData = self.modelRateData[tostring(type)]
    if nil == multiple then
        multiple = 1 --基础倍率
    end
    local rateTbl = string.split(rateData[multiple].rate,";")
    
    --根据goodsId获取到屏蔽的低品质个数 
    local filterNum = 0
    if goodsId and goodsId ~= "" then
        goodsId = tonumber(goodsId)
        for k,v in pairs(self.speToolData) do
            if v.id == goodsId then
                filterNum = v.effNum
                break
            end
        end
    end
    local currentTotalRate = 0
    for i = 1, #rateTbl do
        if i <= filterNum or modelArr[i].unlock then --过滤掉的或者未解锁的概率为0
            res[i] = 0
        else
            local rate = tonumber(rateTbl[i])
            currentTotalRate = currentTotalRate + rate
            res[i] = rate
        end
    end
    -- dump(currentTotalRate,"hxq currentTotalRate is ")
    for i=1,#res do
        if currentTotalRate > 0 then
            res[i] = res[i]/currentTotalRate * 100
        else
            res[i] = 0
        end
    end
    return res
end

--请求炼金坊基本数据
function AlchemyHouseController:reqBaseData()
    AlchemyHouseCommands:reqBaseData()
end

--解析基本数据
function AlchemyHouseController:parseBaseData(tbl)
    dump(tbl,"hxq AlchemyHouseController:parseBaseData is ")    
    if not self.modelInfoTbl then
        self.modelInfoTbl = {}
    end
    for k,v in pairs(tbl.array) do
        -- dump(v,"hxq v is ")
        local type = tostring(v.type)
        local arr = v.arr
        local info = MakeModelInfo.new(type)
        info:setServerData(arr)
        self.modelInfoTbl[type] = info
    end    
    CCSafeNotificationCenter:postNotification("msg.AlchemyHouseView.refresh")
end

function AlchemyHouseController:getModelBaseData()
    local res = {}
    if self.modelInfoTbl and next(self.modelInfoTbl) then        
        for k,v in pairs(self.modelInfoTbl) do
            res[#res+1] = v
        end
        table.sort(res, function(a,b)
            return tonumber(a.type) < tonumber(b.type)
        end)
    end
    return res
end

function AlchemyHouseController:getModelTypeInfoByType(type,color)
    if not type then
        return
    end    
    type = tostring(type)
    for k,v in pairs(self.modelInfoTbl) do        
        if v.type == type then
            if nil == color then
                return clone(v)
            else
                return clone(v.modelArr[color])
            end
        end
    end
end

--请求解锁模版
function AlchemyHouseController:reqUnlockModelByTypeAndColor(type,color)
    if type and color then
        AlchemyHouseCommands:reqUnlockModel(tonumber(type),tonumber(color))
    end
end

--解锁成功
function AlchemyHouseController:unlockSuccess(tbl)
    if tbl.success and tbl.success == "1" then
        local type = tostring(tbl.infoDic.type)
        local color = tonumber(tbl.infoDic.color)
        for k,v in pairs(self.modelInfoTbl) do
            if v.type == type then
                v:setUnLockModelByColor(color)
                break
            end
        end
        CCSafeNotificationCenter:postNotification("msg.AlchemyHouseView.refresh")
    end
end

--请求锻造物品
function AlchemyHouseController:reqMakeGoodsByParams(params)
    if not params or type(params) ~= "table" then
        return
    end
    local type = tonumber(params.type) --模板品类
    local multiple = tonumber(params.multiple) --消耗的倍数
    local hideItemId = params.hideItemId --隐藏低品质属性消耗的道具id，没有该字段时，表示没有填入该道具
    local count = params.count
    AlchemyHouseCommands:reqMakeGoodsByParams(type,multiple,count,hideItemId)
end

function AlchemyHouseController:isBatchSmeltOpen()
    if self.m_batchSmeltOpen == nil then
        self.m_batchSmeltOpen = CCCommonUtilsForLua:isFunOpenByKey("alchemy_house_batch_smelt")
    end
    return self.m_batchSmeltOpen
end

--锻造物品返回
function AlchemyHouseController:outPutGoodsSuccess(tbl,params)
    dump(tbl,"hxq AlchemyHouseController: is ")
    -- if tbl.itemObj then
    --     createTableFlyReward({tbl.itemObj})
    -- end

    if self:isBatchSmeltOpen() then
        for index, value in ipairs(tbl) do
            local type = value.type
            local color = tonumber(value.color)
            local star = tonumber(value.star)
            local convcs = tonumber(value.convcs)
            local goodsId = value.goodsId
            type = tostring(type)
            for k,v in pairs(self.modelInfoTbl) do        
                if v.type == type then
                    for _,info in pairs(v.modelArr) do
                        if tonumber(info.color) == color then
                            info.star = star
                            info.convcs = convcs
                            if goodsId then
                                info.goodsId = goodsId
                            end
                            break
                        end
                    end
                    break
                end
            end    
        end
    else
        local type = tbl.type
        local color = tonumber(tbl.color)
        local star = tonumber(tbl.star)
        local convcs = tonumber(tbl.convcs)
        local goodsId = tbl.goodsId
        type = tostring(type)
        for k,v in pairs(self.modelInfoTbl) do        
            if v.type == type then
                for _,info in pairs(v.modelArr) do
                    if tonumber(info.color) == color then
                        info.star = star
                        info.convcs = convcs
                        if goodsId then
                            info.goodsId = goodsId
                        end
                        break
                    end
                end
                break
            end
        end   
    end

    CCSafeNotificationCenter:postNotification("msg.AlchemyHouseView.outPutSuccess")
    CCSafeNotificationCenter:postNotification("msg.AlchemyHouseModelCell.outPutSuccess",params)    
end

--请求升级模型品质
function AlchemyHouseController:reqImproveModelExp(type,color,uuid,count)
    if type and color and uuid and uuid ~= "" and count then
        AlchemyHouseCommands:reqImproveModelExp(type,color,uuid,count)
    end
end

--升级模型返回
function AlchemyHouseController:upgradeModelFunBack(tbl,dict)
    local star = tonumber(tbl.star) or 1
    local convcs = tonumber(tbl.convcs) or 0
    local type = tostring(tbl.infoDic.type)
    local color = tonumber(tbl.infoDic.color)
    local goodsId = tbl.goodsId
    for k,v in pairs(self.modelInfoTbl) do
        if v.type == type then
            for _,info in pairs(v.modelArr) do
                if tonumber(info.color) == color then
                    info.star = star
                    info.convcs = convcs
                    if goodsId then
                        info.goodsId = goodsId
                    end
                    info:resetModelInfo()
                    break
                end
            end
            break
        end
    end
    CCSafeNotificationCenter:postNotification("msg.AlchemyHouseUseToolView.refresh",dict)
end

--检查是否功能开放
function AlchemyHouseController:checkOpen()
    local needLv = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","smelt_goods","k4")) or 15
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv < needLv then
        return false
    end
    if not CCCommonUtilsForLua:isFunOpenByKey("smelt_goods") then
        return false
    end
    return true
end

function AlchemyHouseController:purge()
    -- self.xmlModelData = nil --缓存xml表数据,key:xmlData
    -- self.modelInfoTbl = nil --炼金坊模型数据   
    -- self.modelRateData = nil 
    -- self.speToolData = nil --黑曜石道具配置
    _AlchemyHouseController = nil
end
return AlchemyHouseController
