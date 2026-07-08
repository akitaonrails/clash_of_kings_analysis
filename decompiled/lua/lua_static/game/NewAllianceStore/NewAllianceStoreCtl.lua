--联盟玩法控制类 主要用于联盟玩法建筑相关的 地图显示，建筑数据处理等
local NewAllianceStoreCtl = class('NewAllianceStoreCtl')


local instance



local CurrencyType = {
     ALLIANCE_POINT = "1", --联盟积分
     ACC_POINT = "2",--联盟荣耀
     RANGER_SETTLEMENT = "18",
     FORGE_SETTLEMENT = "19",
     TAMER_SETTLEMENT = "20",
     SAVANT_SETTLEMENT = "21",
     DISCIPLE_SETTLEMENT = "22",
     EVANGEL_SETTLEMENT = "23",
     ALCHEMY_SETTLEMENT = "24",
}
function NewAllianceStoreCtl.getInstance()
    if not instance then 
        instance = NewAllianceStoreCtl.new() 
    end
    return instance
end

function NewAllianceStoreCtl:ctor() -- 这里需要读取表
 
    self.currencyArry = {}
    self.shopId = "139"

    self.storeArray  =  {}
    self.storeTitleArray = {}
    
    self.pageCount = 10
    self.countMax =  100

    self.storeRecordMap = {}
end



function NewAllianceStoreCtl:openAllianceStoreView(pageId)
    
	local view = Drequire("game.NewAllianceStore.NewAllianceStoreMainView"):create(pageId)
    PopupViewController:addPopupView(view)
	
end 

--type  这里目前先不用
function NewAllianceStoreCtl:getCurrency(type,id) 
   
    return self:alchemySettlement(id)
end 
function NewAllianceStoreCtl:GetPreciseDecimal(nNum, n)
    if type(nNum) ~= "number" then
        return nNum;
    end
    n = n or 0;
    n = math.floor(n)
    if n < 0 then
        n = 0;
    end
    local nDecimal = 10 ^ n
    local nTemp = math.floor(nNum * nDecimal);
    local nRet = nTemp / nDecimal;
    return nRet;
end
--各种点数
function NewAllianceStoreCtl:getCurrencyTypePoint(id) 

    if id == CurrencyType.ALLIANCE_POINT then 
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local allianceInfo = playerInfo:getProperty("allianceInfo")
        local alliancePoint = allianceInfo:getProperty("alliancepoint")
        return tonumber(alliancePoint or 0)
    elseif id == CurrencyType.ACC_POINT then 
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		local accPoint = allianceInfo:getProperty("accPoint")
        return tonumber(accPoint or 0)
    elseif id == CurrencyType.RANGER_SETTLEMENT then
        return  tonumber(self.currencyArry.rangerSettlement or 0) 
    elseif id == CurrencyType.FORGE_SETTLEMENT then
        return  tonumber(self.currencyArry.forgeSettlement or 0) 
    elseif id == CurrencyType.TAMER_SETTLEMENT then
        return  tonumber(self.currencyArry.tamerSettlement or 0) 
    elseif id == CurrencyType.SAVANT_SETTLEMENT then
        return  tonumber(self.currencyArry.savantSettlement or 0) 
    elseif id == CurrencyType.DISCIPLE_SETTLEMENT then
        return  tonumber(self.currencyArry.discipleSettlement or 0) 
    elseif id == CurrencyType.EVANGEL_SETTLEMENT then
        return  tonumber(self.currencyArry.evangelSettlement or 0) 
    elseif id == CurrencyType.ALCHEMY_SETTLEMENT then
        return  tonumber(self.currencyArry.alchemySettlement or 0) 
    end 
end 



function NewAllianceStoreCtl:updateStoreArray(tbl)

    local tmpArr = tbl.goodsArray
    
    self.storeArray  =  {}
    self.storeTitleArray = {}
    self.storeRecordMap = {}
    for _,v in pairs(tmpArr) do 
 
       if not self.storeArray[v.group] then 
         self.storeArray[v.group] = {}
 
         local iconData = {}
         iconData.group = v.group
         iconData.priceType =  v.currType
         iconData.priceId =  v.currId
 
         table.insert(self.storeTitleArray,iconData)
         
       end
       self.storeRecordMap[v.itemId] = v.itemNum
       table.insert(self.storeArray[v.group],v)
    end 
end 

function NewAllianceStoreCtl:getStoreArray()
    return self.storeArray , self.storeTitleArray
end 
function NewAllianceStoreCtl:requestStoreInfo(isInit,itemId)
    
    local mInit = isInit
    utils.requestServer( 'mall.data', {{"mallId", CCString:create(self.shopId)}}, nil, function ( tbl )
       dump(tbl,"mall.data")
        
       self.pageCount = tonumber(tbl.pageCount) or 10
       self.countMax = tonumber(tbl.countMax) or 100
       if mInit then 
            self:updateStoreArray(tbl)
            gNotifierCenter:trigger("allianceStore_updateView")
       else 
        
            local type =  -1 
            local  tmpData = {}
            for  _, v in pairs(tbl.goodsArray) do 

                if v.targetId == itemId then 
                    type = v.group
                    tmpData = v  
                    break 
                end 
            end 
        
            if type ~= -1  and  self.storeArray[type] then 
                
                    for  _, v in pairs(self.storeArray[type]) do 

                        if v.targetId == itemId then 
                            v.alreadyBuyTimes = tmpData.alreadyBuyTimes
                            gNotifierCenter:trigger("buyItem_update",v)
                            break 
                        end 
                    end 
            end 
        
        end 
	   
    end)
end 

function NewAllianceStoreCtl:requestStoreCurrency()

    utils.requestServer( 'al.settlement.get',nil, nil, function ( tbl )
       dump(tbl,"al.settlement.get")

       self.currencyArry = tbl

       if tbl.alliancePoint  then 
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local allianceInfo = playerInfo:getProperty("allianceInfo")
        local alliancePoint = allianceInfo:setProperty("alliancepoint",tonumber(tbl.alliancePoint))
       end 

       if tbl.accPoint  then 
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local allianceInfo = playerInfo:getProperty("allianceInfo")
		local accPoint = allianceInfo:setProperty("accPoint",tonumber(tbl.accPoint))
       end 

	   gNotifierCenter:trigger("allianceStore_updateCurrency",tbl)
    end)
end 

function NewAllianceStoreCtl:requestStoreRecord(indexStar,indexEnd)

    utils.requestServer( 'al.shop.re',{{"indexS",CCInteger:create(indexStar)},{"indexE",CCInteger:create(indexEnd)}}, nil, function ( tbl )
       dump(tbl,"al.shop.re")

     --  self.currencyArry = 
	   gNotifierCenter:trigger("NewAllianceStoreRecord_update",tbl) --购买记录
    end)
end 

function NewAllianceStoreCtl:storeBuy(targetId,num,params)
    -- body
    local itemId = targetId
    Dprint("num = ",num)
    Dprint("targetId = ",targetId)
    utils.requestServer( 'mall.buy', {{"mallId",CCString:create(self.shopId)},{"targetId",CCString:create(targetId)}, {"num",CCInteger:create(num)}},nil, function ( tbl ) 
        self:requestStoreCurrency()
        self:requestStoreInfo(false,itemId)
        self:showBuyItemView(tbl,params)
    end ,nil)

end



function NewAllianceStoreCtl:showBuyItemView(tbl,params)
    local showTip = string.format("%s x%s",params.name, tbl.infoDic.num)
    -- 104918=您购买了{0}！
    CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon",tbl.goodsObj.itemId), "", _lang_1("104918", showTip))
end 
return NewAllianceStoreCtl